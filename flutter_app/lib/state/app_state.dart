import 'package:flutter/material.dart';
import '../data/mock_data.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  bool _isLoggedIn = false;
  String _userName = 'Guest User';
  String _userEmail = 'demo@astrovani.in';
  double _walletBalance = 100.0; // Starter demo balance
  bool _freeChatAvailable = true;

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
  String get userName => _userName;
  String get userEmail => _userEmail;
  double get walletBalance => _walletBalance;
  bool get freeChatAvailable => _freeChatAvailable;
  List<Astrologer> get astrologers => MockData.astrologers;
  List<BirthProfile> get birthProfiles => List.unmodifiable(_birthProfiles);
  List<WalletTransaction> get transactions => List.unmodifiable(_transactions);

  BirthProfile? get primaryBirthProfile =>
      _birthProfiles.isNotEmpty ? _birthProfiles.first : null;

  void login({required String name, required String email}) {
    _userName = name.trim().isEmpty ? 'User' : name.trim();
    _userEmail = email.trim().isEmpty ? 'user@astrovani.in' : email.trim();
    _isLoggedIn = true;
    notifyListeners();
  }

  void logout() {
    _isLoggedIn = false;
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

/// Zero-dependency state propagation using Flutter's built-in InheritedNotifier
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
