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
      if (appState.currentRole == UserRole.customer) appState.markFreeChatUsed();
      _remainingSeconds = AppConfig.freeTrialSeconds;
    } else {
      final affordableMins = appState.currentRole == UserRole.astrologer
          ? 10
          : (appState.walletBalance / widget.astrologer.ratePerMin).floor();
      _remainingSeconds = affordableMins * 60;
    }

    final bp = appState.primaryBirthProfile;
    _messages.add(ChatMessage(
      id: 'sys_kundli',
      senderRole: 'system',
      senderName: 'System',
      text: bp != null
          ? 'Birth Details Shared Automatically:\n${bp.summaryLine}'
          : 'Consultation started.',
      timestamp: DateTime.now(),
    ));

    _messages.add(ChatMessage(
      id: 'welcome_msg',
      senderRole: appState.currentRole == UserRole.astrologer ? 'user' : 'astrologer',
      senderName: appState.currentRole == UserRole.astrologer
          ? 'Customer'
          : widget.astrologer.name,
      text: appState.currentRole == UserRole.astrologer
          ? 'Namaste Guruji! Please check my career and marriage prospects from my birth chart.'
          : 'Namaste ${appState.userName}! I have received your birth details. Please share your question.',
      timestamp: DateTime.now(),
    ));

    if (AppConfig.demoMode) {
      _startDemoTimer();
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

  void _startDemoTimer() {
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

      if (!widget.isFreeTrial &&
          appState.currentRole == UserRole.customer &&
          _elapsedSeconds % 60 == 0) {
        appState.debitWallet(
          amount: widget.astrologer.ratePerMin,
          description: '1 min chat with ${widget.astrologer.name}',
        );
      }

      if (_remainingSeconds <= 0) {
        timer.cancel();
        _endSessionLocally('Consultation timer reached 00:00.');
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
    final myRole = appState.currentRole == UserRole.astrologer ? 'astrologer' : 'user';

    setState(() {
      _messages.add(ChatMessage(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}',
        senderRole: myRole,
        senderName: appState.userName,
        text: text,
        timestamp: DateTime.now(),
      ));
    });
    _msgCtrl.clear();
    _scrollToBottom();

    if (AppConfig.demoMode && myRole == 'user') {
      Future.delayed(const Duration(milliseconds: 1000), () {
        if (!mounted || _sessionEnded) return;
        setState(() {
          _messages.add(ChatMessage(
            id: 'a_${DateTime.now().millisecondsSinceEpoch}',
            senderRole: 'astrologer',
            senderName: widget.astrologer.name,
            text:
                'Based on your Dasha and Jupiter transit, steady discipline over the next 4 months brings positive results. Let me know if you want a simple remedy.',
            timestamp: DateTime.now(),
          ));
        });
        _scrollToBottom();
      });
    } else if (!AppConfig.demoMode) {
      _socketService.sendChatMessage(
        sessionId: _sessionId,
        senderName: appState.userName,
        text: text,
        senderRole: myRole,
      );
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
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
    final appState = AppStateScope.of(context);
    final isAstroSide = appState.currentRole == UserRole.astrologer;
    final lowTime = _remainingSeconds <= 60 && !_sessionEnded;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAstroSide ? 'Customer Consultation' : widget.astrologer.name,
              style: const TextStyle(fontSize: 15),
            ),
            Text(
              widget.isFreeTrial
                  ? 'Free Trial Session'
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
              _endSessionLocally('Consultation ended.');
            },
            child: const Text('End', style: TextStyle(color: Colors.redAccent)),
          ),
        ],
      ),
      body: Column(
        children: [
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

                final isMine =
                    (isAstroSide && m.senderRole == 'astrologer') ||
                    (!isAstroSide && m.senderRole == 'user');
                return Align(
                  alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.76,
                    ),
                    decoration: BoxDecoration(
                      color: isMine ? const Color(0xFF1A1A2E) : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Text(
                      m.text,
                      style: TextStyle(
                        color: isMine ? Colors.white : Colors.black87,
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
                            : 'Type your message...',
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
