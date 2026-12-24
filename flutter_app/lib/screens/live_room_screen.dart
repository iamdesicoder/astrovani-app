import 'dart:async';
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../services/socket_service.dart';
import '../state/app_state.dart';

class LiveRoomScreen extends StatefulWidget {
  final LiveSessionItem session;
  final VoidCallback onOpenWallet;

  const LiveRoomScreen({
    super.key,
    required this.session,
    required this.onOpenWallet,
  });

  @override
  State<LiveRoomScreen> createState() => _LiveRoomScreenState();
}

class _LiveRoomScreenState extends State<LiveRoomScreen> {
  final _commentCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _socketService = SocketService();
  final List<LiveComment> _comments = [];

  late int _viewerCount;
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
    _viewerCount = widget.session.initialViewers + 1;
    _comments.add(LiveComment(
      id: 'welcome',
      senderName: 'System',
      text: 'Welcome to ${widget.session.host.name}\'s Live Session!',
      isSystem: true,
    ));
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
          _comments.add(LiveComment(
            id: 'demo_$_demoIdx',
            senderName: name,
            text: msg,
          ));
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
        final banner =
            '${data['senderName']} sent ${data['giftEmoji']} ${data['giftName']}!';
        _showGiftBanner(banner);
      });
    }
  }

  void _sendComment() {
    final text = _commentCtrl.text.trim();
    if (text.isEmpty) return;
    final appState = AppStateScope.of(context);

    if (AppConfig.demoMode) {
      setState(() {
        _comments.add(LiveComment(
          id: 'me_${DateTime.now().millisecondsSinceEpoch}',
          senderName: appState.userName,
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
                const Text(
                  'Send a Virtual Gift',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
                Text(
                  'Wallet: ₹${appState.walletBalance.toStringAsFixed(0)}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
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
                            style: const TextStyle(
                                fontSize: 11, color: Colors.black54)),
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

    final banner = '${appState.userName} sent ${gift.emoji} ${gift.name} (₹${gift.priceInr.toStringAsFixed(0)})!';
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

  @override
  void dispose() {
    _demoAudienceTimer?.cancel();
    _socketService.leaveLiveRoom(widget.session.id);
    _socketService.dispose();
    _commentCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // Video Stage Placeholder (Swap with AgoraVideoView / Cloudflare HLS / YouTube Player)
            Positioned.fill(
              child: Container(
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
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0x55000000),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        'Video Stream Container (${widget.session.streamProvider.toUpperCase()} Ready)',
                        style: const TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 140),
                  ],
                ),
              ),
            ),

            // Top Bar (Host Info, Viewer Count, Close)
            Positioned(
              top: 12,
              left: 12,
              right: 12,
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0x88000000),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 6),
                        const Text(
                          'LIVE',
                          style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 12),
                        ),
                        const SizedBox(width: 10),
                        const Icon(Icons.visibility, color: Colors.white70, size: 15),
                        const SizedBox(width: 4),
                        Text(
                          '$_viewerCount',
                          style: const TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  CircleAvatar(
                    backgroundColor: const Color(0x88000000),
                    child: IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ),
                ],
              ),
            ),

            // Animated Virtual Gift Toast
            if (_giftBannerText != null)
              Positioned(
                top: 70,
                left: 16,
                right: 16,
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
                      color: Color(0xFF1A1A2E),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

            // Bottom Real-Time Scrolling Live Chat + Input + Gift Button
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
                      height: 210,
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
                                    color: c.isGift ? const Color(0xFF1A1A2E) : Colors.white,
                                    fontWeight: c.isGift ? FontWeight.bold : FontWeight.normal,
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
                              hintText: 'Drop your question in live chat...',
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
                        const SizedBox(width: 8),
                        CircleAvatar(
                          backgroundColor: const Color(0xFFF4B400),
                          child: IconButton(
                            icon: const Icon(Icons.card_giftcard,
                                color: Color(0xFF1A1A2E)),
                            onPressed: _openGiftPicker,
                          ),
                        ),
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
