// import 'dart:async';
// import 'package:get/get.dart';
// import '../../../domain/entities/payment_entity.dart';
// import '../../../domain/entities/card_entity.dart';
// import '../../../domain/repositories/ipayment_repository.dart';
// import '../../../domain/repositories/incf_repository.dart';
// import '../../../shared/services/storage_service.dart';
// import '../../../shared/services/stripe_terminal_service.dart';
// import '../../../shared/services/nfc_service.dart';
// import '../../../core/utils/helpers.dart';
// import '../../../core/constants/payment_constants.dart';
// import '../../../core/values/strings.dart';
// import '../../../app/routes/app_routes.dart';
//
// class PaymentController extends GetxController {
//   // Repositories
//   final IPaymentRepository _paymentRepository;
//   final INfcRepository _nfcRepository;
//   final StorageService _storageService;
//   final StripeTerminalService _stripeTerminalService;
//
//   // Constructor
//   PaymentController(
//     this._paymentRepository,
//     this._nfcRepository,
//     this._storageService,
//     this._stripeTerminalService,
//   );
//
//   // Reactive variables
//   final RxDouble amount = 0.0.obs;
//   final RxString currency = PaymentConstants.defaultCurrency.obs;
//   final RxString paymentStatus = PaymentConstants.paymentStatusPending.obs;
//   final RxBool isProcessing = false.obs;
//   final RxBool isNfcScanning = false.obs;
//   final RxString nfcStatus = 'Ready'.obs;
//   final Rx<PaymentEntity?> currentPayment = Rx<PaymentEntity?>(null);
//   final Rx<CardEntity?> detectedCard = Rx<CardEntity?>(null);
//   final RxString errorMessage = ''.obs;
//
//   // Stream subscriptions
//   late StreamSubscription _nfcCardSubscription;
//   late StreamSubscription _nfcStatusSubscription;
//
//   @override
//   void onInit() {
//     super.onInit();
//     _initializePayment();
//     _setupNfcListeners();
//   }
//
//   @override
//   void onClose() {
//     _nfcCardSubscription.cancel();
//     _nfcStatusSubscription.cancel();
//     super.onClose();
//   }
//
//   /// Initialize payment with arguments
//   void _initializePayment() {
//     final arguments = Get.arguments as Map<String, dynamic>?;
//     if (arguments != null) {
//       amount.value = arguments['amount'] ?? 0.0;
//       currency.value = arguments['currency'] ?? PaymentConstants.defaultCurrency;
//     }
//   }
//
//   /// Setup NFC listeners
//   void _setupNfcListeners() {
//     _nfcCardSubscription = _nfcRepository.nfcCardStream.listen(
//       (card) {
//         if (card != null) {
//           detectedCard.value = card;
//           _processDetectedCard(card);
//         }
//       },
//       onError: (error) {
//         errorMessage.value = 'NFC Error: ${error.toString()}';
//         _stopNfcScanning();
//       },
//     );
//
//     _nfcStatusSubscription = _nfcRepository.nfcStatusStream.listen(
//       (status) {
//         nfcStatus.value = status;
//       },
//     );
//   }
//
//   /// Start NFC scanning
//   Future<void> startNfcScanning() async {
//     try {
//       isNfcScanning.value = true;
//       nfcStatus.value = 'Scanning...';
//
//       final isAvailable = await _nfcRepository.isNfcAvailable();
//       if (!isAvailable) {
//         throw Exception(AppStrings.nfcNotSupported);
//       }
//
//       final isEnabled = await _nfcRepository.isNfcEnabled();
//       if (!isEnabled) {
//         throw Exception(AppStrings.nfcNotEnabled);
//       }
//
//       await _nfcRepository.startNfcSession();
//     } catch (e) {
//       errorMessage.value = e.toString();
//       isNfcScanning.value = false;
//       nfcStatus.value = 'Error';
//       Helpers.showErrorSnackBar(e.toString());
//     }
//   }
//
//   /// Stop NFC scanning
//   Future<void> _stopNfcScanning() async {
//     try {
//       await _nfcRepository.stopNfcSession();
//       isNfcScanning.value = false;
//       nfcStatus.value = 'Ready';
//     } catch (e) {
//       // Handle error silently
//     }
//   }
//
//   /// Process detected NFC card
//   Future<void> _processDetectedCard(CardEntity card) async {
//     try {
//       isProcessing.value = true;
//       paymentStatus.value = PaymentConstants.paymentStatusProcessing;
//
//       // Create payment intent
//       final payment = await _paymentRepository.processPayment(
//         amount: amount.value,
//         currency: currency.value,
//         metadata: {
//           'card_type': card.cardType ?? 'unknown',
//           'card_last4': card.cardNumber.isNotEmpty
//               ? card.cardNumber.substring(card.cardNumber.length - 4)
//               : '0000',
//           'payment_method': 'nfc',
//         },
//       );
//
//       currentPayment.value = payment;
//
//       // Simulate payment processing
//       await Future.delayed(const Duration(seconds: 2));
//
//       // Mark payment as successful (in real implementation, this would come from Stripe)
//       final successfulPayment = PaymentEntity(
//         id: payment.id,
//         amount: payment.amount,
//         currency: payment.currency,
//         status: PaymentConstants.paymentStatusSucceeded,
//         createdAt: payment.createdAt,
//         transactionId: payment.transactionId,
//         cardLast4: card.cardNumber.isNotEmpty
//             ? card.cardNumber.substring(card.cardNumber.length - 4)
//             : '0000',
//         cardBrand: card.cardType,
//       );
//
//       currentPayment.value = successfulPayment;
//       paymentStatus.value = PaymentConstants.paymentStatusSucceeded;
//
//       // Save to payment history
//       await _savePaymentToHistory(successfulPayment);
//
//       // Navigate to success page
//       Get.offNamed(Routes.PAYMENT_SUCCESS, arguments: {
//         'payment': successfulPayment,
//         'card': card,
//       });
//
//     } catch (e) {
//       paymentStatus.value = PaymentConstants.paymentStatusFailed;
//       errorMessage.value = e.toString();
//
//       // Navigate to error page
//       Get.offNamed(Routes.PAYMENT_ERROR, arguments: {
//         'error': e.toString(),
//         'amount': amount.value,
//         'currency': currency.value,
//       });
//     } finally {
//       isProcessing.value = false;
//       await _stopNfcScanning();
//     }
//   }
//
//   /// Save payment to history
//   Future<void> _savePaymentToHistory(PaymentEntity payment) async {
//     try {
//       final paymentData = {
//         'id': payment.id,
//         'amount': payment.amount,
//         'currency': payment.currency,
//         'status': payment.status,
//         'created_at': payment.createdAt.toIso8601String(),
//         'transaction_id': payment.transactionId,
//         'card_last4': payment.cardLast4,
//         'card_brand': payment.cardBrand,
//       };
//
//       await _storageService.addPaymentToHistory(paymentData);
//     } catch (e) {
//       // Handle error silently
//     }
//   }
//
//   /// Cancel payment
//   void cancelPayment() {
//     _stopNfcScanning();
//     isProcessing.value = false;
//     paymentStatus.value = PaymentConstants.paymentStatusCancelled;
//     Get.back();
//   }
//
//   /// Retry payment
//   void retryPayment() {
//     errorMessage.value = '';
//     paymentStatus.value = PaymentConstants.paymentStatusPending;
//     startNfcScanning();
//   }
//
//   /// Get formatted amount
//   String get formattedAmount {
//     return '\$${amount.value.toStringAsFixed(2)}';
//   }
//
//   /// Check if payment is successful
//   bool get isPaymentSuccessful {
//     return paymentStatus.value == PaymentConstants.paymentStatusSucceeded;
//   }
//
//   /// Check if payment failed
//   bool get isPaymentFailed {
//     return paymentStatus.value == PaymentConstants.paymentStatusFailed;
//   }
//
//   /// Check if payment is processing
//   bool get isPaymentProcessing {
//     return paymentStatus.value == PaymentConstants.paymentStatusProcessing;
//   }
//
//   /// Get payment status display name
//   String get paymentStatusDisplayName {
//     switch (paymentStatus.value) {
//       case PaymentConstants.paymentStatusPending:
//         return 'Pending';
//       case PaymentConstants.paymentStatusProcessing:
//         return 'Processing';
//       case PaymentConstants.paymentStatusSucceeded:
//         return 'Successful';
//       case PaymentConstants.paymentStatusFailed:
//         return 'Failed';
//       case PaymentConstants.paymentStatusCancelled:
//         return 'Cancelled';
//       default:
//         return 'Unknown';
//     }
//   }
//
//   /// Get card display name
//   String get cardDisplayName {
//     final card = detectedCard.value;
//     if (card != null && card.cardNumber.isNotEmpty) {
//       final last4 = card.cardNumber.length >= 4
//           ? card.cardNumber.substring(card.cardNumber.length - 4)
//           : card.cardNumber;
//       return '${card.cardTypeDisplayName} •••• $last4';
//     }
//     return 'No card detected';
//   }
//
//   /// Reset payment state
//   void resetPaymentState() {
//     paymentStatus.value = PaymentConstants.paymentStatusPending;
//     isProcessing.value = false;
//     isNfcScanning.value = false;
//     currentPayment.value = null;
//     detectedCard.value = null;
//     errorMessage.value = '';
//     nfcStatus.value = 'Ready';
//   }
//
//   /// Navigate back to home
//   void navigateToHome() {
//     Get.offAllNamed(Routes.HOME);
//   }
//
//   /// Navigate to new payment
//   void navigateToNewPayment() {
//     resetPaymentState();
//     Get.offAllNamed(Routes.HOME);
//   }
//
//   /// Initialize Stripe Terminal
//   Future<void> initializeStripeTerminal() async {
//     try {
//       print('Initializing Stripe Terminal...');
//       // The terminal is automatically initialized in the service constructor
//       print('Stripe Terminal initialized');
//     } catch (e) {
//       print('Failed to initialize Stripe Terminal: $e');
//     }
//   }
//
//   /// Discover Stripe Terminal readers
//   Future<void> discoverReaders() async {
//     try {
//       print('Discovering Stripe Terminal readers...');
//       await _stripeTerminalService.discoverReaders();
//       print('Readers discovered: ${_stripeTerminalService.availableReaders.length}');
//     } catch (e) {
//       print('Failed to discover readers: $e');
//     }
//   }
//
//   /// Connect to Stripe Terminal reader
//   Future<void> connectToReader() async {
//     try {
//       if (_stripeTerminalService.availableReaders.isNotEmpty) {
//         final reader = _stripeTerminalService.availableReaders.first;
//         print('Connecting to reader: ${reader.label}');
//         await _stripeTerminalService.connectReader(reader);
//         print('Connected to reader successfully');
//       } else {
//         print('No readers available');
//       }
//     } catch (e) {
//       print('Failed to connect to reader: $e');
//     }
//   }
//
//   /// Process payment with Stripe Terminal
//   Future<void> processPaymentWithTerminal() async {
//     try {
//       if (!_stripeTerminalService.isReadyForPayments()) {
//         throw Exception('Stripe Terminal not ready');
//       }
//
//       isProcessing.value = true;
//       paymentStatus.value = PaymentConstants.paymentStatusProcessing;
//
//       print('Processing payment with Stripe Terminal...');
//
//       // Convert amount to cents
//       final amountInCents = (amount.value * 100).round();
//
//       // Process payment with Stripe Terminal
//       final paymentIntent = await _stripeTerminalService.processPayment(
//         amount: amountInCents,
//         currency: currency.value,
//         metadata: {
//           'payment_method': 'stripe_terminal',
//           'card_type': detectedCard.value?.cardType ?? 'unknown',
//         },
//       );
//
//       // Create payment entity
//       final payment = PaymentEntity(
//         id: paymentIntent.id,
//         amount: amount.value,
//         currency: currency.value,
//         status: PaymentConstants.paymentStatusSucceeded,
//         createdAt: DateTime.now(),
//         transactionId: paymentIntent.id,
//         cardLast4: detectedCard.value?.cardNumber.substring(
//           detectedCard.value!.cardNumber.length - 4,
//         ) ?? '0000',
//         cardBrand: detectedCard.value?.cardType ?? 'unknown',
//       );
//
//       currentPayment.value = payment;
//       paymentStatus.value = PaymentConstants.paymentStatusSucceeded;
//       isProcessing.value = false;
//
//       print('Payment processed successfully with Stripe Terminal');
//
//       // Navigate to success page
//       Get.toNamed(
//         Routes.PAYMENT_SUCCESS,
//         arguments: {
//           'payment': payment,
//           'card': detectedCard.value,
//         },
//       );
//
//     } catch (e) {
//       print('Stripe Terminal payment failed: $e');
//       paymentStatus.value = PaymentConstants.paymentStatusFailed;
//       isProcessing.value = false;
//
//       // Navigate to error page
//       Get.toNamed(
//         Routes.PAYMENT_ERROR,
//         arguments: {
//           'error': e.toString(),
//           'amount': amount.value,
//         },
//       );
//     }
//   }
//
//   /// Get Stripe Terminal connection status
//   String getTerminalStatus() {
//     return _stripeTerminalService.getConnectionStatus();
//   }
//
//   /// Check if Stripe Terminal is ready
//   bool isTerminalReady() {
//     return _stripeTerminalService.isReadyForPayments();
//   }
//
//   /// Get real card data from NFC service
//   Map<String, dynamic>? get realCardData {
//     return Get.find<NfcService>().realCard;
//   }
//
//   /// Get real card display name
//   String get realCardDisplayName {
//     final realCard = realCardData;
//     if (realCard != null) {
//       final cardNumber = realCard['cardNumber'] as String? ?? '';
//       final cardType = realCard['cardType'] as String? ?? 'unknown';
//       final last4 = cardNumber.length >= 4
//           ? cardNumber.substring(cardNumber.length - 4)
//           : cardNumber;
//       return '${cardType.toUpperCase()} •••• $last4';
//     }
//     return 'No real card detected';
//   }
// }


