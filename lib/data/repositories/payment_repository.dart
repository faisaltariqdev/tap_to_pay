import 'package:get/get.dart';
import '../../domain/entities/payment_entity.dart';
import '../../domain/repositories/ipayment_repository.dart';
import '../models/payment_model.dart';
import '../datasources/stripe_remote_datasource.dart';
import '../../core/constants/payment_constants.dart';

class PaymentRepository implements IPaymentRepository {
  final StripeRemoteDatasource _stripeDatasource;

  PaymentRepository(this._stripeDatasource);

  @override
  Future<PaymentEntity> processPayment({
    required double amount,
    required String currency,
    String? cardToken,
    Map<String, dynamic>? metadata,
  }) async {
    try {
      // Validate amount
      if (amount <= 0) {
        throw Exception('Invalid amount');
      }

      // Convert amount to cents for Stripe
      final amountInCents = (amount * PaymentConstants.currencyMultiplier).round();

      // Check if this is a real card payment
      final isRealCard = metadata?['real_card_detected'] == 'true';
      
      Map<String, dynamic> paymentIntent;
      
      if (isRealCard) {
        // Create payment intent with real card data
        final nfcCardData = {
          'cardType': metadata?['card_type'] ?? 'unknown',
          'cardNumber': '**** **** **** ${metadata?['card_last4'] ?? '0000'}',
          'cardHolderName': metadata?['card_holder'] ?? 'Card Holder',
          'expiryDate': '**/**',
        };
        
        paymentIntent = await _stripeDatasource.createPaymentIntentWithRealCard(
          amount: amountInCents,
          currency: currency,
          nfcCardData: nfcCardData,
          metadata: metadata,
        );
      } else {
        // Create regular payment intent
        paymentIntent = await _stripeDatasource.createPaymentIntent(
          amount: amountInCents,
          currency: currency,
          metadata: metadata,
        );
      }

      // Process payment if card token is provided
      if (cardToken != null) {
        final confirmedPayment = await _stripeDatasource.confirmPayment(
          paymentIntentId: paymentIntent['id'],
          cardToken: cardToken,
        );

        return PaymentModel.fromJson(confirmedPayment);
      }

      // Return payment intent for client-side confirmation
      return PaymentModel.fromJson(paymentIntent);
    } catch (e) {
      throw Exception('Payment processing failed: ${e.toString()}');
    }
  }

  @override
  Future<PaymentEntity> confirmPayment({
    required String paymentIntentId,
    required String cardToken,
  }) async {
    try {
      final result = await _stripeDatasource.confirmPayment(
        paymentIntentId: paymentIntentId,
        cardToken: cardToken,
      );

      return PaymentModel.fromJson(result);
    } catch (e) {
      throw Exception('Payment confirmation failed: ${e.toString()}');
    }
  }

  @override
  Future<PaymentEntity> getPaymentStatus(String paymentId) async {
    try {
      final result = await _stripeDatasource.getPaymentIntent(paymentId);
      return PaymentModel.fromJson(result);
    } catch (e) {
      throw Exception('Failed to get payment status: ${e.toString()}');
    }
  }

  @override
  Future<List<PaymentEntity>> getPaymentHistory({
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final result = await _stripeDatasource.getPaymentHistory(
        limit: limit,
        offset: offset,
      );

      return result
          .map((payment) => PaymentModel.fromJson(payment))
          .toList();
    } catch (e) {
      throw Exception('Failed to get payment history: ${e.toString()}');
    }
  }

  @override
  Future<PaymentEntity> refundPayment({
    required String paymentId,
    double? amount,
    String? reason,
  }) async {
    try {
      final refundAmount = amount != null
          ? (amount * PaymentConstants.currencyMultiplier).round()
          : null;

      final result = await _stripeDatasource.createRefund(
        paymentId: paymentId,
        amount: refundAmount,
        reason: reason,
      );

      return PaymentModel.fromJson(result);
    } catch (e) {
      throw Exception('Refund failed: ${e.toString()}');
    }
  }

  @override
  Future<String> createCardToken({
    required String cardNumber,
    required String expiryMonth,
    required String expiryYear,
    required String cvv,
    String? cardholderName,
  }) async {
    try {
      return await _stripeDatasource.createCardToken(
        cardNumber: cardNumber,
        expiryMonth: expiryMonth,
        expiryYear: expiryYear,
        cvv: cvv,
        cardholderName: cardholderName,
      );
    } catch (e) {
      throw Exception('Card token creation failed: ${e.toString()}');
    }
  }
}
