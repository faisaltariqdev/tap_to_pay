class AppConstants {
  // App Information
  static const String appName = 'Tap to Pay';
  static const String appVersion = '1.0.0';
  
  // Storage Keys
  static const String userPreferencesKey = 'user_preferences';
  static const String paymentHistoryKey = 'payment_history';
  static const String lastAmountKey = 'last_amount';
  
  // Animation Durations
  static const Duration shortAnimationDuration = Duration(milliseconds: 300);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 500);
  static const Duration longAnimationDuration = Duration(milliseconds: 1000);
  
  // UI Constants
  static const double defaultPadding = 16.0;
  static const double smallPadding = 8.0;
  static const double largePadding = 24.0;
  static const double defaultBorderRadius = 12.0;
  static const double smallBorderRadius = 8.0;
  static const double largeBorderRadius = 16.0;
  
  // NFC Constants
  static const Duration nfcScanTimeout = Duration(seconds: 30);
  static const String nfcTechType = 'IsoDep';
  
  // Payment Constants
  static const int maxAmountLength = 8;
  static const double minAmount = 0.01;
  static const double maxAmount = 999999.99;
  
  // Error Messages
  static const String genericErrorMessage = 'Something went wrong. Please try again.';
  static const String networkErrorMessage = 'Network error. Please check your connection.';
  static const String timeoutErrorMessage = 'Request timed out. Please try again.';
}