import 'dart:async';
import 'package:get/get.dart';
import '../../../domain/entities/payment_entity.dart';
import '../../../domain/entities/card_entity.dart';
import '../../../domain/repositories/ipayment_repository.dart';
import '../../../domain/repositories/incf_repository.dart';
import '../../../shared/services/storage_service.dart';
import '../../../shared/services/stripe_terminal_service.dart';
import '../../../shared/services/nfc_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/constants/payment_constants.dart';
import '../../../core/values/strings.dart';
import '../../../app/routes/app_routes.dart';

class PaymentController extends GetxController {
  // Repositories
  final IPaymentRepository _paymentRepository;
  final INfcRepository _nfcRepository;
  final StorageService _storageService;
  final StripeTerminalService _stripeTerminalService;
  final NfcService _nfcService = Get.find<NfcService>(); // Add this

  // Constructor
  PaymentController(
    this._paymentRepository,
      this._nfcRepository,
    this._storageService,
      this._stripeTerminalService,
      );

  // Reactive variables
  final RxDouble amount = 0.0.obs;
  final RxString currency = PaymentConstants.defaultCurrency.obs;
  final RxString paymentStatus = PaymentConstants.paymentStatusPending.obs;
  final RxBool isProcessing = false.obs;
  final RxBool isNfcScanning = false.obs;
  final RxString nfcStatus = 'Ready'.obs;
  final Rx<PaymentEntity?> currentPayment = Rx<PaymentEntity?>(null);
  final Rx<CardEntity?> detectedCard = Rx<CardEntity?>(null);
  final RxString errorMessage = ''.obs;

