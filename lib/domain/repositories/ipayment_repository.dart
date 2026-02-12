import '../entities/payment_entity.dart';

abstract class IPaymentRepository {
  /// Process a payment with the given amount and currency
  /// Returns a PaymentEntity with the payment details
  Future<PaymentEntity> processPayment({
    required double amount,
    required String currency,
    String? cardToken,
    Map<String, dynamic>? metadata,
  });

  /// Confirm a payment intent with a card token
  /// Returns a PaymentEntity with the confirmed payment details
  Future<PaymentEntity> confirmPayment({
    required String paymentIntentId,
    required String cardToken,
  });

  /// Get the status of a payment by its ID
  /// Returns a PaymentEntity with the current status
  Future<PaymentEntity> getPaymentStatus(String paymentId);

  /// Get payment history with pagination
  /// Returns a list of PaymentEntity objects
  Future<List<PaymentEntity>> getPaymentHistory({
    int limit = 20,
    int offset = 0,
  });

  /// Refund a payment
  /// Returns a PaymentEntity with the refund details
  Future<PaymentEntity> refundPayment({
    required String paymentId,
    double? amount,
    String? reason,
  });

  /// Create a card token for payment processing
  /// Returns a string token that can be used for payments
  Future<String> createCardToken({
    required String cardNumber,
    required String expiryMonth,
    required String expiryYear,
    required String cvv,
    String? cardholderName,
  });
}
