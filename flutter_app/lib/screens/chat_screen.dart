import 'dart:async';
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../services/socket_service.dart';
import '../state/app_state.dart';

class ChatScreen extends StatefulWidget {
  final Astrologer astrologer;
  final bool isFreeTrial;

  const ChatScreen({
    super.key,
    required this.astrologer,
    required this.isFreeTrial,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _socketService = SocketService();
  final List<ChatMessage> _messages = [];

  late String _sessionId;
  Timer? _localTimer;
  int _remainingSeconds = 0;
  int _elapsedSeconds = 0;
  bool _sessionEnded = false;
  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final appState = AppStateScope.of(context);
    _sessionId = 'sess_${DateTime.now().millisecondsSinceEpoch}';

    if (widget.isFreeTrial) {
      appState.markFreeChatUsed();
      _remainingSeconds = AppConfig.freeTrialSeconds;
    } else {
      final affordableMins =
          (appState.walletBalance / widget.astrologer.ratePerMin).floor();
      _remainingSeconds = affordableMins * 60;
    }

    // Auto-share birth details at start of chat (core Astrotalk UX)
    final bp = appState.primaryBirthProfile;
    _messages.add(ChatMessage(
      id: 'sys_kundli',
      senderRole: 'system',
      senderName: 'System',
      text: bp != null
          ? 'Birth Details Shared Automatically:\n${bp.summaryLine}'
          : 'Consultation started. Share your Date, Time & Place of birth.',
      timestamp: DateTime.now(),
    ));

    _messages.add(ChatMessage(
      id: 'astro_welcome',
      senderRole: 'astrologer',
      senderName: widget.astrologer.name,
      text:
          'Namaste ${appState.userName}! I have received your birth details. Please tell me your main question so I can analyze your chart right away.',
      timestamp: DateTime.now(),
    ));

    if (AppConfig.demoMode) {
      _startDemoMeteringTimer();
    } else {
      _connectLiveSocket(appState);
    }
  }

  void _connectLiveSocket(AppState appState) {
    _socketService.connect();
    _socketService.joinChat(
      sessionId: _sessionId,
      userId: appState.userEmail,
      astrologerId: widget.astrologer.id,
      ratePerMin: widget.astrologer.ratePerMin,
      walletBalance: appState.walletBalance,
      isFreeTrial: widget.isFreeTrial,
    );

    _socketService.onReceiveChatMessage((data) {
      if (!mounted) return;
      if (data['senderRole'] == 'user') return; // Already added optimistically
      setState(() {
        _messages.add(ChatMessage(
          id: data['id']?.toString() ?? '${DateTime.now().millisecondsSinceEpoch}',
          senderRole: data['senderRole']?.toString() ?? 'astrologer',
          senderName: data['senderName']?.toString() ?? widget.astrologer.name,
          text: data['text']?.toString() ?? '',
          timestamp: DateTime.now(),
        ));
      });
      _scrollToBottom();
    });

    _socketService.onTimerTick((data) {
      if (!mounted) return;
      setState(() {
        _remainingSeconds = (data['remainingSeconds'] as num?)?.toInt() ?? _remainingSeconds;
        _elapsedSeconds = (data['elapsedSeconds'] as num?)?.toInt() ?? _elapsedSeconds;
      });
    });

    _socketService.onSessionEnded((data) {
      if (!mounted) return;
      _endSessionLocally(data['reason']?.toString() ?? 'Session ended');
    });
  }

  void _startDemoMeteringTimer() {
    _localTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || _sessionEnded) {
        timer.cancel();
        return;
      }
      final appState = AppStateScope.of(context);
      setState(() {
        _elapsedSeconds += 1;
        if (_remainingSeconds > 0) _remainingSeconds -= 1;
      });

      // Deduct per completed minute during paid consultations
      if (!widget.isFreeTrial && _elapsedSeconds % 60 == 0) {
        appState.debitWallet(
          amount: widget.astrologer.ratePerMin,
          description: '1 min chat with ${widget.astrologer.name}',
        );
      }

      if (_remainingSeconds <= 0) {
        timer.cancel();
        _endSessionLocally(
          widget.isFreeTrial
              ? 'Your 3-minute free trial has ended. Recharge wallet to continue.'
              : 'Wallet balance reached ₹0. Session ended automatically.',
        );
      }
    });
  }

  void _endSessionLocally(String reason) {
    if (_sessionEnded) return;
    setState(() {
      _sessionEnded = true;
      _messages.add(ChatMessage(
        id: 'sys_end',
        senderRole: 'system',
        senderName: 'System',
        text: reason,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();
  }

  void _sendMessage() {
    final text = _msgCtrl.text.trim();
    if (text.isEmpty || _sessionEnded) return;

    final appState = AppStateScope.of(context);
    setState(() {
      _messages.add(ChatMessage(
        id: 'u_${DateTime.now().millisecondsSinceEpoch}',
        senderRole: 'user',
        senderName: appState.userName,
        text: text,
        timestamp: DateTime.now(),
      ));
    });
    _msgCtrl.clear();
    _scrollToBottom();

    if (AppConfig.demoMode) {
      Future.delayed(const Duration(milliseconds: 1100), () {
        if (!mounted || _sessionEnded) return;
        setState(() {
          _messages.add(ChatMessage(
            id: 'a_${DateTime.now().millisecondsSinceEpoch}',
            senderRole: 'astrologer',
            senderName: widget.astrologer.name,
            text: _generateDemoAstrologerReply(text),
            timestamp: DateTime.now(),
          ));
        });
        _scrollToBottom();
      });
    } else {
      _socketService.sendChatMessage(
        sessionId: _sessionId,
        senderName: appState.userName,
        text: text,
      );
    }
  }

  String _generateDemoAstrologerReply(String userText) {
    final lower = userText.toLowerCase();
    if (lower.contains('job') || lower.contains('career') || lower.contains('exam')) {
      return 'Looking at your 10th house and Jupiter transit, a strong career breakthrough window opens over the next 4–6 months. Stay disciplined on Thursdays and avoid rushing contracts.';
    }
    if (lower.contains('marriage') || lower.contains('love') || lower.contains('partner')) {
      return 'Your 7th house Venus placement indicates loyal long-term partnership. Clear communication over the next 60 days will remove misunderstandings.';
    }
    return 'I have checked your planetary Dasha alignment. The current phase favors steady effort and patience. Would you like a specific remedy or timeline breakdown?';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  String _formatClock(int totalSec) {
    final m = (totalSec ~/ 60).toString().padLeft(2, '0');
    final s = (totalSec % 60).toString().padLeft(2, '0');
    return '$m:$s';
  }

  @override
  void dispose() {
    _localTimer?.cancel();
    _socketService.endChat(_sessionId);
    _socketService.dispose();
    _msgCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final lowTime = _remainingSeconds <= 60 && !_sessionEnded;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(widget.astrologer.name, style: const TextStyle(fontSize: 15)),
            Text(
              widget.isFreeTrial
                  ? 'Free First Chat'
                  : '₹${widget.astrologer.ratePerMin.toStringAsFixed(0)}/min',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: lowTime ? Colors.red : const Color(0xFFF4B400),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.timer,
                    size: 15, color: lowTime ? Colors.white : const Color(0xFF1A1A2E)),
                const SizedBox(width: 4),
                Text(
                  _formatClock(_remainingSeconds),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: lowTime ? Colors.white : const Color(0xFF1A1A2E),
                  ),
                ),
              ],
            ),
          ),
          TextButton(
            onPressed: () {
              _localTimer?.cancel();
              _endSessionLocally('You ended the consultation.');
            },
            child: const Text('End', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
      body: Column(
        children: [
          if (lowTime)
            Container(
              width: double.infinity,
              color: Colors.red.shade50,
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
              child: Text(
                'Less than 1 minute remaining! Session will auto-disconnect at 00:00.',
                style: TextStyle(color: Colors.red.shade800, fontSize: 12),
                textAlign: TextAlign.center,
              ),
            ),
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.all(14),
              itemCount: _messages.length,
              itemBuilder: (_, idx) {
                final m = _messages[idx];
                if (m.senderRole == 'system') {
                  return Center(
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFFFE082)),
                      ),
                      child: Text(
                        m.text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 12, color: Color(0xFF5D4037)),
                      ),
                    ),
                  );
                }

                final isUser = m.senderRole == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.76,
                    ),
                    decoration: BoxDecoration(
                      color: isUser ? const Color(0xFF1A1A2E) : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      m.text,
                      style: TextStyle(
                        color: isUser ? Colors.white : Colors.black87,
                        fontSize: 14,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      enabled: !_sessionEnded,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: _sessionEnded
                            ? 'Consultation ended'
                            : 'Ask your question...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        fillColor: Colors.grey.shade100,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor:
                        _sessionEnded ? Colors.grey : const Color(0xFFF4B400),
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Color(0xFF1A1A2E), size: 20),
                      onPressed: _sessionEnded ? null : _sendMessage,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