  // NEW: Real card data for UI display
  final Rx<Map<String, dynamic>?> scannedRealCard = Rx<Map<String, dynamic>?>(null);
  final RxBool showRealCardDetails = false.obs;

  // Stream subscriptions
  late StreamSubscription _nfcCardSubscription;
  late StreamSubscription _nfcStatusSubscription;

  @override
  void onInit() {
    super.onInit();
    _initializePayment();
    _setupNfcListeners();
  }

  @override
  void onClose() {
    _nfcCardSubscription.cancel();
    _nfcStatusSubscription.cancel();
    super.onClose();
  }

  /// Initialize payment with arguments
  void _initializePayment() {
    final arguments = Get.arguments as Map<String, dynamic>?;
    if (arguments != null) {
      amount.value = arguments['amount'] ?? 0.0;
      currency.value = arguments['currency'] ?? PaymentConstants.defaultCurrency;
    }
  }

  /// Setup NFC listeners
  void _setupNfcListeners() {
    _nfcCardSubscription = _nfcRepository.nfcCardStream.listen(
      (card) {
        if (card != null) {
          detectedCard.value = card;
          _processDetectedCard(card);
        }
      },
      onError: (error) {
        errorMessage.value = 'NFC Error: ${error.toString()}';
        _stopNfcScanning();
      },
    );

    _nfcStatusSubscription = _nfcRepository.nfcStatusStream.listen(
      (status) {
        nfcStatus.value = status;
      },
    );
  }

