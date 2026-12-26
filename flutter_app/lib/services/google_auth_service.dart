import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../config/app_config.dart';
import '../models/models.dart';
import '../state/app_state.dart';

class GoogleAccountSelection {
  final String email;
  final String displayName;
  final bool isNewAccount;
  final String? idToken;

  const GoogleAccountSelection({
    required this.email,
    required this.displayName,
    required this.isNewAccount,
    this.idToken,
  });
}

class GoogleAuthService {
  static bool _googleInitialized = false;

  /// Production Google Sign-In using google_sign_in v7.2.0 + Supabase ID Token exchange.
  /// In Demo Mode (APK testing without Firebase/OAuth JSON), opens a realistic Google Account Chooser.
  static Future<GoogleAccountSelection?> signInWithGoogle(
    BuildContext context, {
    required UserRole role,
    bool forceNewAccountEntry = false,
  }) async {
    if (!AppConfig.demoMode) {
      return _signInProductionGoogle(context);
    }
    return _showDemoGoogleAccountPicker(
      context,
      role: role,
      forceNewAccountEntry: forceNewAccountEntry,
    );
  }

  static Future<GoogleAccountSelection?> _signInProductionGoogle(
    BuildContext context,
  ) async {
    try {
      final signIn = GoogleSignIn.instance;
      if (!_googleInitialized) {
        await signIn.initialize(
          serverClientId: AppConfig.googleWebServerClientId,
        );
        _googleInitialized = true;
      }

      if (!signIn.supportsAuthenticate()) {
        return null;
      }

      final GoogleSignInAccount account = await signIn.authenticate();
      final String? idToken = account.authentication.idToken;

      if (idToken != null && idToken.isNotEmpty) {
        await Supabase.instance.client.auth.signInWithIdToken(
          provider: OAuthProvider.google,
          idToken: idToken,
        );
      }

      return GoogleAccountSelection(
        email: account.email.trim().toLowerCase(),
        displayName: (account.displayName ?? account.email.split('@').first).trim(),
        isNewAccount: false,
        idToken: idToken,
      );
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade700,
            content: Text('Google Sign-In failed: $e'),
          ),
        );
      }
      return null;
    }
  }

  static Future<GoogleAccountSelection?> _showDemoGoogleAccountPicker(
    BuildContext context, {
    required UserRole role,
    bool forceNewAccountEntry = false,
  }) async {
    final appState = AppStateScope.of(context);
    final emailCtrl = TextEditingController();
    final nameCtrl = TextEditingController();
    bool showNewForm = forceNewAccountEntry;

    return showModalBottomSheet<GoogleAccountSelection>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setSheetState) {
          final isAstro = role == UserRole.astrologer;
          final existingUsers = appState.registeredUserGmails.entries.toList();
          final existingAstros = appState.astrologers;
          final pendingKycs = appState.kycApplications
              .where((k) => k.status != KycStatus.approved)
              .toList();

          return Padding(
            padding: EdgeInsets.fromLTRB(
              18,
              18,
              18,
              MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey.shade300),
                        ),
                        child: const Text(
                          'G',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w900,
                            color: Color(0xFF4285F4),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isAstro
                                  ? 'Sign in with Google (Astrologer)'
                                  : 'Sign in with Google (User)',
                              style: const TextStyle(
                                fontSize: 16.5,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              isAstro
                                  ? 'Existing Gmail opens Partner Portal • New Gmail starts KYC'
                                  : 'Choose an existing Gmail or add a new Gmail account',
                              style: TextStyle(
                                fontSize: 11.5,
                                color: Colors.grey.shade600,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.pop(ctx),
                      ),
                    ],
                  ),
                  const Divider(height: 22),

                  if (!showNewForm) ...[
                    if (!isAstro) ...[
                      const Text(
                        'Already Registered User Accounts',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569)),
                      ),
                      const SizedBox(height: 6),
                      ...existingUsers.map(
                        (entry) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: const Color(0xFF0F172A),
                              child: Text(
                                entry.value.substring(0, 1).toUpperCase(),
                                style: const TextStyle(
                                    color: Color(0xFFF4C44E),
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            title: Text(entry.value,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Text(entry.key,
                                style: const TextStyle(fontSize: 12)),
                            trailing: const Chip(
                              label: Text('Registered',
                                  style: TextStyle(
                                      fontSize: 10.5, color: Colors.green)),
                            ),
                            onTap: () => Navigator.pop(
                              ctx,
                              GoogleAccountSelection(
                                email: entry.key,
                                displayName: entry.value,
                                isNewAccount: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ] else ...[
                      const Text(
                        'Already Registered Verified Astrologers',
                        style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF475569)),
                      ),
                      const SizedBox(height: 6),
                      ...existingAstros.take(2).map(
                        (a) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: Color(a.accentColorValue),
                              child: Text(a.avatarInitials,
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold)),
                            ),
                            title: Text(a.name,
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 14)),
                            subtitle: Text(
                              '${a.email}\nOpens Astrologer Portal directly',
                              style: const TextStyle(fontSize: 11.5),
                            ),
                            isThreeLine: true,
                            trailing: const Chip(
                              label: Text('Verified',
                                  style: TextStyle(
                                      fontSize: 10.5, color: Colors.green)),
                            ),
                            onTap: () => Navigator.pop(
                              ctx,
                              GoogleAccountSelection(
                                email: a.email,
                                displayName: a.name,
                                isNewAccount: false,
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (pendingKycs.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        const Text(
                          'KYC Submitted (Pending / Rejected)',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF475569)),
                        ),
                        const SizedBox(height: 6),
                        ...pendingKycs.map(
                          (k) => Card(
                            margin: const EdgeInsets.only(bottom: 8),
                            child: ListTile(
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFFFF8E1),
                                child: Icon(Icons.hourglass_top,
                                    color: Color(0xFFB8860B), size: 18),
                              ),
                              title: Text(k.fullName,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5)),
                              subtitle: Text(k.email,
                                  style: const TextStyle(fontSize: 11.5)),
                              trailing: Chip(
                                label: Text(k.status.name.toUpperCase(),
                                    style: const TextStyle(fontSize: 10)),
                              ),
                              onTap: () => Navigator.pop(
                                ctx,
                                GoogleAccountSelection(
                                  email: k.email,
                                  displayName: k.fullName,
                                  isNewAccount: false,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                    const SizedBox(height: 6),
                    OutlinedButton.icon(
                      onPressed: () => setSheetState(() => showNewForm = true),
                      icon: const Icon(Icons.person_add_alt_1_outlined),
                      label: Text(
                        isAstro
                            ? 'Use another Gmail account (New Astrologer → KYC)'
                            : 'Use another Gmail account (New User)',
                      ),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        side: const BorderSide(color: Color(0xFF0F172A)),
                      ),
                    ),
                  ] else ...[
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFE5B23E)),
                      ),
                      child: Text(
                        isAstro
                            ? 'New Astrologer Onboarding: Authenticate your Gmail account first. Next, you will complete Profile, Bank KYC, Live Photo & Automated Video KYC.'
                            : 'New User Sign-Up: Enter your Gmail address and name to create your Astro With You account instantly.',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Your Full Name *',
                        prefixIcon: Icon(Icons.person_outline),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: emailCtrl,
                      keyboardType: TextInputType.emailAddress,
                      decoration: const InputDecoration(
                        labelText: 'Gmail Address (e.g. name@gmail.com) *',
                        prefixIcon: Icon(Icons.mail_outline),
                        border: OutlineInputBorder(),
                        isDense: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        if (!forceNewAccountEntry) ...[
                          OutlinedButton(
                            onPressed: () =>
                                setSheetState(() => showNewForm = false),
                            child: const Text('Back'),
                          ),
                          const SizedBox(width: 10),
                        ],
                        Expanded(
                          child: FilledButton.icon(
                            onPressed: () {
                              final rawEmail = emailCtrl.text.trim().toLowerCase();
                              if (!rawEmail.contains('@') ||
                                  !rawEmail.contains('.')) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                        'Please enter a valid Gmail address (e.g. yourname@gmail.com).'),
                                  ),
                                );
                                return;
                              }
                              final dispName = nameCtrl.text.trim().isEmpty
                                  ? rawEmail.split('@').first
                                  : nameCtrl.text.trim();
                              Navigator.pop(
                                ctx,
                                GoogleAccountSelection(
                                  email: rawEmail,
                                  displayName: dispName,
                                  isNewAccount: true,
                                ),
                              );
                            },
                            icon: const Icon(Icons.verified_outlined, size: 18),
                            label: Text(
                              isAstro
                                  ? 'Authenticate Gmail & Start KYC'
                                  : 'Continue with Gmail',
                              style:
                                  const TextStyle(fontWeight: FontWeight.bold),
                            ),
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFF0F172A),
                              foregroundColor: const Color(0xFFF4C44E),
                              padding: const EdgeInsets.symmetric(vertical: 13),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
