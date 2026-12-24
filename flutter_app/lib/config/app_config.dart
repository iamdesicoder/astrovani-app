/// Central configuration for AstroVani MVP.
/// Keep [demoMode] = true to test & pitch the full Android APK with ₹0 setup.
/// Flip [demoMode] = false once you paste your Supabase, Render & Razorpay keys.
class AppConfig {
  static const String appName = 'AstroVani';

  /// When true: runs with instant guest login, simulated astrologer replies,
  /// offline deterministic Vedic Kundli engine, and instant demo wallet top-ups.
  static const bool demoMode = true;

  /// Supabase Free Tier (https://supabase.com)
  static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  static const String supabaseAnonKey = 'YOUR_SUPABASE_PUBLISHABLE_KEY';

  /// Render Free Tier Node.js + Socket.IO Backend
  /// Tip: Use http://10.0.2.2:3000 for Android Emulator pointing to localhost.
  static const String backendBaseUrl = 'https://your-astrovani-api.onrender.com';

  /// Razorpay Key ID (Test or Live)
  static const String razorpayKeyId = 'rzp_test_REPLACE_WITH_YOUR_KEY';

  /// Free first chat duration in seconds (3 minutes = 180s)
  static const int freeTrialSeconds = 180;
}