  /// Start NFC scanning
  Future<void> startNfcScanning() async {
    try {
      isNfcScanning.value = true;
      nfcStatus.value = 'Scanning...';
      showRealCardDetails.value = false; // Reset real card display
      
      final isAvailable = await _nfcRepository.isNfcAvailable();
      if (!isAvailable) {
        throw Exception(AppStrings.nfcNotSupported);
      }

      final isEnabled = await _nfcRepository.isNfcEnabled();
      if (!isEnabled) {
        throw Exception(AppStrings.nfcNotEnabled);
      }

      await _nfcRepository.startNfcSession();
    } catch (e) {
      errorMessage.value = e.toString();
      isNfcScanning.value = false;
      nfcStatus.value = 'Error';
      Helpers.showErrorSnackBar(e.toString());
    }
  }

  /// Stop NFC scanning
  Future<void> _stopNfcScanning() async {
    try {
      await _nfcRepository.stopNfcSession();
      isNfcScanning.value = false;
      nfcStatus.value = 'Ready';
    } catch (e) {
      // Handle error silently
    }
  }

  /// Process detected NFC card
  Future<void> _processDetectedCard(CardEntity card) async {
    try {
      isProcessing.value = true;
      paymentStatus.value = PaymentConstants.paymentStatusProcessing;

      // Get real card data from NFC service
      final realCardData = _nfcService.realCardData.value;

      // Debugging: Check if real card data is available
      print('Real Card Data: $realCardData');

      if (realCardData != null) {
        // Use real card data for payment processing
        final payment = await _paymentRepository.processPayment(
          amount: amount.value,
          currency: currency.value,
          metadata: {
            'card_type': realCardData['cardType'] ?? card.cardType ?? 'unknown',
            'card_last4': realCardData['cardNumber']?.substring(realCardData['cardNumber'].length - 4) ?? '0000',
            'card_holder': realCardData['cardHolderName'] ?? 'Card Holder',
            'payment_method': 'nfc_real_card',
            'real_card_detected': 'true',
          },
        );

        currentPayment.value = payment;

        // Print details to terminal
        print('🎯 === REAL CARD DATA CAPTURED ===');
        print('💳 Card Number: ${realCardData['cardNumber']}');
        print('👤 Card Holder: ${realCardData['cardHolderName']}');
        print('📅 Expiry Date: ${realCardData['expiryDate']}');
        print('🏷️ Card Type: ${realCardData['cardType']}');
        print('🎯 ===============================');

        // Navigate to success page
        Get.offNamed(Routes.PAYMENT_SUCCESS, arguments: {
          'payment': payment,
          'card': card,
          'realCard': realCardData,
        });
      } else {
        throw Exception('No real card data detected');
      }
    } catch (e) {
      paymentStatus.value = PaymentConstants.paymentStatusFailed;
      errorMessage.value = e.toString();
      Get.offNamed(Routes.PAYMENT_ERROR, arguments: {
        'error': e.toString(),
        'amount': amount.value,
        'currency': currency.value,
      });
    } finally {
      isProcessing.value = false;
      await _stopNfcScanning();
    }
  }

