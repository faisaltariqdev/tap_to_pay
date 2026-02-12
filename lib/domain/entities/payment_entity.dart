class PaymentEntity {
  final String id;
  final double amount;
  final String currency;
  final String status;
  final DateTime createdAt;
  final String? transactionId;
  final String? cardLast4;
  final String? cardBrand;
  final String? errorMessage;
  final Map<String, dynamic>? metadata;

  const PaymentEntity({
    required this.id,
    required this.amount,
    required this.currency,
    required this.status,
    required this.createdAt,
    this.transactionId,
    this.cardLast4,
    this.cardBrand,
    this.errorMessage,
    this.metadata,
  });

  String get formattedAmount {
    return '\$${amount.toStringAsFixed(2)}';
  }

  bool get isSuccessful {
    return status.toLowerCase() == 'succeeded';
  }

  bool get isFailed {
    return status.toLowerCase() == 'failed';
  }

  bool get isPending {
    return status.toLowerCase() == 'pending';
  }

  bool get isProcessing {
    return status.toLowerCase() == 'processing';
  }

  String get statusDisplayName {
    switch (status.toLowerCase()) {
      case 'succeeded':
        return 'Successful';
      case 'failed':
        return 'Failed';
      case 'pending':
        return 'Pending';
      case 'processing':
        return 'Processing';
      case 'cancelled':
        return 'Cancelled';
      default:
        return status.capitalize();
    }
  }

  @override
  String toString() {
    return 'PaymentEntity(id: $id, amount: $amount, currency: $currency, status: $status)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentEntity &&
        other.id == id &&
        other.amount == amount &&
        other.currency == currency &&
        other.status == status;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        amount.hashCode ^
        currency.hashCode ^
        status.hashCode;
  }
}

extension StringCapitalize on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
}
