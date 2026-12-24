import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../config/app_config.dart';
import '../services/payment_service.dart';
import '../state/app_state.dart';

class WalletScreen extends StatefulWidget {
  const WalletScreen({super.key});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  final _paymentService = PaymentService();
  double? _pendingAmount;

  static const _packs = [
    (50.0, 'Starter'),
    (100.0, 'Popular'),
    (200.0, '+10% Extra'),
    (500.0, 'Best Value'),
    (1000.0, 'VIP Pack'),
  ];

  @override
  void initState() {
    super.initState();
    _paymentService.init(
      onSuccess: (paymentId) {
        if (!mounted || _pendingAmount == null) return;
        final amount = _pendingAmount!;
        _pendingAmount = null;
        AppStateScope.of(context).creditWallet(
          amount: amount,
          description: 'Wallet Top-up ($paymentId)',
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('₹${amount.toStringAsFixed(0)} added to wallet!'),
            backgroundColor: Colors.green,
          ),
        );
      },
      onFailure: (err) {
        if (!mounted) return;
        _pendingAmount = null;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(err), backgroundColor: Colors.red),
        );
      },
    );
  }

  @override
  void dispose() {
    _paymentService.dispose();
    super.dispose();
  }

  void _triggerRecharge(double amount) {
    final appState = AppStateScope.of(context);
    _pendingAmount = amount;
    _paymentService.startRecharge(
      amountInr: amount,
      userName: appState.userName,
      userEmail: appState.userEmail,
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Balance Card
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF1A1A2E), Color(0xFF2D2D5A)],
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Available Wallet Balance',
                      style: TextStyle(color: Colors.white70, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '₹${appState.walletBalance.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFFF4B400),
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${appState.userName} • ${appState.userEmail}',
                      style: const TextStyle(color: Colors.white60, fontSize: 12),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: appState.logout,
                icon: const Icon(Icons.logout, color: Colors.white70),
                tooltip: 'Logout',
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),

        // Recharge Packs
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Add Money to Wallet',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            Text(
              AppConfig.demoMode ? 'Demo Instant Top-up' : 'Razorpay UPI/Card',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: _packs.map((pack) {
            final (amount, tag) = pack;
            return InkWell(
              onTap: () => _triggerRecharge(amount),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: 104,
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF4B400), width: 1.5),
                ),
                child: Column(
                  children: [
                    Text(
                      '₹${amount.toStringAsFixed(0)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1A1A2E),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        tag,
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFFB8860B),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 24),

        // Transaction Ledger
        const Text(
          'Wallet Ledger History',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ...appState.transactions.map((tx) {
          final isCredit = tx.isCredit;
          return Card(
            margin: const EdgeInsets.only(bottom: 8),
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor:
                    isCredit ? Colors.green.shade50 : Colors.red.shade50,
                child: Icon(
                  isCredit ? Icons.arrow_downward : Icons.arrow_upward,
                  color: isCredit ? Colors.green : Colors.red,
                  size: 18,
                ),
              ),
              title: Text(tx.description, style: const TextStyle(fontSize: 14)),
              subtitle: Text(
                DateFormat('dd MMM, hh:mm a').format(tx.createdAt),
                style: const TextStyle(fontSize: 11),
              ),
              trailing: Text(
                '${isCredit ? '+' : '-'}₹${tx.amount.toStringAsFixed(0)}',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                  color: isCredit ? Colors.green.shade700 : Colors.red.shade700,
                ),
              ),
            ),
          );
        }),
      ],
    );
  }
}