  /// NEW: Update real card data from NFC service
  void _updateRealCardData() {
    try {
      final realCard = _nfcService.realCardData.value;
      if (realCard != null) {
        scannedRealCard.value = realCard;
        showRealCardDetails.value = true;

        // Print to terminal for debugging
        print('🎯 === REAL CARD DATA CAPTURED ===');
        print('💳 Card Number: ${realCard['cardNumber']}');
        print('👤 Card Holder: ${realCard['cardHolderName']}');
        print('📅 Expiry Date: ${realCard['expiryDate']}');
        print('🏷️ Card Type: ${realCard['cardType']}');
        print('🎯 ===============================');
      }
    } catch (e) {
      print('❌ Error updating real card data: $e');
    }
  }

  /// NEW: Process payment with real card data
  Future<PaymentEntity> _processPaymentWithRealCard(CardEntity card) async {
    try {
      print('🔄 Processing payment with real NFC card data...');
      
      // Get the real card data
      final realCardData = scannedRealCard.value!;
      
      // Create payment with real card metadata
      final payment = await _paymentRepository.processPayment(
        amount: amount.value,
        currency: currency.value,
        metadata: {
          'card_type': realCardData['cardType'] as String? ?? card.cardType ?? 'unknown',
          'card_last4': _extractLast4FromRealCard(realCardData),
          'card_holder': realCardData['cardHolderName'] as String? ?? 'Card Holder',
          'payment_method': 'nfc_real_card',
          'real_card_detected': 'true',
          'nfc_scan_time': realCardData['scanTime'] as String? ?? DateTime.now().toIso8601String(),
          'card_identifier': realCardData['cardIdentifier'] as String? ?? '',
        },
      );

      print('✅ Payment created with real card data');
      return payment;
    } catch (e) {
      print('❌ Error processing payment with real card: $e');
      rethrow;
    }
  }

