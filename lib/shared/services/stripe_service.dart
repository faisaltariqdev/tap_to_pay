import 'package:get/get.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import '../../core/constants/payment_constants.dart';

class StripeService extends GetxService {
  static StripeService get to => Get.find<StripeService>();

  @override
  Future<void> onInit() async {
    super.onInit();
    await initializeStripe();
  }

  /// Initialize Stripe with publishable key
  Future<void> initializeStripe() async {
    try {
      Stripe.publishableKey = PaymentConstants.stripePublishableKey;
      await Stripe.instance.applySettings();
    } catch (e) {
      throw Exception('Failed to initialize Stripe: ${e.toString()}');
    }
  }

  /// Create a payment intent
  Future<Map<String, dynamic>> createPaymentIntent({
    required int amount,
    required String currency,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // In a real implementation, this would call your backend API
      // For now, we'll return a mock payment intent
      return {
        'id': 'pi_mock_${DateTime.now().millisecondsSinceEpoch}',
        'client_secret': 'pi_mock_secret_${DateTime.now().millisecondsSinceEpoch}',
        'amount': amount,
        'currency': currency,
        'status': 'requires_payment_method',
      };
    } catch (e) {
      throw Exception('Failed to create payment intent: ${e.toString()}');
    }
  }

  /// Confirm a payment intent
  Future<PaymentIntent> confirmPayment({
    required String paymentIntentId,
    String? clientSecret,
  }) async {
    try {
      // In a real implementation, this would confirm the payment
      // For now, we'll return a mock successful payment intent
      return PaymentIntent.fromJson({
        'id': paymentIntentId,
        'amount': 1000,
        'currency': 'usd',
        'status': 'succeeded',
        'client_secret': 'pi_mock_secret_${DateTime.now().millisecondsSinceEpoch}',
      });
    } catch (e) {
      throw Exception('Failed to confirm payment: ${e.toString()}');
    }
  }

  /// Create a payment method
  Future<PaymentMethod> createPaymentMethod({
    required String cardNumber,
    required String expiryMonth,
    required String expiryYear,
    required String cvv,
    String? cardholderName,
  }) async {
    try {
      // In a real implementation, this would create a payment method
      // For now, we'll return a mock payment method using fromJson
      return PaymentMethod.fromJson({
        'id': 'pm_mock_${DateTime.now().millisecondsSinceEpoch}',
        'type': 'card',
        'livemode': false,
        'created': DateTime.now().millisecondsSinceEpoch,
      });
    } catch (e) {
      throw Exception('Failed to create payment method: ${e.toString()}');
    }
  }

  /// Retrieve a payment intent
  Future<PaymentIntent> getPaymentIntent(String paymentIntentId) async {
    try {
      // In a real implementation, this would retrieve the payment intent
      // For now, we'll return a mock payment intent
      return PaymentIntent.fromJson({
        'id': paymentIntentId,
        'amount': 10,
        'currency': 'usd',
        'status': 'succeeded',
        'client_secret': 'pi_mock_secret_${DateTime.now().millisecondsSinceEpoch}',
      });
    } catch (e) {
      throw Exception('Failed to retrieve payment intent: ${e.toString()}');
    }
  }

  /// Handle payment errors
  String getPaymentErrorMessage(StripeException error) {
    switch (error.error.code) {
      case FailureCode.Canceled:
        return 'Payment was cancelled';
      case FailureCode.Failed:
        return 'Payment failed';
      case FailureCode.Timeout:
        return 'Payment timed out';
      default:
        return error.error.message ?? 'Payment error occurred';
    }
  }

  /// Validate card number
  bool isValidCardNumber(String cardNumber) {
    // Remove spaces and non-digits
    final cleaned = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    // Check if it's a valid length (13-19 digits)
    if (cleaned.length < 13 || cleaned.length > 19) {
      return false;
    }

    // Luhn algorithm validation
    int sum = 0;
    bool alternate = false;
    
    for (int i = cleaned.length - 1; i >= 0; i--) {
      int digit = int.parse(cleaned[i]);
      
      if (alternate) {
        digit *= 2;
        if (digit > 9) {
          digit = (digit % 10) + 1;
        }
      }
      
      sum += digit;
      alternate = !alternate;
    }
    
    return sum % 10 == 0;
  }

  /// Validate expiry date
  bool isValidExpiryDate(String month, String year) {
    try {
      final now = DateTime.now();
      final expiryMonth = int.parse(month);
      final expiryYear = int.parse(year) + 2000;
      
      if (expiryMonth < 1 || expiryMonth > 12) {
        return false;
      }
      
      final expiryDate = DateTime(expiryYear, expiryMonth + 1, 0);
      return expiryDate.isAfter(now);
    } catch (e) {
      return false;
    }
  }

  /// Validate CVV
  bool isValidCvv(String cvv, String cardType) {
    if (cvv.isEmpty) return false;
    
    // American Express uses 4-digit CVV, others use 3-digit
    if (cardType.toLowerCase() == 'amex') {
      return cvv.length == 4 && RegExp(r'^\d{4}$').hasMatch(cvv);
    } else {
      return cvv.length == 3 && RegExp(r'^\d{3}$').hasMatch(cvv);
    }
  }

  /// Determine card type from number
  String getCardType(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    if (RegExp(r'^4').hasMatch(cleaned)) {
      return PaymentConstants.visaCard;
    } else if (RegExp(r'^5[1-5]').hasMatch(cleaned)) {
      return PaymentConstants.mastercard;
    } else if (RegExp(r'^3[47]').hasMatch(cleaned)) {
      return PaymentConstants.amexCard;
    } else if (RegExp(r'^6(?:011|5)').hasMatch(cleaned)) {
      return PaymentConstants.discoverCard;
    } else {
      return PaymentConstants.unknownCard;
    }
  }

  /// Format card number with spaces
  String formatCardNumber(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    final buffer = StringBuffer();
    
    for (int i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 4 == 0) {
        buffer.write(' ');
      }
      buffer.write(cleaned[i]);
    }
    
    return buffer.toString();
  }

  /// Mask card number
  String maskCardNumber(String cardNumber) {
    final cleaned = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    if (cleaned.length < 4) return cardNumber;
    
    final last4 = cleaned.substring(cleaned.length - 4);
    final masked = '*' * (cleaned.length - 4);
    
    return '$masked$last4';
  }
}
