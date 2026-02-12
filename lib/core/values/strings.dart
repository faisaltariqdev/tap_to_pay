class AppStrings {
  // App Information
  static const String appName = 'Tap to Pay';
  static const String appVersion = '1.0.0';
  
  // Home Screen
  static const String homeTitle = 'Tap to Pay';
  static const String enterAmount = 'Enter Amount';
  static const String amountHint = '0.00';
  static const String tapToPay = 'Tap to Pay';
  static const String processingPayment = 'Processing Payment...';
  
  // Payment Screen
  static const String paymentTitle = 'Payment';
  static const String holdCardNearReader = 'Hold your card near the reader';
  static const String nfcNotSupported = 'NFC is not supported on this device';
  static const String nfcNotEnabled = 'NFC is not enabled. Please enable NFC in settings.';
  static const String paymentProcessing = 'Processing your payment...';
  static const String paymentSuccessful = 'Payment Successful!';
  static const String paymentFailed = 'Payment Failed';
  static const String tryAgain = 'Try Again';
  static const String cancelPayment = 'Cancel Payment';
  
  // Payment Success Screen
  static const String successTitle = 'Payment Successful';
  static const String paymentCompleted = 'Your payment has been completed successfully';
  static const String transactionId = 'Transaction ID';
  static const String amountPaid = 'Amount Paid';
  static const String backToHome = 'Back to Home';
  static const String newPayment = 'New Payment';
  
  // Payment Error Screen
  static const String errorTitle = 'Payment Failed';
  static const String paymentNotCompleted = 'Your payment could not be completed';
  static const String errorReason = 'Error Reason';
  static const String retryPayment = 'Retry Payment';
  static const String contactSupport = 'Contact Support';
  
  // NFC Messages
  static const String nfcReady = 'NFC Ready';
  static const String nfcScanning = 'Scanning for NFC card...';
  static const String nfcCardDetected = 'Card detected';
  static const String nfcCardRead = 'Card read successfully';
  static const String nfcError = 'NFC Error';
  static const String nfcTimeout = 'NFC scan timed out';
  static const String nfcNotAvailable = 'NFC is not available';
  static const String nfcPermissionDenied = 'NFC permission denied';
  
  // Error Messages
  static const String invalidAmount = 'Please enter a valid amount';
  static const String amountTooSmall = 'Amount must be at least \$0.01';
  static const String amountTooLarge = 'Amount cannot exceed \$999,999.99';
  static const String networkError = 'Network error. Please check your connection.';
  static const String serverError = 'Server error. Please try again later.';
  static const String unknownError = 'An unknown error occurred';
  static const String insufficientFunds = 'Insufficient funds';
  static const String cardDeclined = 'Card was declined';
  static const String expiredCard = 'Card has expired';
  static const String incorrectCvc = 'Incorrect CVC';
  static const String processingError = 'Payment processing error';
  
  // Validation Messages
  static const String pleaseEnterAmount = 'Please enter an amount';
  static const String amountRequired = 'Amount is required';
  static const String invalidNumberFormat = 'Invalid number format';
  
  // Button Labels
  static const String confirm = 'Confirm';
  static const String cancel = 'Cancel';
  static const String retry = 'Retry';
  static const String ok = 'OK';
  static const String yes = 'Yes';
  static const String no = 'No';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String close = 'Close';
  static const String back = 'Back';
  static const String next = 'Next';
  static const String previous = 'Previous';
  static const String skip = 'Skip';
  static const String done = 'Done';
  
  // Status Messages
  static const String loading = 'Loading...';
  static const String saving = 'Saving...';
  static const String processing = 'Processing...';
  static const String connecting = 'Connecting...';
  static const String disconnected = 'Disconnected';
  static const String connected = 'Connected';
  
  // Settings
  static const String settings = 'Settings';
  static const String preferences = 'Preferences';
  static const String notifications = 'Notifications';
  static const String privacy = 'Privacy';
  static const String about = 'About';
  static const String help = 'Help';
  static const String support = 'Support';
  static const String termsOfService = 'Terms of Service';
  static const String privacyPolicy = 'Privacy Policy';
  
  // Currency
  static const String currencySymbol = '\$';
  static const String currencyCode = 'USD';
  
  // Time Formats
  static const String timeFormat = 'HH:mm';
  static const String dateFormat = 'MMM dd, yyyy';
  static const String dateTimeFormat = 'MMM dd, yyyy HH:mm';
}
