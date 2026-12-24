import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  UserRole _currentRole = UserRole.customer;
  String _userName = 'Guest User';
  String _userEmail = 'demo@astrowithyou.com';

  // Customer wallet & free trial
  double _walletBalance = 100.0;
  bool _freeChatAvailable = true;

  // Dynamic platform lists (shared across User, Astrologer & Admin portals)
  final List<Astrologer> _astrologers = List<Astrologer>.from(MockData.initialAstrologers);
  final List<AstrologerKycApplication> _kycApplications =
      List<AstrologerKycApplication>.from(MockData.initialKycApplications);
  final List<IncomingChatRequest> _incomingChats =
      List<IncomingChatRequest>.from(MockData.initialIncomingChats);
  final List<AstrologerPayoutRequest> _payoutRequests =
      List<AstrologerPayoutRequest>.from(MockData.initialPayouts);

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

  List<Astrologer> get astrologers => List.unmodifiable(_astrologers);
  List<Astrologer> get activeMarketplaceAstrologers =>
      _astrologers.where((a) => a.isVerified && !a.isSuspended).toList();
  List<AstrologerKycApplication> get kycApplications =>
      List.unmodifiable(_kycApplications);
  List<IncomingChatRequest> get incomingChats => List.unmodifiable(_incomingChats);
  List<AstrologerPayoutRequest> get payoutRequests => List.unmodifiable(_payoutRequests);
  List<BirthProfile> get birthProfiles => List.unmodifiable(_birthProfiles);
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);

  int get pendingKycCount =>
      _kycApplications.where((a) => a.status == KycStatus.pending).length;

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

  /// Find logged-in astrologer profile (if approved)
  Astrologer? get currentAstrologerProfile {
    final lower = _userEmail.toLowerCase();
    for (final a in _astrologers) {
      if (a.email.toLowerCase() == lower) return a;
    }
    return null;
  }

  /// Find latest KYC application for logged-in astrologer email
  AstrologerKycApplication? get currentAstrologerKyc {
    final lower = _userEmail.toLowerCase();
    for (final app in _kycApplications) {
      if (app.email.toLowerCase() == lower) return app;
    }
    return null;
  }

  // --- AUTH ACTIONS ---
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

  // --- ASTROLOGER FIRST-TIME KYC REGISTRATION ---
  void submitAstrologerKyc(AstrologerKycApplication application) {
    // Replace any rejected prior submission with the same email
    _kycApplications.removeWhere(
      (a) => a.email.toLowerCase() == application.email.toLowerCase(),
    );
    _kycApplications.insert(0, application);

    // Log them into the Astrologer role immediately so they see the Pending KYC screen
    _currentRole = UserRole.astrologer;
    _userName = application.fullName;
    _userEmail = application.email.toLowerCase();
    _isLoggedIn = true;
    notifyListeners();
  }

  // --- ADMIN KYC REVIEW ACTIONS ---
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

    // Add to live verified Astrologers directory if not already present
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
      name: updated.fullName,
      email: updated.email.toLowerCase(),
      bio: updated.bio,
      specialties: updated.specialties.isEmpty ? ['Vedic'] : updated.specialties,
      languages: updated.languages.isEmpty ? ['Hindi', 'English'] : updated.languages,
      experienceYears: updated.experienceYears,
      rating: 5.0,
      totalOrders: 0,
      ratePerMin: approvedRatePerMin,
      commissionPercent: commissionPercent,
      status: AstrologerStatus.online,
      isVerified: true,
      isSuspended: false,
      avatarInitials: initials.isEmpty ? 'AS' : initials,
      profileImagePath: updated.profilePhoto?.localPath,
      accentColorValue: 0xFF2E7D32,
      walletEarnings: 0,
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

  // --- ASTROLOGER PARTNER ACTIONS ---
  void updateAstrologerStatus(String astrologerId, AstrologerStatus newStatus) {
    final idx = _astrologers.indexWhere((a) => a.id == astrologerId);
    if (idx == -1) return;
    _astrologers[idx] = _astrologers[idx].copyWith(status: newStatus);
    notifyListeners();
  }

  void dismissIncomingChat(String requestId) {
    _incomingChats.removeWhere((r) => r.id == requestId);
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

  // --- ADMIN MANAGEMENT ACTIONS ---
  void adminUpdateAstrologer({
    required String astrologerId,
    double? ratePerMin,
    double? commissionPercent,
    bool? isSuspended,
  }) {
    final idx = _astrologers.indexWhere((a) => a.id == astrologerId);
    if (idx == -1) return;
    _astrologers[idx] = _astrologers[idx].copyWith(
      ratePerMin: ratePerMin,
      commissionPercent: commissionPercent,
      isSuspended: isSuspended,
    );
    notifyListeners();
  }

  void markPayoutPaid(String payoutId) {
    final idx = _payoutRequests.indexWhere((p) => p.id == payoutId);
    if (idx == -1) return;
    _payoutRequests[idx] = _payoutRequests[idx].copyWith(status: 'Paid');
    notifyListeners();
  }

  // --- CUSTOMER ACTIONS ---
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
