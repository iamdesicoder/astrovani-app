import 'dart:async';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class CallSessionScreen extends StatefulWidget {
  final Astrologer astrologer;
  final String peerName;
  final SessionChannel channel; // call or videoCall
  final double effectiveRatePerMin;
  final bool isPo5;

  const CallSessionScreen({
    super.key,
    required this.astrologer,
    required this.peerName,
    required this.channel,
    required this.effectiveRatePerMin,
    this.isPo5 = false,
  });

  @override
  State<CallSessionScreen> createState() => _CallSessionScreenState();
}

class _CallSessionScreenState extends State<CallSessionScreen> {
  CameraController? _cameraController;
  Timer? _timer;
  int _elapsedSeconds = 0;
  int _remainingSeconds = 600;
  bool _muted = false;
  bool _speakerOn = true;
  bool _camOff = false;
  bool _ended = false;
  bool _initialized = false;

  bool get _isVideo => widget.channel == SessionChannel.videoCall;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final appState = AppStateScope.of(context);
    if (appState.currentRole == UserRole.customer && widget.effectiveRatePerMin > 0) {
      final mins = (appState.walletBalance / widget.effectiveRatePerMin).floor();
      _remainingSeconds = (mins > 0 ? mins : 1) * 60;
    } else {
      _remainingSeconds = 15 * 60;
    }

    if (_isVideo) {
      _initVideoPreview();
    } else {
      _requestMicPermission();
    }

    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted || _ended) {
        t.cancel();
        return;
      }
      final state = AppStateScope.of(context);
      setState(() {
        _elapsedSeconds += 1;
        if (_remainingSeconds > 0) _remainingSeconds -= 1;
      });

      if (state.currentRole == UserRole.customer &&
          _elapsedSeconds % 60 == 0 &&
          widget.effectiveRatePerMin > 0) {
        state.debitWallet(
          amount: widget.effectiveRatePerMin,
          description:
              '1 min ${_isVideo ? "video call" : "call"} with ${widget.astrologer.name}',
        );
      }

      if (_remainingSeconds <= 0) {
        _finishCall(autoEnded: true);
      }
    });
  }

  Future<void> _requestMicPermission() async {
    if (!kIsWeb) {
      await Permission.microphone.request();
    }
  }

  Future<void> _initVideoPreview() async {
    try {
      if (!kIsWeb) {
        final res = await [Permission.camera, Permission.microphone].request();
        if (res[Permission.camera]?.isGranted != true) return;
      }
      final cams = await availableCameras();
      if (cams.isEmpty) return;
      final front = cams.firstWhere(
        (c) => c.lensDirection == CameraLensDirection.front,
        orElse: () => cams.first,
      );
      final ctrl = CameraController(front, ResolutionPreset.medium, enableAudio: true);
      await ctrl.initialize();
      if (!mounted) {
        await ctrl.dispose();
        return;
      }
      setState(() => _cameraController = ctrl);
    } catch (_) {}
  }

  void _finishCall({bool autoEnded = false}) {
    if (_ended) return;
    _ended = true;
    _timer?.cancel();
    final mins = (_elapsedSeconds / 60).ceil();
    final appState = AppStateScope.of(context);
    appState.recordCompletedSession(
      astroId: widget.astrologer.id,
      customerName: appState.currentRole == UserRole.astrologer
          ? widget.peerName
          : appState.userName,
      channel: widget.channel,
      durationMins: mins < 1 ? 1 : mins,
      ratePerMin: widget.effectiveRatePerMin,
    );
    if (!mounted) return;
    if (autoEnded) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Session ended automatically — wallet balance reached ₹0.')),
      );
    }
    Navigator.pop(context);
  }

  String _fmt(int sec) {
    final m = (sec ~/ 60).toString().padLeft(2, '0');
    final s = (sec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _timer?.cancel();
    _cameraController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _cameraController;
    final showCamera = _isVideo && !_camOff && ctrl != null && ctrl.value.isInitialized;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Stack(
          children: [
            if (showCamera)
              Positioned.fill(
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.center,
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        width: ctrl.value.previewSize?.height ?? 720,
                        height: ctrl.value.previewSize?.width ?? 1280,
                        child: CameraPreview(ctrl),
                      ),
                    ),
                  ),
                ),
              )
            else
              Positioned.fill(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircleAvatar(
                      radius: 54,
                      backgroundColor: const Color(0xFFE5B23E),
                      child: Text(
                        widget.peerName.isNotEmpty
                            ? widget.peerName.substring(0, 1).toUpperCase()
                            : 'A',
                        style: const TextStyle(
                          fontSize: 40,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      widget.peerName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _isVideo ? 'Video Consultation Connected' : 'Voice Call Connected',
                      style: const TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white12,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${widget.isPo5 ? "PO@5 Offer • " : ""}₹${widget.effectiveRatePerMin.toStringAsFixed(1)}/min  •  Elapsed ${_fmt(_elapsedSeconds)}',
                        style: const TextStyle(color: Color(0xFFF4C44E), fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),

            // Top Timer Pill
            Positioned(
              top: 14,
              left: 16,
              right: 16,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xAA000000),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.timer, color: Color(0xFFF4C44E), size: 16),
                        const SizedBox(width: 6),
                        Text(
                          'Left: ${_fmt(_remainingSeconds)}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xAA000000),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _isVideo ? 'VIDEO CALL' : 'AUDIO CALL',
                      style: const TextStyle(
                        color: Color(0xFFF4C44E),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Bottom Call Controls
            Positioned(
              left: 20,
              right: 20,
              bottom: 28,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
                decoration: BoxDecoration(
                  color: const Color(0xCC1E293B),
                  borderRadius: BorderRadius.circular(32),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _roundBtn(
                      icon: _muted ? Icons.mic_off : Icons.mic,
                      label: _muted ? 'Unmute' : 'Mute',
                      bg: _muted ? Colors.orange : Colors.white24,
                      onTap: () => setState(() => _muted = !_muted),
                    ),
                    if (_isVideo)
                      _roundBtn(
                        icon: _camOff ? Icons.videocam_off : Icons.videocam,
                        label: _camOff ? 'Cam Off' : 'Camera',
                        bg: _camOff ? Colors.orange : Colors.white24,
                        onTap: () => setState(() => _camOff = !_camOff),
                      )
                    else
                      _roundBtn(
                        icon: _speakerOn ? Icons.volume_up : Icons.hearing,
                        label: _speakerOn ? 'Speaker' : 'Earpiece',
                        bg: _speakerOn ? Colors.white24 : Colors.white12,
                        onTap: () => setState(() => _speakerOn = !_speakerOn),
                      ),
                    _roundBtn(
                      icon: Icons.call_end,
                      label: 'End',
                      bg: Colors.red,
                      onTap: () => _finishCall(),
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

  Widget _roundBtn({
    required IconData icon,
    required String label,
    required Color bg,
    required VoidCallback onTap,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircleAvatar(
          radius: 25,
          backgroundColor: bg,
          child: IconButton(
            icon: Icon(icon, color: Colors.white),
            onPressed: onTap,
          ),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
      ],
    );
  }
}
