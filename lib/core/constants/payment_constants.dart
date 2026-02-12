class PaymentConstants {
  // Stripe Configuration
  static const String stripePublishableKey = 'pk_test_51QwUMCCmsFtCbz25ucUenGGZyjVkF7Xl8LLZqUEy5Lq8Jy7m0ekdN9aR1okxf7AQAsIXqzS0KecEAFX7N10TmsPJ00YRPG3Wng';
  static const String stripeSecretKey = 'sk_test_your_secret_key_here';
  
  // Payment Methods
  static const String cardPaymentMethod = 'card';
  static const String nfcPaymentMethod = 'nfc';
  
  // Currency
  static const String defaultCurrency = 'usd';
  static const int currencyMultiplier = 100; // Convert to cents
  
  // Amount limits
  static const double minAmount = 0.01;
  static const double maxAmount = 999999.99;
  
  // Payment Status
  static const String paymentStatusPending = 'pending';
  static const String paymentStatusProcessing = 'processing';
  static const String paymentStatusSucceeded = 'succeeded';
  static const String paymentStatusFailed = 'failed';
  static const String paymentStatusCancelled = 'cancelled';
  
  // Error Codes
  static const String insufficientFundsError = 'insufficient_funds';
  static const String cardDeclinedError = 'card_declined';
  static const String expiredCardError = 'expired_card';
  static const String incorrectCvcError = 'incorrect_cvc';
  static const String processingError = 'processing_error';
  static const String networkError = 'network_error';
  
  // NFC Card Types
  static const String visaCard = 'visa';
  static const String mastercard = 'mastercard';
  static const String amexCard = 'amex';
  static const String discoverCard = 'discover';
  static const String unknownCard = 'unknown';
}
