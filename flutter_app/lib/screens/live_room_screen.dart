import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../config/app_config.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../services/contact_guard.dart';
import '../services/socket_service.dart';
import '../state/app_state.dart';

class LiveRoomScreen extends StatefulWidget {
  final LiveSessionItem session;
  final VoidCallback onOpenWallet;
  final bool isBroadcaster;

  const LiveRoomScreen({
    super.key,
    required this.session,
    required this.onOpenWallet,
    this.isBroadcaster = false,
  });

  @override
  State<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends State<LiveRoomScreen> with WidgetsBindingObserver {
  final _commentCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _socketService = SocketService();
  final List<LiveComment> _comments = [];

  // Real Camera & Audio state (for Astrologer broadcaster)
  CameraController? _cameraController;
  List<CameraDescription> _cameras = [];
  int _selectedCameraIdx = 0;
  bool _isInitializingMedia = false;
  bool _permissionGranted = false;
  bool _permissionPermanentlyDenied = false;
  String? _mediaError;

  bool _isMicMuted = false;
  bool _isCameraOff = false;
  bool _isTorchOn = false;

  late int _viewerCount;
  int _liveSeconds = 0;
  Timer? _durationTimer;
  Timer? _demoAudienceTimer;
  String? _giftBannerText;
  bool _initialized = false;

  static const _sampleDemoComments = [
    ('Rohan', 'Namaste Guruji! DOB 14/05/1998, job change kab hoga?'),
    ('Priya', 'Very accurate reading earlier, thank you!'),
    ('Vikash', 'Please check career growth for Leo ascendant'),
    ('Neha', 'Radhe Radhe 🙏'),
  ];
  int _demoIdx = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _viewerCount = widget.session.initialViewers + 1;
    _comments.add(LiveComment(
      id: 'welcome',
      senderName: 'System',
      text: widget.isBroadcaster
          ? 'Broadcast live! Your camera & microphone are active.'
          : 'Welcome to ${widget.session.host.name}\'s Live Session!',
      isSystem: true,
    ));

    _durationTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _liveSeconds++);
    });

    if (widget.isBroadcaster) {
      _requestPermissionsAndStartCamera();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!widget.isBroadcaster || !_permissionGranted) return;
    final ctrl = _cameraController;
    if (ctrl == null || !ctrl.value.isInitialized) return;

    if (state == AppLifecycleState.inactive) {
      ctrl.dispose();
      _cameraController = null;
    } else if (state == AppLifecycleState.resumed && !_isCameraOff) {
      _startCameraAtIndex(_selectedCameraIdx);
    }
  }

  Future<void> _requestPermissionsAndStartCamera() async {
    setState(() {
      _isInitializingMedia = true;
      _mediaError = null;
      _permissionPermanentlyDenied = false;
    });

    try {
      if (!kIsWeb) {
        final statuses = await [
          Permission.camera,
          Permission.microphone,
        ].request();

        final camStatus = statuses[Permission.camera]!;
        final micStatus = statuses[Permission.microphone]!;

        if (camStatus.isPermanentlyDenied || micStatus.isPermanentlyDenied) {
          if (!mounted) return;
          setState(() {
            _isInitializingMedia = false;
            _permissionGranted = false;
            _permissionPermanentlyDenied = true;
            _mediaError =
                'Camera & Microphone permissions were permanently denied. Enable them in App Settings to go live.';
          });
          return;
        }

        if (!camStatus.isGranted || !micStatus.isGranted) {
          if (!mounted) return;
          setState(() {
            _isInitializingMedia = false;
            _permissionGranted = false;
            _mediaError =
                'Both Camera and Microphone permissions are required to start a live broadcast.';
          });
          return;
        }
      }

      _permissionGranted = true;
      _cameras = await availableCameras();
      if (_cameras.isEmpty) {
        if (!mounted) return;
        setState(() {
          _isInitializingMedia = false;
          _mediaError = 'No camera detected on this device.';
        });
        return;
      }

      // Prefer front camera for astrologer live broadcast
      final frontIdx = _cameras.indexWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
      );
      _selectedCameraIdx = frontIdx != -1 ? frontIdx : 0;

      await _startCameraAtIndex(_selectedCameraIdx);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isInitializingMedia = false;
        _mediaError = 'Failed to start camera/audio: $e';
      });
    }
  }

  Future<void> _startCameraAtIndex(int index) async {
    if (_cameras.isEmpty) return;
    final oldCtrl = _cameraController;
    _cameraController = null;
    await oldCtrl?.dispose();

    final controller = CameraController(
      _cameras[index],
      ResolutionPreset.medium,
      enableAudio: !_isMicMuted,
    );

    try {
      await controller.initialize();
      if (!mounted) {
        await controller.dispose();
        return;
      }
      setState(() {
        _cameraController = controller;
        _isInitializingMedia = false;
        _isTorchOn = false;
      });
    } on CameraException catch (e) {
      await controller.dispose();
      if (!mounted) return;
      setState(() {
        _isInitializingMedia = false;
        _mediaError = 'Camera error (${e.code}): ${e.description ?? ''}';
      });
    }
  }

  Future<void> _flipCamera() async {
    if (_cameras.length < 2 || _isCameraOff) return;
    setState(() => _isInitializingMedia = true);
    _selectedCameraIdx = (_selectedCameraIdx + 1) % _cameras.length;
    await _startCameraAtIndex(_selectedCameraIdx);
  }

  Future<void> _toggleMic() async {
    setState(() => _isMicMuted = !_isMicMuted);
    if (!_isCameraOff && _permissionGranted) {
      await _startCameraAtIndex(_selectedCameraIdx);
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        duration: const Duration(seconds: 1),
        content: Text(_isMicMuted ? 'Microphone muted' : 'Microphone live'),
      ),
    );
  }

  Future<void> _toggleCamera() async {
    if (!_permissionGranted) return;
    if (_isCameraOff) {
      setState(() {
        _isCameraOff = false;
        _isInitializingMedia = true;
      });
      await _startCameraAtIndex(_selectedCameraIdx);
    } else {
      final oldCtrl = _cameraController;
      setState(() {
        _isCameraOff = true;
        _cameraController = null;
        _isTorchOn = false;
      });
      await oldCtrl?.dispose();
    }
  }

  Future<void> _toggleTorch() async {
    final ctrl = _cameraController;
    if (ctrl == null || !ctrl.value.isInitialized) return;
    if (_cameras[_selectedCameraIdx].lensDirection == CameraLensDirection.front) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          duration: Duration(seconds: 1),
          content: Text('Flashlight is available on the rear camera.'),
        ),
      );
      return;
    }
    try {
      final next = !_isTorchOn;
      await ctrl.setFlashMode(next ? FlashMode.torch : FlashMode.off);
      if (mounted) setState(() => _isTorchOn = next);
    } catch (_) {}
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final appState = AppStateScope.of(context);
    if (AppConfig.demoMode) {
      _demoAudienceTimer = Timer.periodic(const Duration(seconds: 4), (_) {
        if (!mounted) return;
        final (name, msg) = _sampleDemoComments[_demoIdx % _sampleDemoComments.length];
        _demoIdx++;
        setState(() {
          _comments.add(LiveComment(id: 'demo_$_demoIdx', senderName: name, text: msg));
        });
        _scrollToBottom();
      });
    } else {
      _socketService.connect();
      _socketService.joinLiveRoom(widget.session.id, appState.userName);
      _socketService.onLiveViewerCount((count) {
        if (mounted) setState(() => _viewerCount = count);
      });
      _socketService.onLiveComment((data) {
        if (!mounted) return;
        setState(() {
          _comments.add(LiveComment(
            id: data['id']?.toString() ?? '${DateTime.now().millisecondsSinceEpoch}',
            senderName: data['senderName']?.toString() ?? 'Viewer',
            text: data['text']?.toString() ?? '',
            isSystem: data['isSystem'] == true,
          ));
        });
        _scrollToBottom();
      });
      _socketService.onLiveGift((data) {
        if (!mounted) return;
        _showGiftBanner('${data['senderName']} sent ${data['giftEmoji']} ${data['giftName']}!');
      });
    }
  }

  final List<String> _myLiveCommentHistory = [];

  void _sendComment() {
    final rawText = _commentCtrl.text.trim();
    if (rawText.isEmpty) return;
    final appState = AppStateScope.of(context);
    final guard = ContactGuard.sanitize(rawText, recentOwnMessages: _myLiveCommentHistory);
    _myLiveCommentHistory.add(rawText);
    final text = guard.sanitizedText;
    if (guard.wasMasked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(backgroundColor: Colors.red.shade700, content: Text(guard.warningReason ?? 'Contact info masked.')),
      );
    }

    if (AppConfig.demoMode) {
      setState(() {
        _comments.add(LiveComment(
          id: 'me_${DateTime.now().millisecondsSinceEpoch}',
          senderName: widget.isBroadcaster ? '${appState.userName} (Host)' : appState.userName,
          text: text,
        ));
      });
      _scrollToBottom();
    } else {
      _socketService.sendLiveComment(widget.session.id, appState.userName, text);
    }
    _commentCtrl.clear();
  }

  void _openGiftPicker() {
    final appState = AppStateScope.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Send a Virtual Gift',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                Text('Wallet: ₹${appState.walletBalance.toStringAsFixed(0)}',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 14),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: MockData.virtualGifts.map((gift) {
                return InkWell(
                  onTap: () {
                    Navigator.pop(ctx);
                    _sendGift(gift);
                  },
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 86,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF8E1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFF4B400)),
                    ),
                    child: Column(
                      children: [
                        Text(gift.emoji, style: const TextStyle(fontSize: 28)),
                        const SizedBox(height: 4),
                        Text(gift.name,
                            style: const TextStyle(
                                fontSize: 12, fontWeight: FontWeight.w600)),
                        Text('₹${gift.priceInr.toStringAsFixed(0)}',
                            style: const TextStyle(fontSize: 11, color: Colors.black54)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _sendGift(VirtualGift gift) {
    final appState = AppStateScope.of(context);
    final success = appState.debitWallet(
      amount: gift.priceInr,
      type: 'gift_debit',
      description: 'Sent ${gift.name} to ${widget.session.host.name} (Live)',
    );
    if (!success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Insufficient wallet balance for this gift.'),
          action: SnackBarAction(
            label: 'Recharge',
            onPressed: () {
              Navigator.pop(context);
              widget.onOpenWallet();
            },
          ),
        ),
      );
      return;
    }

    final banner =
        '${appState.userName} sent ${gift.emoji} ${gift.name} (₹${gift.priceInr.toStringAsFixed(0)})!';
    if (AppConfig.demoMode) {
      _showGiftBanner(banner);
    } else {
      _socketService.sendLiveGift(
        roomId: widget.session.id,
        senderName: appState.userName,
        giftName: gift.name,
        giftEmoji: gift.emoji,
        priceInr: gift.priceInr,
      );
    }
  }

  void _showGiftBanner(String banner) {
    setState(() {
      _giftBannerText = banner;
      _comments.add(LiveComment(
        id: 'gift_${DateTime.now().millisecondsSinceEpoch}',
        senderName: 'Gift',
        text: banner,
        isGift: true,
      ));
    });
    _scrollToBottom();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted && _giftBannerText == banner) {
        setState(() => _giftBannerText = null);
      }
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatDuration(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _durationTimer?.cancel();
    _demoAudienceTimer?.cancel();
    _cameraController?.dispose();
    _socketService.leaveLiveRoom(widget.session.id);
    _socketService.dispose();
    _commentCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  Widget _buildVideoStage() {
    // 1. ASTROLOGER BROADCASTER MODE -> Real Device Camera + Microphone
    if (widget.isBroadcaster) {
      if (_isInitializingMedia) {
        return const ColoredBox(
          color: Color(0xFF121224),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(color: Color(0xFFF4B400)),
                SizedBox(height: 12),
                Text('Starting Camera & Microphone...',
                    style: TextStyle(color: Colors.white70)),
              ],
            ),
          ),
        );
      }

      if (_mediaError != null) {
        return ColoredBox(
          color: const Color(0xFF121224),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.videocam_off, size: 54, color: Colors.redAccent),
                  const SizedBox(height: 12),
                  Text(
                    _mediaError!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                  ),
                  const SizedBox(height: 16),
                  FilledButton.icon(
                    onPressed: _permissionPermanentlyDenied
                        ? openAppSettings
                        : _requestPermissionsAndStartCamera,
                    icon: Icon(_permissionPermanentlyDenied
                        ? Icons.settings
                        : Icons.refresh),
                    label: Text(_permissionPermanentlyDenied
                        ? 'Open App Settings'
                        : 'Allow Camera & Mic'),
                    style: FilledButton.styleFrom(
                      backgroundColor: const Color(0xFFF4B400),
                      foregroundColor: const Color(0xFF1A1A2E),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }

      if (_isCameraOff) {
        return ColoredBox(
          color: const Color(0xFF121224),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircleAvatar(
                  radius: 44,
                  backgroundColor: Colors.white12,
                  child: Text(
                    widget.session.host.avatarInitials,
                    style: const TextStyle(
                        fontSize: 30, color: Colors.white, fontWeight: FontWeight.bold),
                  ),
                ),
                const SizedBox(height: 10),
                const Text('Camera Paused (Audio Only)',
                    style: TextStyle(color: Colors.white70)),
                const SizedBox(height: 120),
              ],
            ),
          ),
        );
      }

      final ctrl = _cameraController;
      if (ctrl != null && ctrl.value.isInitialized) {
        final previewSize = ctrl.value.previewSize;
        return ClipRect(
          child: OverflowBox(
            alignment: Alignment.center,
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox(
                width: previewSize?.height ?? 720,
                height: previewSize?.width ?? 1280,
                child: CameraPreview(ctrl),
              ),
            ),
          ),
        );
      }
    }

    // 2. CUSTOMER VIEWER MODE -> Receives remote stream (Agora / Cloudflare HLS)
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF1A1A2E),
            Color(widget.session.host.accentColorValue),
            Colors.black,
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 48,
            backgroundColor: Colors.white24,
            child: Text(
              widget.session.host.avatarInitials,
              style: const TextStyle(
                fontSize: 34,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            widget.session.host.name,
            style: const TextStyle(
                color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0x55000000),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Text(
              'Viewer Stream Stage (${widget.session.streamProvider.toUpperCase()} Ready)',
              style: const TextStyle(color: Colors.white70, fontSize: 12),
            ),
          ),
          const SizedBox(height: 140),
        ],
      ),
    );
  }

  Widget _controlCircle({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    bool highlighted = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: highlighted ? Colors.redAccent : const Color(0x99000000),
            child: IconButton(
              icon: Icon(icon, color: Colors.white, size: 20),
              onPressed: onTap,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 10,
              shadows: [Shadow(color: Colors.black, blurRadius: 4)],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Full-Screen Live Camera (Broadcaster) or Remote Video Stage (Viewer)
            Positioned.fill(child: _buildVideoStage()),

            // Top Status Bar (LIVE + Timer + Viewers + Audio Indicator + Close)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0x99000000),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                              color: Colors.red, shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'LIVE • ${_formatDuration(_liveSeconds)}',
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 11.5),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.visibility, color: Colors.white70, size: 15),
                        const SizedBox(width: 4),
                        Text('$_viewerCount',
                            style: const TextStyle(color: Colors.white, fontSize: 12)),
                      ],
                    ),
                  ),
                  if (widget.isBroadcaster && _permissionGranted) ...[
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: _isMicMuted
                            ? Colors.red.withValues(alpha: 0.85)
                            : Colors.green.withValues(alpha: 0.85),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          Icon(_isMicMuted ? Icons.mic_off : Icons.mic,
                              color: Colors.white, size: 13),
                          const SizedBox(width: 4),
                          Text(
                            _isMicMuted ? 'Muted' : 'Audio On',
                            style: const TextStyle(
                                color: Colors.white,
                                fontSize: 10.5,
                                fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const Spacer(),
                  CircleAvatar(
                    backgroundColor: const Color(0x99000000),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),

            // Right-Side Broadcaster Hardware Controls (Flip, Mic, Cam, Torch)
            if (widget.isBroadcaster && _permissionGranted)
              Positioned(
                top: 76,
                right: 12,
                child: Column(
                  children: [
                    _controlCircle(
                      icon: Icons.cameraswitch,
                      label: 'Flip',
                      onTap: _flipCamera,
                    ),
                    _controlCircle(
                      icon: _isMicMuted ? Icons.mic_off : Icons.mic,
                      label: _isMicMuted ? 'Unmute' : 'Mic',
                      highlighted: _isMicMuted,
                      onTap: _toggleMic,
                    ),
                    _controlCircle(
                      icon: _isCameraOff ? Icons.videocam_off : Icons.videocam,
                      label: _isCameraOff ? 'Cam Off' : 'Cam',
                      highlighted: _isCameraOff,
                      onTap: _toggleCamera,
                    ),
                    _controlCircle(
                      icon: _isTorchOn ? Icons.flash_on : Icons.flash_off,
                      label: 'Flash',
                      highlighted: _isTorchOn,
                      onTap: _toggleTorch,
                    ),
                  ],
                ),
              ),

            // Virtual Gift Alert Banner
            if (_giftBannerText != null)
              Positioned(
                top: 70,
                left: 16,
                right: 76,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: const Color(0xEEF4B400),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Text(
                    _giftBannerText!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Color(0xFF1A1A2E), fontWeight: FontWeight.bold),
                  ),
                ),
              ),

            // Bottom Live Chat Overlay + Input
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.transparent, Color(0xDD000000)],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      height: 200,
                      child: ListView.builder(
                        controller: _scrollCtrl,
                        itemCount: _comments.length,
                        itemBuilder: (_, idx) {
                          final c = _comments[idx];
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 3),
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 6),
                                decoration: BoxDecoration(
                                  color: c.isGift
                                      ? const Color(0xCCF4B400)
                                      : const Color(0x77000000),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  c.isSystem || c.isGift
                                      ? c.text
                                      : '${c.senderName}: ${c.text}',
                                  style: TextStyle(
                                    color: c.isGift
                                        ? const Color(0xFF1A1A2E)
                                        : Colors.white,
                                    fontWeight:
                                        c.isGift ? FontWeight.bold : FontWeight.normal,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _commentCtrl,
                            style: const TextStyle(color: Colors.white),
                            onSubmitted: (_) => _sendComment(),
                            decoration: InputDecoration(
                              hintText: widget.isBroadcaster
                                  ? 'Reply to viewers in live chat...'
                                  : 'Drop your question in live chat...',
                              hintStyle: const TextStyle(color: Colors.white60),
                              filled: true,
                              fillColor: const Color(0x66FFFFFF),
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(24),
                                borderSide: BorderSide.none,
                              ),
                            ),
                          ),
                        ),
                        if (!widget.isBroadcaster) ...[
                          const SizedBox(width: 8),
                          CircleAvatar(
                            backgroundColor: const Color(0xFFF4B400),
                            child: IconButton(
                              icon: const Icon(Icons.card_giftcard,
                                  color: Color(0xFF1A1A2E)),
                              onPressed: _openGiftPicker,
                            ),
                          ),
                        ],
                        const SizedBox(width: 6),
                        CircleAvatar(
                          backgroundColor: Colors.white,
                          child: IconButton(
                            icon: const Icon(Icons.send, color: Color(0xFF1A1A2E)),
                            onPressed: _sendComment,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