  /// Extract last 4 digits from real card data
  String _extractLast4FromRealCard(Map<String, dynamic> realCardData) {
    final cardNumber = realCardData['cardNumber'] as String? ?? '';
    if (cardNumber.isEmpty) return '0000';
    
    // Remove spaces and asterisks
    final cleanNumber = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (cleanNumber.length >= 4) {
      return cleanNumber.substring(cleanNumber.length - 4);
    }
    
    return '0000';
  }

  /// Save payment to history
  Future<void> _savePaymentToHistory(PaymentEntity payment) async {
    try {
      final paymentData = {
        'id': payment.id,
        'amount': payment.amount,
        'currency': payment.currency,
        'status': payment.status,
        'created_at': payment.createdAt.toIso8601String(),
        'transaction_id': payment.transactionId,
        'card_last4': payment.cardLast4,
        'card_brand': payment.cardBrand,
        'real_card_detected': (scannedRealCard.value != null).toString(), // Track real card
      };

      await _storageService.addPaymentToHistory(paymentData);
    } catch (e) {
      // Handle error silently
    }
  }

  /// Cancel payment
  void cancelPayment() {
    _stopNfcScanning();
    isProcessing.value = false;
    paymentStatus.value = PaymentConstants.paymentStatusCancelled;
    Get.back();
  }

