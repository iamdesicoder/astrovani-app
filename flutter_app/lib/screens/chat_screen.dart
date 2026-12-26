import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../services/contact_guard.dart';
import '../services/socket_service.dart';
import '../state/app_state.dart';

class ChatScreen extends StatefulWidget {
  final Astrologer astrologer;
  final bool isFreeTrial;
  final String? customerNameOverride;

  const ChatScreen({
    super.key,
    required this.astrologer,
    required this.isFreeTrial,
    this.customerNameOverride,
  });

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _msgCtrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  final _socketService = SocketService();
  final List<ChatMessage> _messages = [];
  final List<String> _myRawHistory = [];
  final List<String> _simUserRawHistory = [];

  late String _sessionId;
  Timer? _localTimer;
  int _remainingSeconds = 0;
  int _elapsedSeconds = 0;
  bool _sessionEnded = false;
  bool _initialized = false;
  int _simUserIdx = 0;

  static const List<String> _simulatedCustomerReplies = [
    'Guruji, is there any energized bracelet or E-Pooja in AstroMall you recommend for my career growth?',
    'My birth date is 14/05/1998 at 07:15 AM in New Delhi. Will Jupiter transit help me?',
    'Can I call you directly on nine nine five five six six four four two two?',
    'Okay Guruji, please suggest the best remedy from AstroMall so I can order it right now!',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    final appState = AppStateScope.of(context);
    _sessionId = 'sess_${DateTime.now().millisecondsSinceEpoch}';
    final custName =
        widget.customerNameOverride ?? appState.primaryBirthProfile?.fullName ?? 'Rohan Malhotra';

    if (widget.isFreeTrial) {
      if (appState.currentRole == UserRole.customer) appState.markFreeChatUsed();
      _remainingSeconds = AppConfig.freeTrialSeconds;
    } else {
      final affordableMins = appState.currentRole == UserRole.astrologer
          ? 15
          : (appState.walletBalance / widget.astrologer.ratePerMin).floor();
      _remainingSeconds = (affordableMins > 0 ? affordableMins : 1) * 60;
    }

    final bp = appState.primaryBirthProfile;
    _messages.add(ChatMessage(
      id: 'sys_kundli',
      senderRole: 'system',
      senderName: 'System',
      text: bp != null
          ? 'Birth Details Shared Automatically:\n${bp.summaryLine}\n\nPrivacy Shield Active: Phone numbers, split digits, spelled numbers & emails are automatically masked.'
          : 'Consultation started. Privacy Shield Active: Sharing personal contact info is blocked.',
      timestamp: DateTime.now(),
    ));

    _messages.add(ChatMessage(
      id: 'welcome_msg',
      senderRole: appState.currentRole == UserRole.astrologer ? 'user' : 'astrologer',
      senderName: appState.currentRole == UserRole.astrologer
          ? custName
          : widget.astrologer.name,
      text: appState.currentRole == UserRole.astrologer
          ? 'Namaste Guruji! I am $custName. Please check my career & suggest any helpful AstroMall remedy.'
          : 'Namaste ${appState.userName}! I am ${widget.astrologer.name}. I have received your birth details — please share your question.',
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
      final incomingRaw = data['text']?.toString() ?? '';
      final guard = ContactGuard.sanitize(incomingRaw);
      setState(() {
        _messages.add(ChatMessage(
          id: data['id']?.toString() ?? '${DateTime.now().millisecondsSinceEpoch}',
          senderRole: data['senderRole']?.toString() ?? 'astrologer',
          senderName: data['senderName']?.toString() ?? widget.astrologer.name,
          text: guard.sanitizedText,
          wasContactMasked: guard.wasMasked,
          timestamp: DateTime.now(),
        ));
      });
      _scrollToBottom();
    });
    _socketService.onTimerTick((data) {
      if (!mounted) return;
      setState(() {
        _remainingSeconds =
            (data['remainingSeconds'] as num?)?.toInt() ?? _remainingSeconds;
        _elapsedSeconds =
            (data['elapsedSeconds'] as num?)?.toInt() ?? _elapsedSeconds;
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

  void _sendRawText(String rawText) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty || _sessionEnded) return;

    final appState = AppStateScope.of(context);
    final myRole =
        appState.currentRole == UserRole.astrologer ? 'astrologer' : 'user';

    // Run Anti-Bypass Contact Guard (single-message, multi-line, word-numbers, & cross-message splits)
    final guard = ContactGuard.sanitize(
      trimmed,
      recentOwnMessages: _myRawHistory,
    );
    _myRawHistory.add(trimmed);
    if (_myRawHistory.length > 10) {
      _myRawHistory.removeAt(0);
    }

    final textToSend = guard.sanitizedText;

    setState(() {
      _messages.add(ChatMessage(
        id: 'm_${DateTime.now().millisecondsSinceEpoch}_${_messages.length}',
        senderRole: myRole,
        senderName: myRole == 'astrologer' ? widget.astrologer.name : appState.userName,
        text: textToSend,
        wasContactMasked: guard.wasMasked,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();

    if (guard.wasMasked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          duration: const Duration(seconds: 3),
          content: Text(
            guard.warningReason ??
                'Contact details are masked automatically by Astro With You Privacy Shield.',
          ),
        ),
      );
    }

    if (AppConfig.demoMode && myRole == 'user' && !guard.wasMasked) {
      Future.delayed(const Duration(milliseconds: 900), () {
        if (!mounted || _sessionEnded) return;
        setState(() {
          _messages.add(ChatMessage(
            id: 'a_${DateTime.now().millisecondsSinceEpoch}',
            senderRole: 'astrologer',
            senderName: widget.astrologer.name,
            text:
                'Based on your Dasha and Jupiter transit, steady discipline over the next 4 months brings strong career progress.',
            timestamp: DateTime.now(),
          ));
        });
        _scrollToBottom();
      });
    } else if (!AppConfig.demoMode) {
      _socketService.sendChatMessage(
        sessionId: _sessionId,
        senderName:
            myRole == 'astrologer' ? widget.astrologer.name : appState.userName,
        text: textToSend,
        senderRole: myRole,
      );
    }
  }

  void _sendMessage() {
    final rawText = _msgCtrl.text;
    _msgCtrl.clear();
    _sendRawText(rawText);
  }

  /// Simulate an incoming customer message while testing on the Astrologer side
  void _simulateIncomingCustomerMessage() {
    if (_sessionEnded) return;
    final raw = _simulatedCustomerReplies[_simUserIdx % _simulatedCustomerReplies.length];
    _simUserIdx++;
    final guard = ContactGuard.sanitize(raw, recentOwnMessages: _simUserRawHistory);
    _simUserRawHistory.add(raw);

    setState(() {
      _messages.add(ChatMessage(
        id: 'sim_u_${DateTime.now().millisecondsSinceEpoch}',
        senderRole: 'user',
        senderName: widget.customerNameOverride ?? 'Rohan Malhotra',
        text: guard.sanitizedText,
        wasContactMasked: guard.wasMasked,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();

    if (guard.wasMasked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: const Text(
            'Incoming customer message attempted to share a spelled-out phone number — masked automatically!',
          ),
        ),
      );
    }
  }

  /// 1-Tap Anti-Bypass Verification Sheet so the client can test every bypass pattern instantly
  void _openAntiBypassTestSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.shield_outlined, color: Color(0xFF0F172A)),
                SizedBox(width: 8),
                Text(
                  'Test Anti-Bypass Contact Guard',
                  style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              'Tap any test below to send it in this chat and verify automatic masking:',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            ListTile(
              dense: true,
              leading: const Icon(Icons.looks_one_outlined, color: Colors.red),
              title: const Text('Split Across Messages: 99 → 55 → 66 → 44 → 22'),
              subtitle: const Text('Sends 5 separate messages to test rolling detection'),
              onTap: () async {
                Navigator.pop(ctx);
                const chunks = ['99', '55', '66', '44', '22'];
                for (final c in chunks) {
                  if (!mounted || _sessionEnded) break;
                  _sendRawText(c);
                  await Future.delayed(const Duration(milliseconds: 350));
                }
              },
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.format_list_numbered, color: Colors.red),
              title: const Text('Vertical Multi-Line: 99 / 55 / 66 / 44 / 22'),
              subtitle: const Text('Single message with line breaks'),
              onTap: () {
                Navigator.pop(ctx);
                _sendRawText('99\n55\n66\n44\n22');
              },
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.record_voice_over, color: Colors.red),
              title: const Text('Spelled-Out Words'),
              subtitle: const Text('nine nine five five six six four four two two'),
              onTap: () {
                Navigator.pop(ctx);
                _sendRawText('nine nine five five six six four four two two');
              },
            ),
            ListTile(
              dense: true,
              leading: const Icon(Icons.alternate_email, color: Colors.red),
              title: const Text('Email & Social Bypass'),
              subtitle: const Text('Reach me at test.user@gmail.com or WhatsApp me'),
              onTap: () {
                Navigator.pop(ctx);
                _sendRawText('Reach me at test.user@gmail.com or WhatsApp me');
              },
            ),
          ],
        ),
      ),
    );
  }

