import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'config/app_config.dart';
import 'models/models.dart';
import 'screens/admin_shell.dart';
import 'screens/astrologer_shell.dart';
import 'screens/home_shell.dart';
import 'screens/login_screen.dart';
import 'state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (!AppConfig.demoMode) {
    await Supabase.initialize(
      url: AppConfig.supabaseUrl,
      publishableKey: AppConfig.supabasePublishableKey,
    );
  }

  runApp(const AstroWithYouApp());
}

class AstroWithYouApp extends StatefulWidget {
  const AstroWithYouApp({super.key});

  @override
  State<AstroWithYouApp> createState() => _AstroWithYouAppState();
}

class _AstroWithYouAppState extends State<AstroWithYouApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppStateScope(
      notifier: _appState,
      child: MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFFE5B23E),
            primary: const Color(0xFF0F172A),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF0F172A),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          scaffoldBackgroundColor: const Color(0xFFF8F7F4),
        ),
        home: Builder(
          builder: (ctx) {
            final state = AppStateScope.of(ctx);
            if (!state.isLoggedIn) return const LoginScreen();
            return switch (state.currentRole) {
              UserRole.customer => const HomeShell(),
              UserRole.astrologer => const AstrologerShell(),
              UserRole.admin => const AdminShell(),
            };
          },
        ),
      ),
    );
  }
}
