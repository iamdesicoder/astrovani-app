import 'package:flutter/material.dart';
import '../config/app_config.dart';
import '../l10n/app_strings.dart';
import '../models/models.dart';
import '../services/google_auth_service.dart';
import '../state/app_state.dart';
import '../widgets/brand_logo.dart';
import 'astrologer_kyc_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Main login screen ONLY exposes User & Astrologer.
  // Admin Login is hidden inside the top-right Settings gear menu.
  UserRole _selectedRole = UserRole.customer;
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _signingInWithGoogle = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  /// Primary Gmail / Google Authentication flow for both Users & Astrologers
  Future<void> _handleGoogleLogin({bool forceNewAccountEntry = false}) async {
    if (_signingInWithGoogle) return;
    setState(() => _signingInWithGoogle = true);

    final selection = await GoogleAuthService.signInWithGoogle(
      context,
      role: _selectedRole,
      forceNewAccountEntry: forceNewAccountEntry,
    );

    if (!mounted) return;
    setState(() => _signingInWithGoogle = false);
    if (selection == null) return;

    final appState = AppStateScope.of(context);
    final email = selection.email.trim().toLowerCase();
    final displayName = selection.displayName.trim().isEmpty
        ? email.split('@').first
        : selection.displayName.trim();

    if (_selectedRole == UserRole.customer) {
      final wasNew = appState.registerUserGmailIfNew(email, displayName);
      appState.login(
        role: UserRole.customer,
        name: appState.registeredUserGmails[email] ?? displayName,
        email: email,
      );
      _showSnack(
        wasNew
            ? 'Welcome $displayName! New User account created via Gmail.'
            : 'Welcome back $displayName! Signed in with Gmail.',
        isSuccess: true,
      );
      return;
    }

    // ASTROLOGER GMAIL FLOW:
    // 1. Already registered & verified astrologer -> open Partner Portal directly!
    final approved = appState.astrologers
        .where((a) => a.email.toLowerCase() == email)
        .toList();
    if (approved.isNotEmpty) {
      appState.login(
        role: UserRole.astrologer,
        name: approved.first.name,
        email: email,
      );
      _showSnack(
        'Signed in via Gmail as ${approved.first.name} — opening Astrologer Portal.',
        isSuccess: true,
      );
      return;
    }

    // 2. Astrologer already submitted KYC (pending / rejected) -> open KYC status screen
    final existingKyc = appState.kycApplications
        .where((k) => k.email.toLowerCase() == email)
        .toList();
    if (existingKyc.isNotEmpty) {
      appState.login(
        role: UserRole.astrologer,
        name: existingKyc.first.fullName,
        email: email,
      );
      _showSnack('Signed in via Gmail — checking your KYC verification status.');
      return;
    }

    // 3. Brand-new Astrologer -> Gmail verified first, now proceed directly to KYC Registration!
    _showSnack(
      'Gmail verified ($email). Complete your Astrologer KYC & Video Verification to join.',
      isSuccess: true,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AstrologerKycScreen(
          prefillName: displayName,
          prefillEmail: email,
          isGoogleVerified: true,
        ),
      ),
    );
  }

  /// Secondary Email & Password Login
  void _handleEmailLogin() {
    final appState = AppStateScope.of(context);
    final email = _emailCtrl.text.trim().toLowerCase();

    if (email.isEmpty || !email.contains('@')) {
      _showSnack('Please enter a valid email address');
      return;
    }

    if (_selectedRole == UserRole.astrologer) {
      final approved = appState.astrologers
          .where((a) =>
              a.email.toLowerCase() == email ||
              (email == 'raghav@astrowithyou.com' && a.id == 'astro_1'))
          .toList();
      final kyc = appState.kycApplications
          .where((k) => k.email.toLowerCase() == email)
          .toList();

      if (approved.isNotEmpty) {
        appState.login(
          role: UserRole.astrologer,
          name: approved.first.name,
          email: approved.first.email,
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

      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('New Astrologer Registration'),
          content: const Text(
            'No registered Astrologer account found for this email. New astrologers must begin with Gmail authentication and complete KYC & Video Verification.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton.icon(
              onPressed: () {
                Navigator.pop(ctx);
                _handleGoogleLogin(forceNewAccountEntry: true);
              },
              icon: const Icon(Icons.mail_outline, size: 17),
              label: const Text('Verify Gmail & Start KYC'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: const Color(0xFFF4C44E),
              ),
            ),
          ],
        ),
      );
      return;
    }

    final name =
        _nameCtrl.text.trim().isEmpty ? email.split('@').first : _nameCtrl.text.trim();
    appState.registerUserGmailIfNew(email, name);
    appState.login(
      role: UserRole.customer,
      name: name,
      email: email,
    );
  }

  /// Hidden Settings & App Info Modal (Contains Discreet Staff/Admin Access)
  void _openAppSettingsModal() {
    final appState = AppStateScope.of(context);
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(18, 18, 18, 22),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.settings_outlined, color: Color(0xFF0F172A)),
                SizedBox(width: 8),
                Text(
                  'App Settings & Info',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const Divider(height: 22),
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.translate_outlined),
              title: Text(AppStrings.t(context, 'select_language')),
              subtitle: Text(AppStrings.languageLabel(appState.appLanguageCode)),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(ctx);
                AppStrings.showLanguagePicker(context);
              },
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              secondary: const Icon(Icons.dark_mode_outlined),
              title: Text(AppStrings.t(context, 'dark_mode')),
              value: appState.isDarkMode,
              onChanged: (v) {
                appState.toggleDarkMode(v);
                Navigator.pop(ctx);
              },
            ),
            const ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.language),
              title: Text('Official Website'),
              subtitle: Text('www.astrowithyou.com • ${AppConfig.supportPhone}'),
            ),
            const Divider(height: 18),
            // Subtle Staff / Admin Access hidden inside Settings
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: Icon(Icons.lock_outline,
                  size: 19, color: Colors.grey.shade600),
              title: Text(
                'Authorized Staff Portal',
                style: TextStyle(
                  fontSize: 13.5,
                  color: Colors.grey.shade700,
                  fontWeight: FontWeight.w500,
                ),
              ),
              subtitle: Text(
                'Build v8.1.0 • Internal access only',
                style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
              ),
              trailing: Icon(Icons.chevron_right,
                  size: 18, color: Colors.grey.shade500),
              onTap: () {
                Navigator.pop(ctx);
                _openHiddenAdminLoginDialog();
              },
            ),
          ],
        ),
      ),
    );
  }

  void _openHiddenAdminLoginDialog() {
    final adminEmailCtrl = TextEditingController();
    final adminPassCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.admin_panel_settings, color: Color(0xFF0F172A)),
            const SizedBox(width: 8),
            const Expanded(
              child: Text('Admin Portal Login', style: TextStyle(fontSize: 17)),
            ),
            IconButton(
              tooltip: 'Auto-fill Admin Demo Credentials',
              icon: const Icon(Icons.bolt, color: Color(0xFFE5B23E), size: 20),
              onPressed: () {
                adminEmailCtrl.text = AppConfig.demoAdminEmail;
                adminPassCtrl.text = AppConfig.demoAdminPassword;
              },
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Restricted to authorized Astro With You administrators.',
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: adminEmailCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Admin Email',
                prefixIcon: Icon(Icons.email_outlined),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: adminPassCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Admin Password',
                prefixIcon: Icon(Icons.lock_outline),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              final e = adminEmailCtrl.text.trim().toLowerCase();
              final p = adminPassCtrl.text.trim();
              final validEmail = e == AppConfig.demoAdminEmail ||
                  e == AppConfig.demoAdminAltEmail;
              if (!validEmail || p != AppConfig.demoAdminPassword) {
                _showSnack(
                  'Invalid credentials. Demo Admin: ${AppConfig.demoAdminEmail} / ${AppConfig.demoAdminPassword}',
                );
                return;
              }
              Navigator.pop(ctx);
              AppStateScope.of(context).login(
                role: UserRole.admin,
                name: 'Astro With You Admin',
                email: e,
              );
            },
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0F172A),
              foregroundColor: const Color(0xFFF4C44E),
            ),
            child: const Text('Sign In'),
          ),
        ],
      ),
    );
  }

  void _showSnack(String msg, {bool isSuccess = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(msg),
        backgroundColor: isSuccess ? Colors.green.shade700 : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppStateScope.of(context);
    final isAstro = _selectedRole == UserRole.astrologer;

    final roleSubtitle = isAstro
        ? 'Partner console for consultations, AstroMall & payouts'
        : AppConfig.tagline;

    return Scaffold(
      backgroundColor: const Color(0xFF0F172A),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(22),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Top Bar: Language Picker + Discreet Settings Gear (Admin Login hidden inside)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () => AppStrings.showLanguagePicker(context),
                        icon: const Icon(Icons.translate,
                            size: 16, color: Color(0xFFF4C44E)),
                        label: Text(
                          AppStrings.languageLabel(appState.appLanguageCode),
                          style: const TextStyle(
                              color: Colors.white, fontSize: 12),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0x66E5B23E)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 12, vertical: 6),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton(
                        tooltip: AppStrings.t(context, 'settings'),
                        icon: const Icon(Icons.settings_outlined,
                            color: Colors.white70, size: 22),
                        onPressed: _openAppSettingsModal,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  const Center(child: BrandLogo(size: 82)),
                  const SizedBox(height: 12),
                  const Text(
                    AppConfig.appName,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    roleSubtitle,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                        color: Color(0xFFF4C44E), fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '◎ 15+ Years Experience  •  ✶ 100K+ Clients  •  ✦ Vedic Insights',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60, fontSize: 11),
                  ),
                  const SizedBox(height: 20),

                  // 2-Role Switcher ONLY (User / Astrologer) — Admin is hidden in Settings
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E2949),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        _roleTab(UserRole.customer,
                            AppStrings.t(context, 'user'), Icons.person),
                        _roleTab(
                            UserRole.astrologer,
                            AppStrings.t(context, 'astrologer'),
                            Icons.auto_awesome),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  Card(
                    color: const Color(0xFFFFFDF7),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18)),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            isAstro
                                ? AppStrings.t(context, 'astro_login')
                                : AppStrings.t(context, 'user_login'),
                            style: const TextStyle(
                                fontSize: 19,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0F172A)),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isAstro
                                ? 'Sign in with Gmail: Registered astrologers enter portal directly; new astrologers verify Gmail then complete KYC.'
                                : 'Sign in with Gmail for both new sign-ups & existing users.',
                            style: TextStyle(
                                fontSize: 11.5, color: Colors.grey.shade600),
                          ),
                          const SizedBox(height: 16),

                          // PRIMARY CTA: CONTINUE WITH GOOGLE (GMAIL)
                          FilledButton(
                            onPressed: _signingInWithGoogle
                                ? null
                                : () => _handleGoogleLogin(),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF0F172A),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                              side: BorderSide(
                                  color: Colors.grey.shade400, width: 1.2),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _signingInWithGoogle
                                ? const SizedBox(
                                    height: 18,
                                    width: 18,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        alignment: Alignment.center,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                              color: Colors.grey.shade300),
                                        ),
                                        child: const Text(
                                          'G',
                                          style: TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 15,
                                            color: Color(0xFF4285F4),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        isAstro
                                            ? 'Continue with Gmail (Astrologer)'
                                            : 'Continue with Gmail (User)',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14.5,
                                        ),
                                      ),
                                    ],
                                  ),
                          ),

                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                  child: Divider(color: Colors.grey.shade300)),
                              Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Text(
                                  'or use email',
                                  style: TextStyle(
                                      fontSize: 11.5,
                                      color: Colors.grey.shade600),
                                ),
                              ),
                              Expanded(
                                  child: Divider(color: Colors.grey.shade300)),
                            ],
                          ),
                          const SizedBox(height: 14),

                          if (!isAstro) ...[
                            TextField(
                              controller: _nameCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Full Name',
                                prefixIcon: Icon(Icons.person_outline),
                                border: OutlineInputBorder(),
                                isDense: true,
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],

                          TextField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: InputDecoration(
                              labelText: isAstro
                                  ? 'Registered Astrologer Email'
                                  : 'Email Address',
                              prefixIcon: const Icon(Icons.email_outlined),
                              border: const OutlineInputBorder(),
                              isDense: true,
                            ),
                          ),
                          const SizedBox(height: 10),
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
                          const SizedBox(height: 14),

                          FilledButton(
                            onPressed: _handleEmailLogin,
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFE5B23E),
                              foregroundColor: const Color(0xFF0F172A),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                            child: Text(
                              isAstro
                                  ? 'Login to Astrologer Portal'
                                  : 'Login as User',
                              style: const TextStyle(
                                  fontWeight: FontWeight.bold, fontSize: 14.5),
                            ),
                          ),

                          if (isAstro) ...[
                            const Divider(height: 24),
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF8E1),
                                borderRadius: BorderRadius.circular(12),
                                border:
                                    Border.all(color: const Color(0xFFE5B23E)),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  const Text(
                                    'New Astrologer? Register via Gmail → KYC',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Step 1: Verify your Gmail account. Step 2: Submit Govt ID, PAN, Bank KYC, Live Photo & Automated Video KYC.',
                                    style: TextStyle(
                                        fontSize: 11.5,
                                        color: Colors.grey.shade800),
                                  ),
                                  const SizedBox(height: 10),
                                  FilledButton.icon(
                                    onPressed: () => _handleGoogleLogin(
                                        forceNewAccountEntry: true),
                                    icon: const Icon(
                                        Icons.verified_user_outlined,
                                        size: 18),
                                    label: const Text(
                                        'Start with Gmail & Submit KYC'),
                                    style: FilledButton.styleFrom(
                                      backgroundColor: const Color(0xFF0F172A),
                                      foregroundColor: const Color(0xFFF4C44E),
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
                  const SizedBox(height: 12),
                  const Text(
                    'www.astrowithyou.com  •  ${AppConfig.supportPhone}',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white54, fontSize: 11),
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
          padding: const EdgeInsets.symmetric(vertical: 11),
          decoration: BoxDecoration(
            color: active ? const Color(0xFFE5B23E) : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: active ? const Color(0xFF0F172A) : Colors.white70,
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: FontWeight.bold,
                  color: active ? const Color(0xFF0F172A) : Colors.white70,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
