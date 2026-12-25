import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../data/mock_data.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  UserRole _currentRole = UserRole.customer;
  String _userName = 'Guest User';
  String _userEmail = 'demo@astrowithyou.com';

  double _walletBalance = 100.0;
  bool _freeChatAvailable = true;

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
  final List<CommunityPost> _communityPosts =
      List<CommunityPost>.from(MockData.initialCommunityPosts);
  final List<CeoFeedback> _ceoFeedbacks = [];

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

  bool get isLoggedIn => _isLoggedIn;
  UserRole get currentRole => _currentRole;
  String get userName => _userName;
  String get userEmail => _userEmail;
  double get walletBalance => _walletBalance;
  bool get freeChatAvailable => _freeChatAvailable;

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
  List<CommunityPost> get communityPosts => List.unmodifiable(_communityPosts);
  List<CeoFeedback> get ceoFeedbacks => List.unmodifiable(_ceoFeedbacks);
  List<BirthProfile> get birthProfiles => List.unmodifiable(_birthProfiles);
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);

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
        id: 'ord_${DateTime.now().millisecondsSinceEpoch}',
        customerName: customerName,
        astrologerName: a.name,
        channel: channel,
        durationMins: mins,
        totalAmount: gross,
        partnerEarning: net,
        status: 'Completed',
        completedAt: DateTime.now(),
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
    String remarks = 'Documents & KYC verified successfully.',
  }) {
    final idx = _kycApplications.indexWhere((a) => a.id == applicationId);
    if (idx == -1) return;

    final updated = _kycApplications[idx].copyWith(
      status: KycStatus.approved,
      approvedRatePerMin: approvedRatePerMin,
      commissionPercent: commissionPercent,
      adminRemarks: remarks,
      reviewedAt: DateTime.now(),
    );
    _kycApplications[idx] = updated;

    final existingIdx = _astrologers.indexWhere(
      (a) => a.email.toLowerCase() == updated.email.toLowerCase(),
    );
    final initials = updated.fullName
        .trim()
        .split(RegExp(r'\s+'))
        .take(2)
        .map((w) => w.isNotEmpty ? w[0].toUpperCase() : '')
        .join();

    final newAstro = Astrologer(
      id: 'astro_${DateTime.now().millisecondsSinceEpoch}',
      partnerCode: '${14735 + _astrologers.length}',
      name: updated.fullName,
      email: updated.email.toLowerCase(),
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
