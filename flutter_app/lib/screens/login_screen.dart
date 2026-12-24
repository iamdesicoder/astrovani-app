import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import 'astrologer_kyc_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  UserRole _selectedRole = UserRole.customer;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _handleEmailLogin() {
    final appState = AppStateScope.of(context);
    final email = _emailCtrl.text.trim().toLowerCase();
    final password = _passwordCtrl.text.trim();

    if (email.isEmpty) {
      _showSnack('Please enter your email address');
      return;
    }

    if (_selectedRole == UserRole.admin) {
      if (email != AppConfig.demoAdminEmail ||
          (password.isNotEmpty && password != AppConfig.demoAdminPassword)) {
        _showSnack(
            'Demo Admin credentials: ${AppConfig.demoAdminEmail} / ${AppConfig.demoAdminPassword}');
        return;
      }
      appState.login(role: UserRole.admin, name: 'Super Admin', email: email);
      return;
    }

    if (_selectedRole == UserRole.astrologer) {
      // Check if email matches an existing approved astrologer OR a submitted KYC application
      final approved = appState.astrologers
          .where((a) => a.email.toLowerCase() == email)
          .toList();
      final kyc = appState.kycApplications
          .where((k) => k.email.toLowerCase() == email)
          .toList();

      if (approved.isNotEmpty) {
        appState.login(
          role: UserRole.astrologer,
          name: approved.first.name,
          email: email,
        );
        return;
      }
      if (kyc.isNotEmpty) {
        appState.login(
          role: UserRole.astrologer,
          name: kyc.first.fullName,
          email: email,
        );
        return;
      }

      // First-time astrologer -> prompt to complete KYC & document verification
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('First-Time Astrologer Registration'),
          content: const Text(
            'No verified astrologer account was found for this email. New astrologers must complete KYC and submit verification documents before going live.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(ctx);
                _openAstrologerKyc();
              },
              child: const Text('Register & Upload KYC'),
            ),
          ],
        ),
      );
      return;
    }

    // Customer login
    appState.login(
      role: UserRole.customer,
      name: _nameCtrl.text.trim().isEmpty ? 'Seeker' : _nameCtrl.text.trim(),
      email: email,
    );
  }

  void _handleInstantDemo() {
    final appState = AppStateScope.of(context);
    switch (_selectedRole) {
      case UserRole.customer:
        appState.login(
          role: UserRole.customer,
          name: 'Demo User',
          email: 'demo@astrovani.in',
        );
        break;
      case UserRole.astrologer:
        appState.login(
          role: UserRole.astrologer,
          name: 'Acharya Raghav Sharma',
          email: 'raghav@astrovani.in',
        );
        break;
      case UserRole.admin:
        appState.login(
          role: UserRole.admin,
          name: 'Platform Admin',
          email: AppConfig.demoAdminEmail,
        );
        break;
    }
  }

  void _openAstrologerKyc() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AstrologerKycScreen(
          prefillName: _nameCtrl.text.trim(),
          prefillEmail: _emailCtrl.text.trim(),
        ),
      ),
    );
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);

    final roleSubtitle = switch (_selectedRole) {
      UserRole.customer => 'Consult verified astrologers, Free Kundli & Live Q&A',
      UserRole.astrologer => 'Partner console for consultations, Live streams & payouts',
      UserRole.admin => 'Review Astrologer KYC docs, set rates & manage platform',
    };

    final demoBtnLabel = switch (_selectedRole) {
      UserRole.customer => 'Instant Demo User (₹100 Wallet)',
      UserRole.astrologer => 'Instant Demo Verified Astrologer',
      UserRole.admin => 'Instant Demo Admin (${appState.pendingKycCount} Pending KYC)',
    };

    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Icon(Icons.auto_awesome, size: 58, color: Color(0xFFF4B400)),
                  const SizedBox(height: 10),
                  const Text(
                    AppConfig.appName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.8,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    roleSubtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white70, fontSize: 12.5),
                  ),
                  const SizedBox(height: 22),

                  // 3-Role Switcher (User / Astrologer / Admin)
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF262645),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        _roleTab(UserRole.customer, 'User', Icons.person),
                        _roleTab(UserRole.astrologer, 'Astrologer', Icons.auto_awesome),
                        _roleTab(UserRole.admin, 'Admin', Icons.admin_panel_settings),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  Card(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            _selectedRole == UserRole.customer
                                ? 'User Login'
                                : _selectedRole == UserRole.astrologer
                                    ? 'Astrologer Partner Login'
                                    : 'Admin Control Login',
                            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _selectedRole == UserRole.admin
                                ? 'Demo: ${AppConfig.demoAdminEmail} / ${AppConfig.demoAdminPassword}'
                                : _selectedRole == UserRole.astrologer
                                    ? 'Verified partner email (e.g. raghav@astrovani.in) or register below'
                                    : 'Zero-cost Email Auth (no SMS OTP charges)',
                            style: TextStyle(fontSize: 11.5, color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 16),

                          if (_selectedRole == UserRole.customer) ...[
                            TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 12),
                          ],

                          TextField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: _selectedRole == UserRole.admin
                                  ? 'Admin Email'
                                  : 'Email Address',
                              prefixIcon: const Icon(Icons.email_outlined),
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _passwordCtrl,
                            obscureText: true,
                            decoration: const InputDecoration(
                              labelText: 'Password',
                              prefixIcon: Icon(Icons.lock_outline),
                              border: OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 16),

                          FilledButton(
                            onPressed: _handleEmailLogin,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFF4B400),
                              foregroundColor: const Color(0xFF1A1A2E),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              'Login as ${_selectedRole.name[0].toUpperCase()}${_selectedRole.name.substring(1)}',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 15),
                            ),
                          ),
                          const SizedBox(height: 10),

                          OutlinedButton.icon(
                            onPressed: _handleInstantDemo,
                            icon: const Icon(Icons.bolt, size: 18),
                            label: Text(demoBtnLabel, style: const TextStyle(fontSize: 13)),
                            style: OutlinedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                            ),
                          ),

                          // First-Time Astrologer Registration & KYC CTA
                          if (_selectedRole == UserRole.astrologer) ...[
                            const Divider(height: 26),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8E1),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: const Color(0xFFFFE082)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'New Astrologer? Join AstroVani',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5,
                                      color: Color(0xFF1A1A2E),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'First-time partners must complete KYC (Aadhaar, PAN, Bank) & upload verification certificates for Admin approval.',
                                    style: TextStyle(
                                        fontSize: 11.5, color: Colors.grey.shade800),
                                  ),
                                  const SizedBox(height: 10),
                                  FilledButton.icon(
                                    onPressed: _openAstrologerKyc,
                                    icon: const Icon(Icons.verified_user_outlined, size: 18),
                                    label: const Text('Register & Submit KYC Documents'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF1A1A2E),
                                      foregroundColor: const Color(0xFFF4B400),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _roleTab(UserRole role, String label, IconData icon) {
    final active = _selectedRole == role;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedRole = role),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFF4B400) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 16,
                color: active ? const Color(0xFF1A1A2E) : Colors.white70,
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: active ? const Color(0xFF1A1A2E) : Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
