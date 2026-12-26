import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/mock_data.dart';
import '../models/models.dart';
import '../services/contact_guard.dart';
import '../services/pseudonym_generator.dart';

class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  UserRole _currentRole = UserRole.customer;
  String _userName = 'Guest User';
  String _userEmail = 'demo@astrowithyou.com';

  double _walletBalance = 100.0;
  bool _freeChatAvailable = true;
  String _appLanguageCode = 'en';
  bool _isDarkMode = false;
  final Map<String, String> _registeredUserGmails = {
    'demo.user@gmail.com': 'Aarav Verma',
    'rohan.malhotra@gmail.com': 'Rohan Malhotra',
  };

  final List<Astrologer> _astrologers = List<Astrologer>.from(MockData.initialAstrologers);
  final List<AstrologerKycApplication> _kycApplications =
      List<AstrologerKycApplication>.from(MockData.initialKycApplications);
  final List<IncomingChatRequest> _incomingChats =
      List<IncomingChatRequest>.from(MockData.initialIncomingChats);
  final List<AstrologerPayoutRequest> _payoutRequests =
      List<AstrologerPayoutRequest>.from(MockData.initialPayouts);
  final List<PaidSessionLead> _paidLeads = List<PaidSessionLead>.from(MockData.initialPaidLeads);
  final List<LoyalUserItem> _loyalUsers = List<LoyalUserItem>.from(MockData.initialLoyalUsers);
  final List<WaitlistEntry> _waitlist = List<WaitlistEntry>.from(MockData.initialWaitlist);
  final List<SuggestedRemedy> _remedies = List<SuggestedRemedy>.from(MockData.initialRemedies);
  final List<AstroReview> _reviews = List<AstroReview>.from(MockData.initialReviews);
  final List<PartnerNotice> _notices = List<PartnerNotice>.from(MockData.initialNotices);
  final List<OrderRecord> _orderHistory = List<OrderRecord>.from(MockData.initialOrderHistory);
  final List<AstromallProduct> _astromallProducts =
      List<AstromallProduct>.from(MockData.astromallProducts);
  final List<AstromallOrder> _astromallOrders =
      List<AstromallOrder>.from(MockData.initialAstromallOrders);
  final List<AssistantThread> _assistantThreads =
      List<AssistantThread>.from(MockData.initialAssistantThreads);
  final List<CommunityFollower> _followers =
      List<CommunityFollower>.from(MockData.initialFollowers);
  final List<PartnerOffer> _partnerOffers = List<PartnerOffer>.from(MockData.initialOffers);
  final List<OfferHistoryRecord> _offerHistory =
      List<OfferHistoryRecord>.from(MockData.initialOfferHistory);
  final List<CommunityPost> _communityPosts =
      List<CommunityPost>.from(MockData.initialCommunityPosts);
  final List<CeoFeedback> _ceoFeedbacks = [];
  final List<SupportTicket> _supportTickets = [];
  final List<PriceChangeRequest> _priceChangeRequests = [];

  final List<BirthProfile> _birthProfiles = [
    BirthProfile(
      id: 'bp_1',
      fullName: 'Aarav Verma',
      gender: 'Male',
      birthDate: DateTime(1999, 9, 7),
      birthTime: '08:30',
      birthPlace: 'New Delhi, Delhi',
      latitude: 28.6139,
      longitude: 77.2090,
    ),
  ];

  final List<WalletTransaction> _transactions = [
    WalletTransaction(
      id: 'tx_welcome',
      type: 'bonus',
      amount: 100.0,
      balanceAfter: 100.0,
      description: 'Welcome Demo Wallet Credit',
      createdAt: DateTime.now().subtract(const Duration(hours: 2)),
    ),
  ];

  // Getters
  bool get isLoggedIn => _isLoggedIn;
  UserRole get currentRole => _currentRole;
  String get userName => _userName;
  String get userEmail => _userEmail;
  double get walletBalance => _walletBalance;
  bool get freeChatAvailable => _freeChatAvailable;
  String get appLanguageCode => _appLanguageCode;
  bool get isDarkMode => _isDarkMode;
  Map<String, String> get registeredUserGmails => Map.unmodifiable(_registeredUserGmails);

  bool isRegisteredUserEmail(String email) =>
      _registeredUserGmails.containsKey(email.trim().toLowerCase());

  bool registerUserGmailIfNew(String email, String name) {
    final key = email.trim().toLowerCase();
    if (_registeredUserGmails.containsKey(key)) return false;
    _registeredUserGmails[key] = name.trim().isEmpty ? 'Seeker' : name.trim();
    notifyListeners();
    return true;
  }

  List<Astrologer> get astrologers => List.unmodifiable(_astrologers);

  List<Astrologer> get activeMarketplaceAstrologers {
    final list = _astrologers.where((a) => a.isVerified && !a.isSuspended).toList();
    list.sort((a, b) {
      final aOnline = a.effectiveStatus == AstrologerStatus.online ? 1 : 0;
      final bOnline = b.effectiveStatus == AstrologerStatus.online ? 1 : 0;
      if (bOnline != aOnline) return bOnline.compareTo(aOnline);
      final aBoost = a.isBoosted ? 1 : 0;
      final bBoost = b.isBoosted ? 1 : 0;
      if (bBoost != aBoost) return bBoost.compareTo(aBoost);
      return b.rating.compareTo(a.rating);
    });
    return list;
  }

  List<AstrologerKycApplication> get kycApplications => List.unmodifiable(_kycApplications);
  List<IncomingChatRequest> get incomingChats => List.unmodifiable(_incomingChats);
  List<AstrologerPayoutRequest> get payoutRequests => List.unmodifiable(_payoutRequests);
  List<PaidSessionLead> get paidLeads => List.unmodifiable(_paidLeads);
  List<LoyalUserItem> get loyalUsers => List.unmodifiable(_loyalUsers);
  List<WaitlistEntry> get waitlist => List.unmodifiable(_waitlist);
  List<SuggestedRemedy> get remedies => List.unmodifiable(_remedies);
  List<AstroReview> get reviews => List.unmodifiable(_reviews);
  List<PartnerNotice> get notices => List.unmodifiable(_notices);
  List<OrderRecord> get orderHistory => List.unmodifiable(_orderHistory);
  List<AstromallProduct> get astromallProducts => List.unmodifiable(_astromallProducts);
  List<AstromallProduct> get activeAstromallProducts => _astromallProducts
      .where((p) => p.isActive && p.approvalStatus == ListingApprovalStatus.approved)
      .toList();
  List<AstromallProduct> get approvedAstromallProducts => _astromallProducts
      .where((p) => p.approvalStatus == ListingApprovalStatus.approved)
      .toList();
  List<AstromallProduct> get pendingAstromallRequests => _astromallProducts
      .where((p) => p.approvalStatus == ListingApprovalStatus.pending)
      .toList();
  int get pendingAstromallRequestCount => pendingAstromallRequests.length;

  List<AstromallProduct> astrologerListingRequests(String astroId) =>
      _astromallProducts
          .where((p) =>
              p.listedByAstroId == astroId &&
              p.approvalStatus != ListingApprovalStatus.approved)
          .toList();

  List<AstromallProduct> astrologerListedProducts(String astroId) =>
      _astromallProducts
          .where((p) =>
              p.listedByAstroId == astroId &&
              p.approvalStatus == ListingApprovalStatus.approved)
          .toList();
  List<AstromallOrder> get astromallOrders => List.unmodifiable(_astromallOrders);
  List<AssistantThread> get assistantThreads => List.unmodifiable(_assistantThreads);
  List<CommunityFollower> get followers => List.unmodifiable(_followers);
  List<PartnerOffer> get partnerOffers => List.unmodifiable(_partnerOffers);
  List<OfferHistoryRecord> get offerHistory => List.unmodifiable(_offerHistory);
  List<CommunityPost> get communityPosts => List.unmodifiable(_communityPosts);
  List<CeoFeedback> get ceoFeedbacks => List.unmodifiable(_ceoFeedbacks);
  List<SupportTicket> get supportTickets => List.unmodifiable(_supportTickets);
  List<PriceChangeRequest> get priceChangeRequests => List.unmodifiable(_priceChangeRequests);
  List<BirthProfile> get birthProfiles => List.unmodifiable(_birthProfiles);
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);

  PartnerOffer? get activePartnerOffer {
    for (final o in _partnerOffers) {
      if (o.isActive) return o;
    }
    return null;
  }

  int get pendingKycCount =>
      _kycApplications.where((a) => a.status == KycStatus.pending).length;
  int get unreadNoticeCount => _notices.where((n) => !n.isRead).length;

  BirthProfile? get primaryBirthProfile =>
      _birthProfiles.isNotEmpty ? _birthProfiles.first : null;

  List<LiveSessionItem> get liveSessions {
    final verified = activeMarketplaceAstrologers;
    if (verified.isEmpty) return [];
    return [
      LiveSessionItem(
        id: 'live_1',
        title: 'Free Career & Govt Job Q&A — Drop Your DOB!',
        host: verified[0],
        initialViewers: 148,
        topicTag: 'Career & Kundli',
        streamProvider: 'agora',
      ),
      if (verified.length > 1)
        LiveSessionItem(
          id: 'live_2',
          title: 'Yes/No Love Tarot Readings Live Now',
          host: verified[1],
          initialViewers: 92,
          topicTag: 'Love Tarot',
          streamProvider: 'cloudflare',
        ),
      if (verified.length > 2)
        LiveSessionItem(
          id: 'live_3',
          title: '2027 Numerology Lucky Numbers & Remedies',
          host: verified[verified.length - 1],
          initialViewers: 64,
          topicTag: 'Numerology',
          streamProvider: 'youtube',
        ),
    ];
  }

  Astrologer? get currentAstrologerProfile {
    final lower = _userEmail.toLowerCase();
    for (final a in _astrologers) {
      if (a.email.toLowerCase() == lower) return a;
    }
    if (lower == 'raghav@astrowithyou.com' && _astrologers.isNotEmpty) {
      return _astrologers.first;
    }
    return null;
  }

  AstrologerKycApplication? get currentAstrologerKyc {
    final lower = _userEmail.toLowerCase();
    for (final app in _kycApplications) {
      if (app.email.toLowerCase() == lower) return app;
    }
    return null;
  }

  void login({
    required UserRole role,
    required String name,
    required String email,
  }) {
    _currentRole = role;
    _userName = name.trim().isEmpty ? 'User' : name.trim();
    _userEmail = email.trim().isEmpty ? 'demo@astrowithyou.com' : email.trim().toLowerCase();
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
    notifyListeners();
  }

  // --- GLOBAL LANGUAGE & DARK MODE ---
  void setAppLanguage(String code) {
    _appLanguageCode = code;
    notifyListeners();
  }

  void toggleDarkMode(bool enabled) {
    _isDarkMode = enabled;
    notifyListeners();
  }

  void togglePartnerPreferences(
    String astroId, {
    bool? getNewUserCalls,
    bool? userQuestionsEnabled,
  }) {
    _updateAstro(
      astroId,
      (a) => a.copyWith(
        getNewUserCalls: getNewUserCalls ?? a.getNewUserCalls,
        userQuestionsEnabled: userQuestionsEnabled ?? a.userQuestionsEnabled,
      ),
    );
  }

  // --- DYNAMIC ASTROMALL (ADMIN DIRECT + ASTROLOGER REQUEST -> ADMIN APPROVAL -> USER SYNC) ---
  void addAstromallProduct(AstromallProduct product) {
    // Official Admin additions go live immediately as approved
    _astromallProducts.insert(
      0,
      product.copyWith(
        approvalStatus: ListingApprovalStatus.approved,
        isActive: true,
      ),
    );
    notifyListeners();
  }

  void submitAstrologerListingRequest(AstromallProduct product) {
    // Astrologer listing requests ALWAYS stay pending until accepted by Admin
    final req = AstromallProduct(
      id: product.id,
      name: product.name,
      category: product.category,
      priceInr: product.priceInr,
      benefit: product.benefit,
      listedByRole: 'Astrologer',
      listedByName: product.listedByName,
      listedByAstroId: product.listedByAstroId,
      isActive: false,
      badgeTag: product.badgeTag,
      approvalStatus: ListingApprovalStatus.pending,
      adminRemarks: 'Awaiting Admin review, image verification & commission setup',
      requestedAt: DateTime.now(),
      imagePaths: product.imagePaths,
      adminCommissionPercent: product.adminCommissionPercent,
      stockQuantity: product.stockQuantity,
    );
    _astromallProducts.insert(0, req);
    _notices.insert(
      0,
      PartnerNotice(
        id: 'not_req_${DateTime.now().millisecondsSinceEpoch}',
        title: 'AstroMall Listing Request Submitted',
        body: 'Your request to list "${req.name}" (₹${req.priceInr.toStringAsFixed(0)}) has been sent to Admin for approval.',
        tag: 'AstroMall',
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void approveAstromallListing(
    String productId, {
    double? approvedPrice,
    double? adminCommissionPercent,
  }) {
    final idx = _astromallProducts.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    final p = _astromallProducts[idx];
    final comm = (adminCommissionPercent ?? p.adminCommissionPercent).clamp(0.0, 90.0);
    final updated = p.copyWith(
      priceInr: approvedPrice ?? p.priceInr,
      adminCommissionPercent: comm,
      approvalStatus: ListingApprovalStatus.approved,
      isActive: true,
      adminRemarks:
          'Approved by Admin (${comm.toStringAsFixed(0)}% Admin commission) & live on User AstroMall.',
    );
    _astromallProducts[idx] = updated;
    _notices.insert(
      0,
      PartnerNotice(
        id: 'not_app_${DateTime.now().millisecondsSinceEpoch}',
        title: 'AstroMall Listing Approved!',
        body:
            'Admin approved "${updated.name}" at ₹${updated.priceInr.toStringAsFixed(0)} (Admin Commission: ${comm.toStringAsFixed(0)}%, Your Share: ${(100 - comm).toStringAsFixed(0)}%). It is now LIVE for all users.',
        tag: 'AstroMall',
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void rejectAstromallListing(String productId, {required String reason}) {
    final idx = _astromallProducts.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    final p = _astromallProducts[idx];
    final remark = reason.trim().isEmpty
        ? 'Listing did not meet AstroMall quality guidelines.'
        : reason.trim();
    _astromallProducts[idx] = p.copyWith(
      approvalStatus: ListingApprovalStatus.rejected,
      isActive: false,
      adminRemarks: remark,
    );
    _notices.insert(
      0,
      PartnerNotice(
        id: 'not_rej_${DateTime.now().millisecondsSinceEpoch}',
        title: 'AstroMall Listing Request Rejected',
        body: 'Admin rejected "${p.name}". Reason: $remark',
        tag: 'AstroMall',
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void toggleAstromallProductActive(String productId) {
    final idx = _astromallProducts.indexWhere((p) => p.id == productId);
    if (idx == -1) return;
    _astromallProducts[idx] = _astromallProducts[idx]
        .copyWith(isActive: !_astromallProducts[idx].isActive);
    notifyListeners();
  }

  void deleteAstromallProduct(String productId) {
    _astromallProducts.removeWhere((p) => p.id == productId);
    notifyListeners();
  }

  bool purchaseAstromallProduct({
    required AstromallProduct product,
    int quantity = 1,
  }) {
    final total = double.parse((product.priceInr * quantity).toStringAsFixed(2));
    if (_walletBalance < total) return false;

    debitWallet(
      amount: total,
      type: 'astromall_purchase',
      description: 'AstroMall: ${product.name} (x$quantity)',
    );

    final now = DateTime.now();
    final commRatio = (product.adminCommissionPercent.clamp(0.0, 95.0)) / 100.0;
    final partnerShare = product.listedByRole == 'Astrologer'
        ? double.parse((total * (1.0 - commRatio)).toStringAsFixed(2))
        : double.parse((total * 0.25).toStringAsFixed(2));
    final orderIdNum = '${6944915000000 + (now.millisecondsSinceEpoch % 999999)}';
    final userCode =
        'AWY-${_userName.replaceAll(RegExp(r"[^A-Za-z]"), "").padRight(2, "U").substring(0, 2).toUpperCase()}${(now.millisecondsSinceEpoch % 8999 + 1000)}';

    _astromallOrders.insert(
      0,
      AstromallOrder(
        id: 'amo_${now.millisecondsSinceEpoch}',
        orderId: orderIdNum,
        customerName: _userName,
        userCode: userCode,
        productName: product.name,
        quantity: quantity,
        partnerEarning: partnerShare,
        status: 'CLOSED',
        isIndian: true,
        orderedAtLabel: DateFormat('dd MMM yy, hh:mm a').format(now),
      ),
    );

    // Sync AstroMall earnings to the listing astrologer (or lead astrologer for official items)
    final targetAstroId = product.listedByAstroId ?? 'astro_1';
    final aIdx = _astrologers.indexWhere((a) => a.id == targetAstroId);
    if (aIdx != -1) {
      final a = _astrologers[aIdx];
      _astrologers[aIdx] = a.copyWith(
        walletEarnings:
            double.parse((a.walletEarnings + partnerShare).toStringAsFixed(2)),
        todayAstromallEarnings: double.parse(
            (a.todayAstromallEarnings + partnerShare).toStringAsFixed(2)),
      );
    }

    _notices.insert(
      0,
      PartnerNotice(
        id: 'not_mall_${now.millisecondsSinceEpoch}',
        title: 'New AstroMall Order (#$orderIdNum)',
        body: '$_userName ordered ${product.name} (x$quantity). Your earnings: ₹${partnerShare.toStringAsFixed(2)}.',
        tag: 'AstroMall',
        createdAt: now,
      ),
    );
    notifyListeners();
    return true;
  }


  void _updateAstro(String astroId, Astrologer Function(Astrologer) updater) {
    final idx = _astrologers.indexWhere((a) => a.id == astroId);
    if (idx == -1) return;
    _astrologers[idx] = updater(_astrologers[idx]);
    notifyListeners();
  }

  String _nowStamp() => DateFormat('dd MMM, hh:mm a').format(DateTime.now());

  void toggleAstrologerChannel(String astroId, SessionChannel channel, bool enabled) {
    final stamp = _nowStamp();
    _updateAstro(astroId, (a) {
      final updated = switch (channel) {
        SessionChannel.chat => a.copyWith(chatEnabled: enabled, chatLastChanged: stamp),
        SessionChannel.call => a.copyWith(callEnabled: enabled, callLastChanged: stamp),
        SessionChannel.videoCall =>
          a.copyWith(videoCallEnabled: enabled, videoLastChanged: stamp),
      };
      final anyOn =
          updated.chatEnabled || updated.callEnabled || updated.videoCallEnabled;
      return updated.copyWith(
        status: anyOn ? AstrologerStatus.online : AstrologerStatus.offline,
      );
    });
  }

  void togglePo5Offer(String astroId, bool enabled) {
    _updateAstro(astroId, (a) => a.copyWith(po5OfferEnabled: enabled));
  }

  void toggleQuickDnd(String astroId, bool enabled) {
    _updateAstro(
      astroId,
      (a) => a.copyWith(
        quickDndEnabled: enabled,
        status: enabled
            ? AstrologerStatus.busy
            : (a.chatEnabled || a.callEnabled || a.videoCallEnabled
                ? AstrologerStatus.online
                : AstrologerStatus.offline),
      ),
    );
  }

  void updateRestTime(String astroId, String startTime, String endTime) {
    _updateAstro(
      astroId,
      (a) => a.copyWith(restStartTime: startTime, restEndTime: endTime),
    );
  }

  void toggleAutoBoost(String astroId, {bool? chat, bool? call}) {
    _updateAstro(
      astroId,
      (a) => a.copyWith(
        autoBoostChat: chat ?? a.autoBoostChat,
        autoBoostCall: call ?? a.autoBoostCall,
      ),
    );
  }

  void setVideoIntroduction(String astroId, String videoFileName) {
    _updateAstro(astroId, (a) => a.copyWith(videoIntroName: videoFileName));
  }

  void togglePartnerUiLanguage(String astroId) {
    _updateAstro(
      astroId,
      (a) => a.copyWith(
        preferredUiLanguage:
            a.preferredUiLanguage == 'English' ? 'Hindi' : 'English',
      ),
    );
  }

  void setDefaultChatMessage(String astroId, String msg) {
    _updateAstro(astroId, (a) => a.copyWith(defaultChatMessage: msg.trim()));
  }

  // --- DEEP SUB-SCREEN MUTATORS (v6) ---
  void toggleOrderFavorite(String orderId) {
    final idx = _orderHistory.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    _orderHistory[idx] =
        _orderHistory[idx].copyWith(isFavorite: !_orderHistory[idx].isFavorite);
    notifyListeners();
  }

  void requestOrderRefund(String orderId) {
    final idx = _orderHistory.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    _orderHistory[idx] = _orderHistory[idx].copyWith(refundRequested: true);
    notifyListeners();
  }

  void saveOrderNote(String orderId, String note) {
    final idx = _orderHistory.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    _orderHistory[idx] = _orderHistory[idx].copyWith(partnerNote: note.trim());
    notifyListeners();
  }

  void toggleAstromallOrderFavorite(String orderId) {
    final idx = _astromallOrders.indexWhere((o) => o.id == orderId);
    if (idx == -1) return;
    _astromallOrders[idx] = _astromallOrders[idx]
        .copyWith(isFavorite: !_astromallOrders[idx].isFavorite);
    notifyListeners();
  }

  void toggleAssistantFavorite(String threadId) {
    final idx = _assistantThreads.indexWhere((t) => t.id == threadId);
    if (idx == -1) return;
    _assistantThreads[idx] = _assistantThreads[idx]
        .copyWith(isFavorite: !_assistantThreads[idx].isFavorite);
    notifyListeners();
  }

  ContactGuardResult sendAssistantMessage(String threadId, String text) {
    final idx = _assistantThreads.indexWhere((t) => t.id == threadId);
    if (idx == -1) {
      return ContactGuardResult(sanitizedText: text, wasMasked: false);
    }
    final t = _assistantThreads[idx];
    final prevMine = t.messages
        .where((m) => m.startsWith('Assistant:'))
        .map((m) => m.replaceFirst('Assistant:', '').trim())
        .toList();
    final guard = ContactGuard.sanitize(text, recentOwnMessages: prevMine);
    final safeText = guard.sanitizedText;
    final nextMsgs = List<String>.from(t.messages)..add('Assistant: $safeText');
    _assistantThreads[idx] = t.copyWith(
      lastMessage: safeText,
      timestampLabel: DateFormat('dd MMM yy, hh:mm a').format(DateTime.now()),
      messages: nextMsgs,
    );
    notifyListeners();
    return guard;
  }

  AssistantThread ensureAssistantThread({
    required String customerName,
    required String userCode,
    bool isLoyal = false,
  }) {
    final existingIdx = _assistantThreads.indexWhere(
      (t) => t.userCode.toLowerCase() == userCode.toLowerCase(),
    );
    if (existingIdx != -1) return _assistantThreads[existingIdx];
    final created = AssistantThread(
      id: 'asst_${DateTime.now().millisecondsSinceEpoch}',
      customerName: customerName,
      userCode: userCode,
      lastMessage: 'Started Assistant Chat',
      timestampLabel: DateFormat('dd MMM yy, hh:mm a').format(DateTime.now()),
      isLoyal: isLoyal,
      isActiveUser: true,
      messages: ['System: Assistant thread opened with $customerName ($userCode).'],
    );
    _assistantThreads.insert(0, created);
    notifyListeners();
    return created;
  }

  void toggleRemedyStar(String remedyId) {
    final idx = _remedies.indexWhere((r) => r.id == remedyId);
    if (idx == -1) return;
    _remedies[idx] = _remedies[idx].copyWith(isStarred: !_remedies[idx].isStarred);
    notifyListeners();
  }

  void deleteRemedy(String remedyId) {
    _remedies.removeWhere((r) => r.id == remedyId);
    notifyListeners();
  }

  void toggleFollowerFavourite(String followerId) {
    final idx = _followers.indexWhere((f) => f.id == followerId);
    if (idx == -1) return;
    _followers[idx] =
        _followers[idx].copyWith(isFavourite: !_followers[idx].isFavourite);
    notifyListeners();
  }

  void togglePartnerOffer(String offerId, bool active) {
    final nowFmt = DateFormat('dd MMM yyyy , hh:mm a').format(DateTime.now());
    for (int i = 0; i < _partnerOffers.length; i++) {
      final o = _partnerOffers[i];
      if (o.id == offerId) {
        _partnerOffers[i] = o.copyWith(
          isActive: active,
          startTimeLabel: active ? nowFmt : o.startTimeLabel,
        );
        final shortTitle = '${o.discountPercent}% off';
        if (active) {
          _offerHistory.insert(
            0,
            OfferHistoryRecord(
              id: 'oh_${DateTime.now().millisecondsSinceEpoch}',
              offerTitle: shortTitle,
              startTime: nowFmt,
              endTime: 'Currently active',
              isInProgress: true,
            ),
          );
        } else {
          final hIdx = _offerHistory
              .indexWhere((h) => h.isInProgress && h.offerTitle == shortTitle);
          if (hIdx != -1) {
            _offerHistory[hIdx] = _offerHistory[hIdx].copyWith(
              endTime: nowFmt,
              isInProgress: false,
            );
          }
        }
      } else if (active && o.isActive) {
        // Only one primary percentage offer active at a time
        _partnerOffers[i] = o.copyWith(isActive: false);
        final shortTitle = '${o.discountPercent}% off';
        final hIdx = _offerHistory
            .indexWhere((h) => h.isInProgress && h.offerTitle == shortTitle);
        if (hIdx != -1) {
          _offerHistory[hIdx] = _offerHistory[hIdx].copyWith(
            endTime: nowFmt,
            isInProgress: false,
          );
        }
      }
    }
    notifyListeners();
  }

  void toggleReviewPin(String reviewId) {
    final idx = _reviews.indexWhere((r) => r.id == reviewId);
    if (idx == -1) return;
    _reviews[idx] = _reviews[idx].copyWith(isPinned: !_reviews[idx].isPinned);
    notifyListeners();
  }

  bool flagReview(String astroId, String reviewId) {
    final aIdx = _astrologers.indexWhere((a) => a.id == astroId);
    final rIdx = _reviews.indexWhere((r) => r.id == reviewId);
    if (aIdx == -1 || rIdx == -1) return false;
    if (_reviews[rIdx].isFlagged) return false;
    if (_astrologers[aIdx].flaggedReviewsUsed >= 10) return false;

    _reviews[rIdx] = _reviews[rIdx].copyWith(isFlagged: true);
    _astrologers[aIdx] = _astrologers[aIdx]
        .copyWith(flaggedReviewsUsed: _astrologers[aIdx].flaggedReviewsUsed + 1);
    notifyListeners();
    return true;
  }

  SupportTicket createSupportTicket(String subject, String initialMessage) {
    final t = SupportTicket(
      id: 'tkt_${DateTime.now().millisecondsSinceEpoch}',
      subject: subject.trim(),
      createdAt: DateTime.now(),
      messages: [
        'Partner: ${initialMessage.trim()}',
        'Support Desk: Thank you! Your ticket has been logged with Astro With You Admin.',
      ],
    );
    _supportTickets.insert(0, t);
    notifyListeners();
    return t;
  }

  void sendSupportTicketMessage(String ticketId, String msg) {
    final idx = _supportTickets.indexWhere((t) => t.id == ticketId);
    if (idx == -1) return;
    final next = List<String>.from(_supportTickets[idx].messages)
      ..add('Partner: ${msg.trim()}');
    _supportTickets[idx] = _supportTickets[idx].copyWith(messages: next);
    notifyListeners();
  }

  void submitPriceChangeRequest({
    required Astrologer astro,
    required double chatRate,
    required double callRate,
    required double videoRate,
    required String reason,
  }) {
    _priceChangeRequests.insert(
      0,
      PriceChangeRequest(
        id: 'pcr_${DateTime.now().millisecondsSinceEpoch}',
        astrologerName: astro.name,
        partnerCode: astro.partnerCode,
        requestedChatRate: chatRate,
        requestedCallRate: callRate,
        requestedVideoRate: videoRate,
        reason: reason.trim(),
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void updateAstrologerFullProfile({
    required String astroId,
    String? name,
    String? realName,
    String? registeredPhone,
    String? primaryPhone,
    String? dob,
    String? tob,
    String? pob,
    String? faith,
    String? currentAddress,
    String? city,
    String? pincode,
    String? highestQualification,
    String? degreeDiploma,
    String? collegeUniversity,
    String? astrologyInstitute,
    String? instagramLink,
    String? facebookLink,
    String? linkedinLink,
    String? youtubeLink,
    String? websiteLink,
    String? bankAccountNumber,
    String? ifscCode,
    String? billingAddress,
  }) {
    _updateAstro(
      astroId,
      (a) => a.copyWith(
        name: name,
        realName: realName,
        registeredPhone: registeredPhone,
        primaryPhone: primaryPhone,
        dob: dob,
        tob: tob,
        pob: pob,
        faith: faith,
        currentAddress: currentAddress,
        city: city,
        pincode: pincode,
        highestQualification: highestQualification,
        degreeDiploma: degreeDiploma,
        collegeUniversity: collegeUniversity,
        astrologyInstitute: astrologyInstitute,
        instagramLink: instagramLink,
        facebookLink: facebookLink,
        linkedinLink: linkedinLink,
        youtubeLink: youtubeLink,
        websiteLink: websiteLink,
        bankAccountNumber: bankAccountNumber,
        ifscCode: ifscCode,
        billingAddress: billingAddress,
      ),
    );
  }

  void acknowledgeMonthlyEarning(String astroId) {
    final idx = _astrologers.indexWhere((a) => a.id == astroId);
    if (idx == -1) return;
    final a = _astrologers[idx];
    if (a.monthlyEarningAcknowledged) return;
    _astrologers[idx] = a.copyWith(monthlyEarningAcknowledged: true);
    _payoutRequests.insert(
      0,
      AstrologerPayoutRequest(
        id: 'pay_inv_${DateTime.now().millisecondsSinceEpoch}',
        astrologerName: a.name,
        astrologerEmail: a.email,
        upiOrBank: '${a.monthlyEarningLabel} Invoice Acknowledged',
        amountInr: a.monthlyEarningAmount,
        status: 'Pending',
        requestedAt: DateTime.now(),
      ),
    );
    _notices.insert(
      0,
      PartnerNotice(
        id: 'not_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Monthly Earning Acknowledged',
        body: 'You acknowledged ${a.monthlyEarningLabel} (₹${a.monthlyEarningAmount.toStringAsFixed(1)}). Sent to Admin for payout settlement.',
        tag: 'Payout',
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void inviteLoyalUserBack(String loyalUserId) {
    final idx = _loyalUsers.indexWhere((u) => u.id == loyalUserId);
    if (idx == -1) return;
    _loyalUsers[idx] = _loyalUsers[idx].copyWith(invitedBack: true);
    notifyListeners();
  }

  void removeWaitlistEntry(String waitlistId) {
    _waitlist.removeWhere((w) => w.id == waitlistId);
    notifyListeners();
  }

  void addSuggestedRemedy(SuggestedRemedy remedy) {
    _remedies.insert(0, remedy);
    notifyListeners();
  }

  void replyToReview(String reviewId, String reply) {
    final idx = _reviews.indexWhere((r) => r.id == reviewId);
    if (idx == -1) return;
    _reviews[idx] = _reviews[idx].copyWith(partnerReply: reply.trim());
    notifyListeners();
  }

  void markAllNoticesRead() {
    for (int i = 0; i < _notices.length; i++) {
      _notices[i] = _notices[i].copyWith(isRead: true);
    }
    notifyListeners();
  }

  void addCommunityPost(String authorName, String text) {
    _communityPosts.insert(
      0,
      CommunityPost(
        id: 'cp_${DateTime.now().millisecondsSinceEpoch}',
        authorName: authorName,
        text: text.trim(),
        likes: 1,
        postedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void submitCeoFeedback(Astrologer astro, String message) {
    _ceoFeedbacks.insert(
      0,
      CeoFeedback(
        id: 'fb_${DateTime.now().millisecondsSinceEpoch}',
        astrologerName: astro.name,
        partnerCode: astro.partnerCode,
        message: message.trim(),
        submittedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void recordCompletedSession({
    required String astroId,
    required String customerName,
    required SessionChannel channel,
    required int durationMins,
    required double ratePerMin,
  }) {
    final idx = _astrologers.indexWhere((a) => a.id == astroId);
    if (idx == -1) return;
    final a = _astrologers[idx];
    final mins = durationMins < 1 ? 1 : durationMins;
    final gross = double.parse((mins * ratePerMin).toStringAsFixed(2));
    final net = double.parse((gross * (1 - a.commissionPercent / 100)).toStringAsFixed(2));
    final now = DateTime.now();

    _astrologers[idx] = a.copyWith(
      totalOrders: a.totalOrders + 1,
      walletEarnings: double.parse((a.walletEarnings + net).toStringAsFixed(2)),
      performance: a.performance.copyWith(
        todayTotalSessions: a.performance.todayTotalSessions + 1,
        todayUserCount: a.performance.todayUserCount + 1,
        busyMinsToday: a.performance.busyMinsToday + mins,
        availMinsToday: a.performance.availMinsToday + mins,
        last30DaysEarnings:
            double.parse((a.performance.last30DaysEarnings + net).toStringAsFixed(2)),
      ),
    );

    _orderHistory.insert(
      0,
      OrderRecord(
        id: 'ord_${now.millisecondsSinceEpoch}',
        orderCode: '${1798200000000 + (now.millisecondsSinceEpoch % 999999)}',
        customerName: customerName,
        userCode: 'AWY-${customerName.substring(0, 2).toUpperCase()}9K2M',
        timeRange: DateFormat('hh:mm a').format(now),
        astrologerName: a.name,
        channel: channel,
        durationMins: mins,
        ratePerMin: ratePerMin,
        offerLabel: activePartnerOffer != null
            ? '${activePartnerOffer!.title} (${activePartnerOffer!.discountPercent}.0%)'
            : 'Standard Rate',
        totalAmount: gross,
        partnerEarning: net,
        status: 'Completed',
        completedAt: now,
      ),
    );
    notifyListeners();
  }

  void submitAstrologerKyc(AstrologerKycApplication application) {
    _kycApplications.removeWhere(
      (a) => a.email.toLowerCase() == application.email.toLowerCase(),
    );
    _kycApplications.insert(0, application);
    _currentRole = UserRole.astrologer;
    _userName = application.fullName;
    _userEmail = application.email.toLowerCase();
    _isLoggedIn = true;
    notifyListeners();
  }

  void approveKycApplication({
    required String applicationId,
    required double approvedRatePerMin,
    required double commissionPercent,
    String? assignedPublicName,
    String remarks = 'Documents, Live Photo & Video KYC verified successfully.',
  }) {
    final idx = _kycApplications.indexWhere((a) => a.id == applicationId);
    if (idx == -1) return;

    final publicAlias = (assignedPublicName != null && assignedPublicName.trim().isNotEmpty)
        ? assignedPublicName.trim()
        : PseudonymGenerator.generateUnique(_astrologers.map((a) => a.name));

    final updated = _kycApplications[idx].copyWith(
      status: KycStatus.approved,
      approvedRatePerMin: approvedRatePerMin,
      commissionPercent: commissionPercent,
      adminRemarks: '$remarks • Assigned Public Alias: $publicAlias',
      reviewedAt: DateTime.now(),
    );
    _kycApplications[idx] = updated;

    final existingIdx = _astrologers.indexWhere(
      (a) => a.email.toLowerCase() == updated.email.toLowerCase(),
    );
    final initials = publicAlias
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    final newAstro = Astrologer(
      id: 'astro_${DateTime.now().millisecondsSinceEpoch}',
      partnerCode: '${14735 + _astrologers.length}',
      name: publicAlias,
      realName: updated.fullName,
      email: updated.email.toLowerCase(),
      registeredPhone: updated.phone,
      primaryPhone: updated.phone,
      bio: updated.bio,
      specialties: updated.specialties.isEmpty ? ['Vedic'] : updated.specialties,
      languages: updated.languages.isEmpty ? ['Hindi', 'English'] : updated.languages,
      experienceYears: updated.experienceYears,
      rating: 5.0,
      totalOrders: 0,
      ratePerMin: approvedRatePerMin,
      callRatePerMin: approvedRatePerMin,
      videoRatePerMin: approvedRatePerMin + 5,
      commissionPercent: commissionPercent,
      status: AstrologerStatus.online,
      isVerified: true,
      isSuspended: false,
      avatarInitials: initials.isEmpty ? 'AS' : initials,
      profileImagePath: updated.profilePhoto?.localPath,
      accentColorValue: 0xFF2E7D32,
      walletEarnings: 0,
      monthlyEarningAmount: 0,
      bankAccountNumber: updated.bankAccountNumber,
      ifscCode: updated.ifscCode,
    );

    if (existingIdx == -1) {
      _astrologers.insert(0, newAstro);
    } else {
      _astrologers[existingIdx] = _astrologers[existingIdx].copyWith(
        ratePerMin: approvedRatePerMin,
        commissionPercent: commissionPercent,
        isSuspended: false,
      );
    }
    notifyListeners();
  }

  void rejectKycApplication({
    required String applicationId,
    required String reason,
  }) {
    final idx = _kycApplications.indexWhere((a) => a.id == applicationId);
    if (idx == -1) return;
    _kycApplications[idx] = _kycApplications[idx].copyWith(
      status: KycStatus.rejected,
      adminRemarks: reason.trim().isEmpty ? 'Documents unclear. Please re-upload.' : reason.trim(),
      reviewedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void updateAstrologerStatus(String astrologerId, AstrologerStatus newStatus) {
    _updateAstro(astrologerId, (a) => a.copyWith(status: newStatus));
  }

  void dismissIncomingChat(String requestId, {bool declined = false, String? astroId}) {
    _incomingChats.removeWhere((r) => r.id == requestId);
    if (declined && astroId != null) {
      _updateAstro(
        astroId,
        (a) => a.copyWith(
          performance: a.performance.copyWith(
            todayMissedSessions: a.performance.todayMissedSessions + 1,
            todayMissedChats: a.performance.todayMissedChats + 1,
            todayRevenueLoss: a.performance.todayRevenueLoss + (a.ratePerMin * 5),
          ),
        ),
      );
    }
    notifyListeners();
  }

  void requestAstrologerPayout({
    required Astrologer astrologer,
    required double amount,
    required String upiOrBank,
  }) {
    if (amount <= 0 || amount > astrologer.walletEarnings) return;
    final idx = _astrologers.indexWhere((a) => a.id == astrologer.id);
    if (idx == -1) return;
    _astrologers[idx] = _astrologers[idx].copyWith(
      walletEarnings: double.parse((astrologer.walletEarnings - amount).toStringAsFixed(2)),
    );
    _payoutRequests.insert(
      0,
      AstrologerPayoutRequest(
        id: 'pay_${DateTime.now().millisecondsSinceEpoch}',
        astrologerName: astrologer.name,
        astrologerEmail: astrologer.email,
        upiOrBank: upiOrBank,
        amountInr: amount,
        status: 'Pending',
        requestedAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void adminUpdateAstrologer({
    required String astrologerId,
    double? ratePerMin,
    double? commissionPercent,
    bool? isSuspended,
  }) {
    _updateAstro(
      astrologerId,
      (a) => a.copyWith(
        ratePerMin: ratePerMin,
        callRatePerMin: ratePerMin,
        commissionPercent: commissionPercent,
        isSuspended: isSuspended,
      ),
    );
  }

  void markPayoutPaid(String payoutId) {
    final idx = _payoutRequests.indexWhere((p) => p.id == payoutId);
    if (idx == -1) return;
    _payoutRequests[idx] = _payoutRequests[idx].copyWith(status: 'Paid');
    notifyListeners();
  }

  void addBirthProfile(BirthProfile profile) {
    _birthProfiles.insert(0, profile);
    notifyListeners();
  }

  void markFreeChatUsed() {
    if (_freeChatAvailable) {
      _freeChatAvailable = false;
      notifyListeners();
    }
  }

  void creditWallet({
    required double amount,
    required String description,
    String type = 'recharge',
  }) {
    _walletBalance = double.parse((_walletBalance + amount).toStringAsFixed(2));
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        type: type,
        amount: amount,
        balanceAfter: _walletBalance,
        description: description,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  bool debitWallet({
    required double amount,
    required String description,
    String type = 'chat_debit',
  }) {
    if (_walletBalance < amount) return false;
    _walletBalance = double.parse((_walletBalance - amount).toStringAsFixed(2));
    _transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().millisecondsSinceEpoch}',
        type: type,
        amount: amount,
        balanceAfter: _walletBalance,
        description: description,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
    return true;
  }
}

class AppStateScope extends InheritedNotifier<AppState> {
  const AppStateScope({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppStateScope>();
    assert(scope != null, 'AppStateScope not found in widget tree');
    return scope!.notifier!;
  }
}
