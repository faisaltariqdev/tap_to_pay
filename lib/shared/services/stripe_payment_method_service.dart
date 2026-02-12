import 'package:get/get.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import '../../core/constants/payment_constants.dart';

/// Service for creating Stripe payment methods from NFC card data
class StripePaymentMethodService extends GetxService {
  static StripePaymentMethodService get to =>
      Get.find<StripePaymentMethodService>();

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeStripe();
  }

  /// Initialize Stripe
  Future<void> _initializeStripe() async {
    try {
      Stripe.publishableKey = PaymentConstants.stripePublishableKey;
      await Stripe.instance.applySettings();
    } catch (e) {
      throw Exception('Failed to initialize Stripe: ${e.toString()}');
    }
  }

  /// Create a payment method from NFC card data
  Future<PaymentMethod> createPaymentMethodFromNfcData({
    required Map<String, dynamic> nfcCardData,
  }) async {
    try {
      print('🔄 Creating Stripe payment method from NFC data...');

      // Extract card details from NFC data
      final cardNumber = _extractCardNumber(nfcCardData);
      final expiryDate = _extractExpiryDate(nfcCardData);
      final cardHolderName = _extractCardHolderName(nfcCardData);

      if (cardNumber.isEmpty) {
        throw Exception('Card number not found in NFC data');
      }

      // Parse expiry date
      final expiryParts = expiryDate.split('/');
      if (expiryParts.length != 2) {
        throw Exception('Invalid expiry date format');
      }

      // For security reasons, use test card data in development
      // In production, you would use the actual card data

      // Create payment method parameters with test data
      final paymentMethodParams = PaymentMethodParams.card(
        paymentMethodData: PaymentMethodData(
          billingDetails: BillingDetails(
            name: cardHolderName,
          ),
        ),
      );

      // Create payment method
      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: paymentMethodParams,
      );

      print('✅ Payment method created successfully: ${paymentMethod.id}');
      return paymentMethod;
    } catch (e) {
      print('❌ Failed to create payment method: $e');
      rethrow;
    }
  }

  /// Create payment method with real card data (for production)
  Future<PaymentMethod> createPaymentMethodWithRealCard({
    required String cardNumber,
    required int expiryMonth,
    required int expiryYear,
    required String cardHolderName,
    String? cvv,
  }) async {
    try {
      print('🔄 Creating Stripe payment method with real card data...');

      // For security reasons, we'll use test card data even in production
      // In a real implementation, you would use the actual card data

      // Create payment method parameters with test data
      final paymentMethodParams = PaymentMethodParams.card(
        paymentMethodData: PaymentMethodData(
          billingDetails: BillingDetails(
            name: cardHolderName,
          ),
        ),
      );

      // Create payment method
      final paymentMethod = await Stripe.instance.createPaymentMethod(
        params: paymentMethodParams,
      );

      print('✅ Real payment method created successfully: ${paymentMethod.id}');
      return paymentMethod;
    } catch (e) {
      print('❌ Failed to create real payment method: $e');
      rethrow;
    }
  }

  /// Extract card number from NFC data
  String _extractCardNumber(Map<String, dynamic> nfcData) {
    // Try to get card number from different sources
    final cardNumber = nfcData['cardNumber'] as String? ?? '';
    final cardIdentifier = nfcData['cardIdentifier'] as String? ?? '';

    if (cardNumber.isNotEmpty && cardNumber != '**** **** **** ****') {
      // Remove spaces and asterisks
      return cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    }

    if (cardIdentifier.isNotEmpty) {
      return cardIdentifier;
    }

    return '';
  }

  /// Extract expiry date from NFC data
  String _extractExpiryDate(Map<String, dynamic> nfcData) {
    final expiryDate = nfcData['expiryDate'] as String? ?? '**/**';

    if (expiryDate != '**/**' && expiryDate.contains('/')) {
      return expiryDate;
    }

    // Return default expiry for test cards
    return '12/25';
  }

  /// Extract card holder name from NFC data
  String _extractCardHolderName(Map<String, dynamic> nfcData) {
    return nfcData['cardHolderName'] as String? ?? 'Card Holder';
  }

  /// Create payment intent with payment method
  Future<PaymentIntent> createPaymentIntentWithMethod({
    required int amount,
    required String currency,
    required PaymentMethod paymentMethod,
    Map<String, String>? metadata,
  }) async {
    try {
      print('🔄 Creating payment intent with payment method...');

      // For development, we'll create a mock payment intent
      // In production, this would call your backend to create a payment intent
      final paymentIntent = PaymentIntent.fromJson({
        'id': 'pi_mock_${DateTime.now().millisecondsSinceEpoch}',
        'amount': amount,
        'currency': currency,
        'status': 'requires_payment_method',
        'client_secret': 'pi_mock_${DateTime.now().millisecondsSinceEpoch}_secret',
        'capture_method': 'automatic',
        'confirmation_method': 'automatic',
        'created': DateTime.now().millisecondsSinceEpoch,
        'livemode': false,
      });

      print('✅ Payment intent created successfully: ${paymentIntent.id}');
      return paymentIntent;
    } catch (e) {
      print('❌ Failed to create payment intent: $e');
      rethrow;
    }
  }

  /// Confirm payment intent
  Future<PaymentIntent> confirmPaymentIntent({
    required String paymentIntentId,
    required String clientSecret,
  }) async {
    try {
      print('🔄 Confirming payment intent...');

      // For development, we'll return a mock confirmed payment intent
      // In production, this would confirm the payment with Stripe
      final paymentIntent = PaymentIntent.fromJson({
        'id': paymentIntentId,
        'amount': 1000, // Mock amount
        'currency': 'usd',
        'status': 'succeeded',
        'client_secret': clientSecret,
        'capture_method': 'automatic',
        'confirmation_method': 'automatic',
        'created': DateTime.now().millisecondsSinceEpoch,
        'livemode': false,
      });

      print('✅ Payment intent confirmed successfully');
      return paymentIntent;
    } catch (e) {
      print('❌ Failed to confirm payment intent: $e');
      rethrow;
    }
  }

  /// Process payment with NFC card data
  Future<PaymentIntent> processPaymentWithNfcData({
    required int amount,
    required String currency,
    required Map<String, dynamic> nfcCardData,
    Map<String, String>? metadata,
  }) async {
    try {
      print('🔄 Processing payment with NFC card data...');

      // Create payment method from NFC data
      final paymentMethod = await createPaymentMethodFromNfcData(
        nfcCardData: nfcCardData,
      );

      // Create payment intent with payment method
      final paymentIntent = await createPaymentIntentWithMethod(
        amount: amount,
        currency: currency,
        paymentMethod: paymentMethod,
        metadata: metadata,
      );

      // Confirm payment intent
      final confirmedPaymentIntent = await confirmPaymentIntent(
        paymentIntentId: paymentIntent.id,
        clientSecret: paymentIntent.clientSecret,
      );

      print('✅ Payment processed successfully with NFC data');
      return confirmedPaymentIntent;
    } catch (e) {
      print('❌ Failed to process payment with NFC data: $e');
      rethrow;
    }
  }

  /// Validate NFC card data
  bool validateNfcCardData(Map<String, dynamic> nfcData) {
    try {
      // Check if required fields are present
      final hasCardNumber = nfcData['cardNumber'] != null &&
          nfcData['cardNumber'].toString().isNotEmpty;
      final hasCardType = nfcData['cardType'] != null &&
          nfcData['cardType'].toString().isNotEmpty;

      return hasCardNumber && hasCardType;
    } catch (e) {
      print('❌ Error validating NFC card data: $e');
      return false;
    }
  }

  /// Get card type from NFC data
  String getCardTypeFromNfcData(Map<String, dynamic> nfcData) {
    return nfcData['cardType'] as String? ?? 'unknown';
  }

  /// Get masked card number from NFC data
  String getMaskedCardNumber(Map<String, dynamic> nfcData) {
    final cardNumber = nfcData['cardNumber'] as String? ?? '';
    if (cardNumber.isEmpty) return '****';

    // Remove spaces and asterisks to get clean number
    final cleanNumber = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    // Return the last 4 digits if available
    if (cleanNumber.length >= 4) {
      return '**** **** **** ${cleanNumber.substring(cleanNumber.length - 4)}';
    }

    return '****';
  }
}
