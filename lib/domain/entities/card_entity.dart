class CardEntity {
  final String id;
  final String cardNumber;
  final String cardHolderName;
  final String expiryDate;
  final String cardType;
  final String? cvv;
  final bool isDefault;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const CardEntity({
    required this.id,
    required this.cardNumber,
    required this.cardHolderName,
    required this.expiryDate,
    required this.cardType,
    this.cvv,
    this.isDefault = false,
    this.createdAt,
    this.updatedAt,
  });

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

  String get cardTypeDisplayName {
    switch (cardType.toLowerCase()) {
      case 'visa':
        return 'Visa';
      case 'mastercard':
        return 'Mastercard';
      case 'amex':
        return 'American Express';
      case 'discover':
        return 'Discover';
      default:
        return cardType.capitalize();
    }
  }

  String get cardBrandIcon {
    switch (cardType.toLowerCase()) {
      case 'visa':
        return '💳';
      case 'mastercard':
        return '💳';
      case 'amex':
        return '💳';
      case 'discover':
        return '💳';
      default:
        return '💳';
    }
  }

  @override
  String toString() {
    return 'CardEntity(id: $id, cardType: $cardType, maskedNumber: $maskedCardNumber)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is CardEntity &&
        other.id == id &&
        other.cardNumber == cardNumber &&
        other.cardType == cardType;
  }

  @override
  int get hashCode {
    return id.hashCode ^ cardNumber.hashCode ^ cardType.hashCode;
  }
}

extension StringCapitalize on String {
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
}