  /// ASTROLOGER FEATURE: Recommend any Marketplace product directly inside consultation chat
  void _openRecommendProductSheet() {
    final appState = AppStateScope.of(context);
    final products = appState.activeAstromallProducts;
    String search = '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final filtered = products.where((p) {
            if (search.trim().isEmpty) return true;
            final q = search.toLowerCase();
            return p.name.toLowerCase().contains(q) ||
                p.category.toLowerCase().contains(q);
          }).toList();

          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.72,
            maxChildSize: 0.92,
            builder: (_, scrollCtrl) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.storefront, color: Color(0xFFE5B23E)),
                      const SizedBox(width: 8),
                      const Expanded(
                        child: Text(
                          'Recommend Marketplace Item in Chat',
                          style: TextStyle(
                              fontSize: 16.5, fontWeight: FontWeight.bold),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    onChanged: (v) => setSheetState(() => search = v),
                    decoration: const InputDecoration(
                      hintText: 'Search Bracelets, Gemstones, E-Pooja...',
                      prefixIcon: Icon(Icons.search),
                      isDense: true,
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(child: Text('No active marketplace items found.'))
                        : ListView.builder(
                            controller: scrollCtrl,
                            itemCount: filtered.length,
                            itemBuilder: (_, idx) {
                              final p = filtered[idx];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 10),
                                child: ListTile(
                                  leading: _productThumb(p, size: 48),
                                  title: Text(
                                    p.name,
                                    style: const TextStyle(
                                        fontWeight: FontWeight.bold, fontSize: 13.5),
                                  ),
                                  subtitle: Text(
                                    '${p.category} • ₹${p.priceInr.toStringAsFixed(0)}\n${p.benefit}',
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 11.5),
                                  ),
                                  isThreeLine: true,
                                  trailing: FilledButton(
                                    onPressed: () {
                                      Navigator.pop(ctx);
                                      _sendProductRecommendation(p);
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF0F172A),
                                      foregroundColor: const Color(0xFFF4C44E),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                    ),
                                    child: const Text('Suggest',
                                        style: TextStyle(fontSize: 12)),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _sendProductRecommendation(AstromallProduct product) {
    if (_sessionEnded) return;
    final appState = AppStateScope.of(context);

    setState(() {
      _messages.add(ChatMessage(
        id: 'rec_${DateTime.now().millisecondsSinceEpoch}',
        senderRole: 'astrologer',
        senderName: widget.astrologer.name,
        text:
            'Recommended AstroMall Remedy: ${product.name} (₹${product.priceInr.toStringAsFixed(0)})',
        recommendedProduct: product,
        timestamp: DateTime.now(),
      ));
    });
    _scrollToBottom();

    appState.addSuggestedRemedy(
      SuggestedRemedy(
        id: 'rem_${DateTime.now().millisecondsSinceEpoch}',
        customerName:
            widget.customerNameOverride ?? appState.primaryBirthProfile?.fullName ?? 'Rohan Malhotra',
        userCode: 'AWY-CHAT',
        astrologerName: widget.astrologer.name,
        remedyTitle: product.name,
        category: product.category,
        details: product.benefit,
        priceInr: product.priceInr,
        isPaidRemedy: true,
        isBooked: false,
        createdAt: DateTime.now(),
      ),
    );

    if (AppConfig.demoMode) {
      Future.delayed(const Duration(milliseconds: 1100), () {
        if (!mounted || _sessionEnded) return;
        setState(() {
          _messages.add(ChatMessage(
            id: 'sim_ack_${DateTime.now().millisecondsSinceEpoch}',
            senderRole: 'user',
            senderName: widget.customerNameOverride ?? 'Rohan Malhotra',
            text:
                'Thank you Guruji! I can see "${product.name}" (₹${product.priceInr.toStringAsFixed(0)}) right here in chat.',
            timestamp: DateTime.now(),
          ));
        });
        _scrollToBottom();
      });
    } else {
      _socketService.sendChatMessage(
        sessionId: _sessionId,
        senderName: widget.astrologer.name,
        text:
            'Recommended AstroMall Item: ${product.name} (₹${product.priceInr.toStringAsFixed(0)})',
        senderRole: 'astrologer',
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('"${product.name}" recommended in chat & synced to Remedies!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _buyRecommendedProduct(AstromallProduct product) {
    final appState = AppStateScope.of(context);
    if (appState.walletBalance < product.priceInr) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: Colors.red.shade700,
          content: Text(
            'Insufficient wallet balance (₹${appState.walletBalance.toStringAsFixed(0)}). Recharge ₹${product.priceInr.toStringAsFixed(0)} in Wallet.',
          ),
        ),
      );
      return;
    }

    final ok = appState.purchaseAstromallProduct(product: product);
    if (ok) {
      setState(() {
        _messages.add(ChatMessage(
          id: 'sys_buy_${DateTime.now().millisecondsSinceEpoch}',
          senderRole: 'system',
          senderName: 'System',
          text:
              'Order Confirmed: ${product.name} (₹${product.priceInr.toStringAsFixed(0)}) purchased from AstroMall!',
          timestamp: DateTime.now(),
        ));
      });
      _scrollToBottom();
    }
  }

  Widget _productThumb(AstromallProduct p, {double size = 56}) {
    final path = p.imagePaths.isNotEmpty ? p.imagePaths.first : null;
    if (!kIsWeb && path != null && File(path).existsSync()) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: Image.file(File(path), width: size, height: size, fit: BoxFit.cover),
      );
    }
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A),
        borderRadius: BorderRadius.circular(10),
      ),
      child: const Icon(Icons.auto_awesome, color: Color(0xFFF4C44E), size: 24),
    );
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
        backgroundColor: const Color(0xFF0F172A),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isAstroSide
                  ? (widget.customerNameOverride ?? 'Rohan Malhotra (Demo Chat)')
                  : widget.astrologer.name,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
            ),
            Text(
              widget.isFreeTrial
                  ? 'Free Trial Session • Privacy Shield ON'
                  : '₹${widget.astrologer.ratePerMin.toStringAsFixed(0)}/min • Privacy Shield ON',
              style: const TextStyle(fontSize: 11, color: Color(0xFFF4C44E)),
            ),
          ],
        ),
        actions: [
          if (isAstroSide && !_sessionEnded)
            IconButton(
              tooltip: 'Suggest AstroMall Item',
              icon: const Icon(Icons.storefront_outlined, color: Color(0xFFF4C44E)),
              onPressed: _openRecommendProductSheet,
            ),
          Container(
            margin: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: lowTime ? Colors.red : const Color(0xFFE5B23E),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(Icons.timer,
                    size: 15,
                    color: lowTime ? Colors.white : const Color(0xFF0F172A)),
                const SizedBox(width: 4),
                Text(
                  _formatClock(_remainingSeconds),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: lowTime ? Colors.white : const Color(0xFF0F172A),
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
          // Privacy Shield Bar
          Container(
            width: double.infinity,
            color: const Color(0xFF1E293B),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: const Row(
              children: [
                Icon(Icons.shield_outlined, color: Color(0xFFF4C44E), size: 15),
                SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Anti-Bypass Protection: Phone numbers, split digits, spelled numbers & emails are automatically masked.',
                    style: TextStyle(color: Colors.white70, fontSize: 10.5),
                  ),
                ),
              ],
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
                      padding:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE5B23E)),
                      ),
                      child: Text(
                        m.text,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            fontSize: 12, color: Color(0xFF0F172A)),
                      ),
                    ),
                  );
                }

                final isMine =
                    (isAstroSide && m.senderRole == 'astrologer') ||
                    (!isAstroSide && m.senderRole == 'user');

                // Rich Marketplace Product Recommendation Card in Chat
                if (m.recommendedProduct != null) {
                  final prod = m.recommendedProduct!;
                  return Align(
                    alignment:
                        isMine ? Alignment.centerRight : Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      padding: const EdgeInsets.all(12),
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.of(context).size.width * 0.84,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBF0),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: const Color(0xFFE5B23E), width: 1.5),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.storefront,
                                  size: 15, color: Color(0xFFB8860B)),
                              SizedBox(width: 5),
                              Text(
                                'RECOMMENDED ASTROMALL ITEM',
                                style: TextStyle(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFFB8860B),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _productThumb(prod, size: 54),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      prod.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    Text(
                                      prod.category,
                                      style: TextStyle(
                                          fontSize: 11.5,
                                          color: Colors.grey.shade700),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '₹${prod.priceInr.toStringAsFixed(0)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                        color: Color(0xFF16A34A),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(
                            prod.benefit,
                            style: const TextStyle(
                                fontSize: 12, color: Color(0xFF334155)),
                          ),
                          const SizedBox(height: 10),
                          if (!isAstroSide)
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                onPressed: () => _buyRecommendedProduct(prod),
                                icon: const Icon(Icons.shopping_bag, size: 16),
                                label: const Text('Buy Now from Wallet'),
                                style: FilledButton.styleFrom(
                                  backgroundColor: const Color(0xFF0F172A),
                                  foregroundColor: const Color(0xFFF4C44E),
                                ),
                              ),
                            )
                          else
                            const Text(
                              '✓ Delivered to Customer with instant Buy Now button',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.green,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                }

                return Align(
                  alignment:
                      isMine ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.symmetric(
                        horizontal: 14, vertical: 10),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    decoration: BoxDecoration(
                      color: m.wasContactMasked
                          ? Colors.red.shade50
                          : (isMine
                              ? const Color(0xFF0F172A)
                              : Colors.grey.shade200),
                      borderRadius: BorderRadius.circular(14),
                      border: m.wasContactMasked
                          ? Border.all(color: Colors.red.shade300)
                          : null,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          m.text,
                          style: TextStyle(
                            color: m.wasContactMasked
                                ? Colors.red.shade900
                                : (isMine ? Colors.white : Colors.black87),
                            fontSize: 14,
                          ),
                        ),
                        if (m.wasContactMasked) ...[
                          const SizedBox(height: 3),
                          Text(
                            'Contact detail masked by Privacy Shield',
                            style: TextStyle(
                                fontSize: 10,
                                color: Colors.red.shade700,
                                fontStyle: FontStyle.italic),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),

          // Quick Action Strip (Suggest AstroMall Item + Test Anti-Bypass + Simulate Customer)
          if (!_sessionEnded)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 2),
              color: Theme.of(context).cardColor,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    if (isAstroSide) ...[
                      ActionChip(
                        avatar: const Icon(Icons.storefront,
                            size: 16, color: Color(0xFFF4C44E)),
                        label: const Text(
                          'Suggest AstroMall Item',
                          style: TextStyle(
                            color: Color(0xFFF4C44E),
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        backgroundColor: const Color(0xFF0F172A),
                        onPressed: _openRecommendProductSheet,
                      ),
                      const SizedBox(width: 8),
                      ActionChip(
                        avatar: const Icon(Icons.person_outline, size: 16),
                        label: const Text('Simulate User Msg',
                            style: TextStyle(fontSize: 11.5)),
                        onPressed: _simulateIncomingCustomerMessage,
                      ),
                      const SizedBox(width: 8),
                    ],
                    ActionChip(
                      avatar: const Icon(Icons.shield_outlined,
                          size: 16, color: Colors.red),
                      label: const Text(
                        'Test Anti-Bypass',
                        style: TextStyle(
                            fontSize: 11.5, fontWeight: FontWeight.w600),
                      ),
                      onPressed: _openAntiBypassTestSheet,
                    ),
                  ],
                ),
              ),
            ),

          SafeArea(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: Theme.of(context).cardColor,
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Row(
                children: [
                  if (isAstroSide) ...[
                    Tooltip(
                      message: 'Recommend AstroMall Product',
                      child: InkWell(
                        onTap: _sessionEnded ? null : _openRecommendProductSheet,
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          padding: const EdgeInsets.all(9),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F172A),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          child: const Icon(Icons.storefront,
                              color: Color(0xFFF4C44E), size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: TextField(
                      controller: _msgCtrl,
                      enabled: !_sessionEnded,
                      minLines: 1,
                      maxLines: 3,
                      onSubmitted: (_) => _sendMessage(),
                      decoration: InputDecoration(
                        hintText: _sessionEnded
                            ? 'Consultation ended'
                            : isAstroSide
                                ? 'Reply or tap Suggest AstroMall Item...'
                                : 'Type your message...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(24),
                          borderSide: BorderSide.none,
                        ),
                        filled: true,
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor:
                        _sessionEnded ? Colors.grey : const Color(0xFFE5B23E),
                    child: IconButton(
                      icon: const Icon(Icons.send,
                          color: Color(0xFF0F172A), size: 20),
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