  /// Retry payment
  void retryPayment() {
    errorMessage.value = '';
    paymentStatus.value = PaymentConstants.paymentStatusPending;
    scannedRealCard.value = null; // Reset real card data
    showRealCardDetails.value = false;
    startNfcScanning();
  }

  /// Get formatted amount
  String get formattedAmount {
    return '\$${amount.value.toStringAsFixed(2)}';
  }

  /// Check if payment is successful
  bool get isPaymentSuccessful {
    return paymentStatus.value == PaymentConstants.paymentStatusSucceeded;
  }

  /// Check if payment failed
  bool get isPaymentFailed {
    return paymentStatus.value == PaymentConstants.paymentStatusFailed;
  }

  /// Check if payment is processing
  bool get isPaymentProcessing {
    return paymentStatus.value == PaymentConstants.paymentStatusProcessing;
  }

  /// Get payment status display name
  String get paymentStatusDisplayName {
    switch (paymentStatus.value) {
      case PaymentConstants.paymentStatusPending:
        return 'Pending';
      case PaymentConstants.paymentStatusProcessing:
        return 'Processing';
      case PaymentConstants.paymentStatusSucceeded:
        return 'Successful';
      case PaymentConstants.paymentStatusFailed:
        return 'Failed';
      case PaymentConstants.paymentStatusCancelled:
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }

  /// Get card display name
  String get cardDisplayName {
    final card = detectedCard.value;
    if (card != null && card.cardNumber.isNotEmpty) {
      final last4 = card.cardNumber.length >= 4
          ? card.cardNumber.substring(card.cardNumber.length - 4)
          : card.cardNumber;
      return '${card.cardTypeDisplayName} •••• $last4';
    }
    return 'No card detected';
  }

  /// NEW: Get real card display info for UI
  String get realCardDisplayInfo {
    final realCard = scannedRealCard.value;
    if (realCard != null) {
      final cardNumber = realCard['cardNumber'] as String? ?? '';
      final cardType = realCard['cardType'] as String? ?? 'Unknown';
      final last4 = cardNumber.length >= 4
          ? cardNumber.substring(cardNumber.length - 4)
          : '****';
      return '$cardType •••• $last4';
    }
    return 'Real card details not available';
  }

  /// NEW: Get detailed real card info
  Map<String, String> get realCardDetails {
    final realCard = scannedRealCard.value;
    if (realCard != null) {
      return {
        'Card Number': realCard['cardNumber'] as String? ?? 'Not Available',
        'Card Holder': realCard['cardHolderName'] as String? ?? 'Not Available',
        'Expiry Date': realCard['expiryDate'] as String? ?? 'Not Available',
        'Card Type': (realCard['cardType'] as String? ?? 'Unknown').toUpperCase(),
        'Scan Time': realCard['scanTime'] != null
            ? _formatScanTime(realCard['scanTime'] as String)
            : 'Just now',
      };
    }
    return {};
  }

  String _formatScanTime(String scanTime) {
    try {
      final dateTime = DateTime.parse(scanTime);
      return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Unknown';
    }
  }

  /// Reset payment state
  void resetPaymentState() {
    paymentStatus.value = PaymentConstants.paymentStatusPending;
    isProcessing.value = false;
    isNfcScanning.value = false;
    currentPayment.value = null;
    detectedCard.value = null;
    errorMessage.value = '';
    nfcStatus.value = 'Ready';
    scannedRealCard.value = null; // NEW: Reset real card data
    showRealCardDetails.value = false;
  }

  /// Navigate back to home
  void navigateToHome() {
    Get.offAllNamed(Routes.HOME);
  }

  /// Navigate to new payment
  void navigateToNewPayment() {
    resetPaymentState();
    Get.offAllNamed(Routes.HOME);
  }

  /// Initialize Stripe Terminal
  Future<void> initializeStripeTerminal() async {
    try {
      print('Initializing Stripe Terminal...');
      // The terminal is automatically initialized in the service constructor
      print('Stripe Terminal initialized');
    } catch (e) {
      print('Failed to initialize Stripe Terminal: $e');
    }
  }

  /// Discover Stripe Terminal readers
  Future<void> discoverReaders() async {
    try {
      print('Discovering Stripe Terminal readers...');
      await _stripeTerminalService.discoverReaders();
      print('Readers discovered: ${_stripeTerminalService.availableReaders.length}');
    } catch (e) {
      print('Failed to discover readers: $e');
    }
  }

  /// Connect to Stripe Terminal reader
  Future<void> connectToReader() async {
    try {
      if (_stripeTerminalService.availableReaders.isNotEmpty) {
        final reader = _stripeTerminalService.availableReaders.first;
        print('Connecting to reader: ${reader.label}');
        await _stripeTerminalService.connectReader(reader);
        print('Connected to reader successfully');
      } else {
        print('No readers available');
      }
    } catch (e) {
      print('Failed to connect to reader: $e');
    }
  }

  /// Process payment with Stripe Terminal
  Future<void> processPaymentWithTerminal() async {
    try {
      if (!_stripeTerminalService.isReadyForPayments()) {
        throw Exception('Stripe Terminal not ready');
      }

      isProcessing.value = true;
      paymentStatus.value = PaymentConstants.paymentStatusProcessing;

      print('Processing payment with Stripe Terminal...');

      // Convert amount to cents
      final amountInCents = (amount.value * 100).round();

      // Process payment with Stripe Terminal
      final paymentIntent = await _stripeTerminalService.processPayment(
        amount: amountInCents,
        currency: currency.value,
        metadata: {
          'payment_method': 'stripe_terminal',
          'card_type': detectedCard.value?.cardType ?? 'unknown',
          'real_card_detected': (scannedRealCard.value != null).toString(),
        },
      );

      // Create payment entity
      final payment = PaymentEntity(
        id: paymentIntent.id,
        amount: amount.value,
        currency: currency.value,
        status: PaymentConstants.paymentStatusSucceeded,
        createdAt: DateTime.now(),
        transactionId: paymentIntent.id,
        cardLast4: detectedCard.value?.cardNumber.substring(
          detectedCard.value!.cardNumber.length - 4,
        ) ?? '0000',
        cardBrand: detectedCard.value?.cardType ?? 'unknown',
      );

      currentPayment.value = payment;
      paymentStatus.value = PaymentConstants.paymentStatusSucceeded;
      isProcessing.value = false;

      print('Payment processed successfully with Stripe Terminal');

      // Navigate to success page with real card data
      Get.toNamed(
        Routes.PAYMENT_SUCCESS,
        arguments: {
          'payment': payment,
          'card': detectedCard.value,
          'realCard': scannedRealCard.value, // NEW: Pass real card data
        },
      );

    } catch (e) {
      print('Stripe Terminal payment failed: $e');
      paymentStatus.value = PaymentConstants.paymentStatusFailed;
      isProcessing.value = false;

      // Navigate to error page with real card data
      Get.toNamed(
        Routes.PAYMENT_ERROR,
        arguments: {
          'error': e.toString(),
          'amount': amount.value,
          'realCard': scannedRealCard.value, // NEW: Pass real card data
        },
      );
    }
  }

  /// Get Stripe Terminal connection status
  String getTerminalStatus() {
    return _stripeTerminalService.getConnectionStatus();
  }

  /// Check if Stripe Terminal is ready
  bool isTerminalReady() {
    return _stripeTerminalService.isReadyForPayments();
  }
}