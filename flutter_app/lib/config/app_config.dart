class AppConfig {
  static const String appName = 'AstroVani';

  /// Keep true for zero-config APK demos (all 3 roles + real camera/mic + KYC work on one device).
  /// Flip to false once you add your Supabase, Render & Razorpay keys below.
  static const bool demoMode = true;

  static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  static const String supabasePublishableKey = 'YOUR_SUPABASE_PUBLISHABLE_KEY';
  static const String backendBaseUrl = 'https://your-astrovani-api.onrender.com';
  static const String razorpayKeyId = 'rzp_test_REPLACE_WITH_YOUR_KEY';

  /// Optional: Add Agora App ID (10,000 free mins/mo) when enabling cross-device video delivery
  static const String agoraAppId = '';

  static const String demoAdminEmail = 'admin@astrovani.in';
  static const String demoAdminPassword = 'admin123';

  static const int freeTrialSeconds = 180;
}
