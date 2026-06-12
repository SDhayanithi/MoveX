class AppConfig {
  static const String appName = 'MoveX';
  static const String appVersion = '1.0.0';
  
  // Environment configuration
  static const bool isMockMode = true; // Set to false to connect to live API / Firebase
  static const int apiTimeoutMs = 15000;
  
  // Simulated API delay for a smooth premium shimmer experience
  static const Duration simulatedDelay = Duration(milliseconds: 1200);

  // Localization settings
  static const String defaultLocale = 'en';
  static const String defaultCurrencySymbol = '\$';
  
  // Enterprise support metadata
  static const String supportEmail = 'enterprise@movex.com';
  static const String supportPhone = '+1 (800) 555-MOVEX';
  static const String businessAddress = 'Suite 400, Logistics Plaza, New York, NY';
}
