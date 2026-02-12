import '../../domain/entities/payment_entity.dart';

class PaymentModel extends PaymentEntity {
  const PaymentModel({
    required String id,
    required double amount,
    required String currency,
    required String status,
    required DateTime createdAt,
    String? transactionId,
    String? cardLast4,
    String? cardBrand,
    String? errorMessage,
    Map<String, dynamic>? metadata,
  }) : super(
          id: id,
          amount: amount,
          currency: currency,
          status: status,
          createdAt: createdAt,
          transactionId: transactionId,
          cardLast4: cardLast4,
          cardBrand: cardBrand,
          errorMessage: errorMessage,
          metadata: metadata,
        );

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: json['id'] as String? ?? 'unknown',
      amount: (json['amount'] as num?)?.toDouble() ?? 0.0,
      currency: json['currency'] as String? ?? 'usd',
      status: json['status'] as String? ?? 'unknown',
      createdAt: json['created'] != null 
          ? DateTime.fromMillisecondsSinceEpoch(json['created'] as int)
          : json['created_at'] != null
              ? DateTime.parse(json['created_at'] as String)
              : DateTime.now(),
      transactionId: json['transaction_id'] as String?,
      cardLast4: json['card_last4'] as String?,
      cardBrand: json['card_brand'] as String?,
      errorMessage: json['error_message'] as String?,
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'amount': amount,
      'currency': currency,
      'status': status,
      'created_at': createdAt.toIso8601String(),
      'transaction_id': transactionId,
      'card_last4': cardLast4,
      'card_brand': cardBrand,
      'error_message': errorMessage,
      'metadata': metadata,
    };
  }

  factory PaymentModel.fromEntity(PaymentEntity entity) {
    return PaymentModel(
      id: entity.id,
      amount: entity.amount,
      currency: entity.currency,
      status: entity.status,
      createdAt: entity.createdAt,
      transactionId: entity.transactionId,
      cardLast4: entity.cardLast4,
      cardBrand: entity.cardBrand,
      errorMessage: entity.errorMessage,
      metadata: entity.metadata,
    );
  }

  PaymentModel copyWith({
    String? id,
    double? amount,
    String? currency,
    String? status,
    DateTime? createdAt,
    String? transactionId,
    String? cardLast4,
    String? cardBrand,
    String? errorMessage,
    Map<String, dynamic>? metadata,
  }) {
    return PaymentModel(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      transactionId: transactionId ?? this.transactionId,
      cardLast4: cardLast4 ?? this.cardLast4,
      cardBrand: cardBrand ?? this.cardBrand,
      errorMessage: errorMessage ?? this.errorMessage,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  String toString() {
    return 'PaymentModel(id: $id, amount: $amount, currency: $currency, status: $status, createdAt: $createdAt)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is PaymentModel &&
        other.id == id &&
        other.amount == amount &&
        other.currency == currency &&
        other.status == status &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode {
    return id.hashCode ^
        amount.hashCode ^
        currency.hashCode ^
        status.hashCode ^
        createdAt.hashCode;
  }
}
