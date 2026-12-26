/// Central Brand & Environment Configuration for Astro With You (astrowithyou.com)
class AppConfig {
  static const String appName = 'Astro With You';
  static const String tagline = 'Unlock Your Destiny Through the Stars';
  static const String subTagline =
      'Thoughtful astrology, horoscopes, and consultations — grounded in tradition with a calm, modern experience.';
  static const String websiteUrl = 'https://www.astrowithyou.com';
  static const String supportPhone = '+91 70115 09225';
  static const String supportEmail = 'pramod101083@gmail.com';
  static const String locationLabel = 'India — online consultations worldwide';
  static const String copyrightText = '© 2026 Astro With You. All rights reserved.';

  static const String logoAssetPath = 'assets/images/astro_with_you_logo.png';

  /// Keep true for zero-config APK demos (all 3 roles + real camera/mic + KYC work on one device).
  /// Flip to false once you add your Supabase, Render & Razorpay keys below.
  static const bool demoMode = true;

  static const String supabaseUrl = 'https://YOUR_PROJECT.supabase.co';
  static const String supabasePublishableKey = 'YOUR_SUPABASE_PUBLISHABLE_KEY';
  static const String backendBaseUrl = 'https://your-astrowithyou-api.onrender.com';
  static const String razorpayKeyId = 'rzp_test_REPLACE_WITH_YOUR_KEY';
  static const String agoraAppId = '';
  static const String googleWebServerClientId = 'YOUR_GOOGLE_WEB_CLIENT_ID.apps.googleusercontent.com';

  /// Admin Login for Demo Mode (matches client's email from astrowithyou.com)
  static const String demoAdminEmail = 'pramod101083@gmail.com';
  static const String demoAdminAltEmail = 'admin@astrowithyou.com';
  static const String demoAdminPassword = 'admin123';

  static const int freeTrialSeconds = 180;
}
