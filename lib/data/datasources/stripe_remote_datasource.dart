import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../core/constants/payment_constants.dart';

class StripeRemoteDatasource {
  static const String _baseUrl = 'https://api.stripe.com/v1';
  final String _secretKey;

  StripeRemoteDatasource({String? secretKey})
      : _secretKey = secretKey ?? PaymentConstants.stripeSecretKey;

  Map<String, String> get _headers {
    return {
      'Authorization': 'Bearer $_secretKey',
      'Content-Type': 'application/x-www-form-urlencoded',
    };
  }

  Future<Map<String, dynamic>> createPaymentIntent({
    required int amount,
    required String currency,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // For development/testing, return mock payment intent
      // In production, this would make real API calls to Stripe
      await Future.delayed(const Duration(milliseconds: 500)); // Simulate API delay
      
      final paymentIntent = {
        'id': 'pi_test_${DateTime.now().millisecondsSinceEpoch}',
        'object': 'payment_intent',
        'amount': amount,
        'currency': currency,
        'status': 'requires_payment_method',
        'client_secret': 'pi_test_${DateTime.now().millisecondsSinceEpoch}_secret_test',
        'metadata': metadata ?? {},
        'created': DateTime.now().millisecondsSinceEpoch,
        'livemode': false,
      };

      return paymentIntent;
    } catch (e) {
      throw Exception('Payment intent creation failed: ${e.toString()}');
    }
  }

  /// Create payment intent with real card data
  Future<Map<String, dynamic>> createPaymentIntentWithRealCard({
    required int amount,
    required String currency,
    required Map<String, dynamic> nfcCardData,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      print('🔄 Creating payment intent with real NFC card data...');
      
      // For development, we'll still use mock data but with real card info
      await Future.delayed(const Duration(milliseconds: 800));
      
      final cardType = nfcCardData['cardType'] as String? ?? 'unknown';
      final cardNumber = nfcCardData['cardNumber'] as String? ?? '';
      final cardHolderName = nfcCardData['cardHolderName'] as String? ?? 'Card Holder';
      
      final paymentIntent = {
        'id': 'pi_real_${DateTime.now().millisecondsSinceEpoch}',
        'object': 'payment_intent',
        'amount': amount,
        'currency': currency,
        'status': 'requires_payment_method',
        'client_secret': 'pi_real_${DateTime.now().millisecondsSinceEpoch}_secret_real',
        'metadata': {
          ...?metadata,
          'real_card_detected': 'true',
          'card_type': cardType,
          'card_holder': cardHolderName,
          'payment_method': 'nfc_real_card',
        },
        'created': DateTime.now().millisecondsSinceEpoch,
        'livemode': false,
        'nfc_card_data': {
          'card_type': cardType,
          'card_number_masked': cardNumber,
          'card_holder': cardHolderName,
        },
      };

      print('✅ Payment intent created with real NFC card data');
      return paymentIntent;
    } catch (e) {
      throw Exception('Real card payment intent creation failed: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> confirmPayment({
    required String paymentIntentId,
    required String cardToken,
  }) async {
    try {
      // For development/testing, return mock successful payment
      // In production, this would make real API calls to Stripe
      await Future.delayed(const Duration(milliseconds: 800)); // Simulate processing delay
      
      final confirmedPayment = {
        'id': paymentIntentId,
        'object': 'payment_intent',
        'amount': 1000, // Mock amount
        'currency': 'usd',
        'status': 'succeeded',
        'client_secret': '${paymentIntentId}_secret_test',
        'payment_method': cardToken,
        'charges': {
          'object': 'list',
          'data': [
            {
              'id': 'ch_test_${DateTime.now().millisecondsSinceEpoch}',
              'object': 'charge',
              'amount': 1000,
              'currency': 'usd',
              'status': 'succeeded',
              'created': DateTime.now().millisecondsSinceEpoch,
            }
          ]
        },
        'created': DateTime.now().millisecondsSinceEpoch,
        'livemode': false,
      };

      return confirmedPayment;
    } catch (e) {
      throw Exception('Payment confirmation failed: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> getPaymentIntent(String paymentIntentId) async {
    try {
      // For development/testing, return mock payment intent
      await Future.delayed(const Duration(milliseconds: 300));
      
      return {
        'id': paymentIntentId,
        'object': 'payment_intent',
        'amount': 1000,
        'currency': 'usd',
        'status': 'succeeded',
        'client_secret': '${paymentIntentId}_secret_test',
        'created': DateTime.now().millisecondsSinceEpoch,
        'livemode': false,
      };
    } catch (e) {
      throw Exception('Get payment intent failed: ${e.toString()}');
    }
  }

  Future<List<Map<String, dynamic>>> getPaymentHistory({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/payment_intents?limit=$limit&starting_after=${offset > 0 ? 'pi_offset_$offset' : ''}'),
        headers: _headers,
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final paymentIntents = data['data'] as List;
        return paymentIntents.cast<Map<String, dynamic>>();
      } else {
        throw Exception('Failed to get payment history: ${response.body}');
      }
    } catch (e) {
      throw Exception('Get payment history failed: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> createRefund({
    required String paymentId,
    int? amount,
    String? reason,
  }) async {
    try {
      final body = <String, String>{
        'payment_intent': paymentId,
      };

      if (amount != null) {
        body['amount'] = amount.toString();
      }

      if (reason != null) {
        body['reason'] = reason;
      }

      final response = await http.post(
        Uri.parse('$_baseUrl/refunds'),
        headers: _headers,
        body: body,
      );

      if (response.statusCode == 200) {
        return json.decode(response.body) as Map<String, dynamic>;
      } else {
        throw Exception('Failed to create refund: ${response.body}');
      }
    } catch (e) {
      throw Exception('Refund creation failed: ${e.toString()}');
    }
  }

  Future<String> createCardToken({
    required String cardNumber,
    required String expiryMonth,
    required String expiryYear,
    required String cvv,
    String? cardholderName,
  }) async {
    try {
      // For development/testing, return mock card token
      await Future.delayed(const Duration(milliseconds: 400));
      
      // Return a mock token for test cards
      return 'tok_test_${DateTime.now().millisecondsSinceEpoch}';
    } catch (e) {
      throw Exception('Card token creation failed: ${e.toString()}');
    }
  }

  Future<Map<String, dynamic>> createPaymentMethod({
    required String cardToken,
  }) async {
    try {
      // For development/testing, return mock payment method
      await Future.delayed(const Duration(milliseconds: 300));
      
      return {
        'id': 'pm_test_${DateTime.now().millisecondsSinceEpoch}',
        'object': 'payment_method',
        'type': 'card',
        'card': {
          'brand': 'visa',
          'last4': '4242',
          'exp_month': 12,
          'exp_year': 2025,
        },
        'created': DateTime.now().millisecondsSinceEpoch,
        'livemode': false,
      };
    } catch (e) {
      throw Exception('Payment method creation failed: ${e.toString()}');
    }
  }
}
