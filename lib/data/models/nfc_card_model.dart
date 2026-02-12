import '../../domain/entities/card_entity.dart';

class NfcCardModel extends CardEntity {
  const NfcCardModel({
    required String id,
    required String cardNumber,
    required String cardHolderName,
    required String expiryDate,
    required String cardType,
    String? cvv,
    bool isDefault = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) : super(
          id: id,
          cardNumber: cardNumber,
          cardHolderName: cardHolderName,
          expiryDate: expiryDate,
          cardType: cardType,
          cvv: cvv,
          isDefault: isDefault,
          createdAt: createdAt,
          updatedAt: updatedAt,
        );

  factory NfcCardModel.fromJson(Map<String, dynamic> json) {
    return NfcCardModel(
      id: json['id'] as String,
      cardNumber: json['card_number'] as String,
      cardHolderName: json['card_holder_name'] as String,
      expiryDate: json['expiry_date'] as String,
      cardType: json['card_type'] as String,
      cvv: json['cvv'] as String?,
      isDefault: json['is_default'] as bool? ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'card_number': cardNumber,
      'card_holder_name': cardHolderName,
      'expiry_date': expiryDate,
      'card_type': cardType,
      'cvv': cvv,
      'is_default': isDefault,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  factory NfcCardModel.fromEntity(CardEntity entity) {
    return NfcCardModel(
      id: entity.id,
      cardNumber: entity.cardNumber,
      cardHolderName: entity.cardHolderName,
      expiryDate: entity.expiryDate,
      cardType: entity.cardType,
      cvv: entity.cvv,
      isDefault: entity.isDefault,
      createdAt: entity.createdAt,
      updatedAt: entity.updatedAt,
    );
  }

  NfcCardModel copyWith({
    String? id,
    String? cardNumber,
    String? cardHolderName,
    String? expiryDate,
    String? cardType,
    String? cvv,
    bool? isDefault,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NfcCardModel(
      id: id ?? this.id,
      cardNumber: cardNumber ?? this.cardNumber,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      expiryDate: expiryDate ?? this.expiryDate,
      cardType: cardType ?? this.cardType,
      cvv: cvv ?? this.cvv,
      isDefault: isDefault ?? this.isDefault,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  // Helper methods
  String get maskedCardNumber {
    if (cardNumber.length < 4) return cardNumber;
    final last4 = cardNumber.substring(cardNumber.length - 4);
    return '**** **** **** $last4';
  }

  String get formattedExpiryDate {
    if (expiryDate.length == 4) {
      return '${expiryDate.substring(0, 2)}/${expiryDate.substring(2)}';
    }
    return expiryDate;
  }

  bool get isExpired {
    try {
      final now = DateTime.now();
      final year = int.parse(expiryDate.substring(2));
      final month = int.parse(expiryDate.substring(0, 2));
      final expiry = DateTime(2000 + year, month);
      return now.isAfter(expiry);
    } catch (e) {
      return false;
    }
  }

  @override
  String toString() {
    return 'NfcCardModel(id: $id, cardType: $cardType, maskedNumber: $maskedCardNumber)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NfcCardModel &&
        other.id == id &&
        other.cardNumber == cardNumber &&
        other.cardType == cardType;
  }

  @override
  int get hashCode {
    return id.hashCode ^ cardNumber.hashCode ^ cardType.hashCode;
  }
}
