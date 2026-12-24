class AppConfig {
  static const String appName = 'AstroVani';

  /// Keep true for zero-config APK demos (all 3 roles + KYC work end-to-end on one device).
  /// Flip to false once you add your Supabase, Render & Razorpay keys below.
  static const bool demoMode = true;

  static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  static const String supabasePublishableKey = 'YOUR_SUPABASE_PUBLISHABLE_KEY';
  static const String backendBaseUrl = 'https://your-astrovani-api.onrender.com';
  static const String razorpayKeyId = 'rzp_test_REPLACE_WITH_YOUR_KEY';

  /// Default Admin credentials for Demo Mode
  static const String demoAdminEmail = 'admin@astrovani.in';
  static const String demoAdminPassword = 'admin123';

  static const int freeTrialSeconds = 180;
}
