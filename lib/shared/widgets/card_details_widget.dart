import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/themes/colors.dart';

/// Reusable widget for displaying NFC card details
class CardDetailsWidget extends StatelessWidget {
  final Map<String, dynamic>? cardData;
  final String title;
  final bool showInfoNote;
  final VoidCallback? onTap;
  final bool isCompact;

  const CardDetailsWidget({
    super.key,
    required this.cardData,
    this.title = 'Card Details',
    this.showInfoNote = true,
    this.onTap,
    this.isCompact = false,
  });

  @override
  Widget build(BuildContext context) {
    if (cardData == null) {
      return const SizedBox.shrink();
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.all(isCompact ? 12 : 16),
        decoration: BoxDecoration(
          color: AppColors.success.withOpacity(0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppColors.success,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: AppColors.success.withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 12),
            _buildCardDetails(),
            if (showInfoNote) ...[
              const SizedBox(height: 12),
              _buildInfoNote(),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        Icon(
          Icons.nfc_rounded,
          color: AppColors.success,
          size: isCompact ? 20 : 24,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: Get.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
            color: AppColors.success,
            fontSize: isCompact ? 14 : 16,
          ),
        ),
        const Spacer(),
        if (onTap != null)
          Icon(
            Icons.arrow_forward_ios,
            color: AppColors.success,
            size: 16,
          ),
      ],
    );
  }

  Widget _buildCardDetails() {
    return Column(
      children: [
        _buildDetailRow('Card Type', _getCardTypeDisplay(cardData!['cardType'])),
        const SizedBox(height: 8),
        _buildDetailRow('Technology', _getTechnologyDisplay()),
        if (cardData!['securityLevel'] != null) ...[
          const SizedBox(height: 8),
          _buildDetailRow('Security Level', cardData!['securityLevel']),
        ],
        if (cardData!['cardIdentifier'] != null) ...[
          const SizedBox(height: 8),
          _buildDetailRow('Card ID', _formatCardIdentifier(cardData!['cardIdentifier'])),
        ],
        if (cardData!['identifier'] != null && cardData!['cardIdentifier'] == null) ...[
          const SizedBox(height: 8),
          _buildDetailRow('Identifier', _formatCardIdentifier(cardData!['identifier'])),
        ],
        if (cardData!['cardNumber'] != null) ...[
          const SizedBox(height: 8),
          _buildDetailRow('Card Number', cardData!['cardNumber']),
        ],
        if (cardData!['cardHolderName'] != null) ...[
          const SizedBox(height: 8),
          _buildDetailRow('Card Holder', cardData!['cardHolderName']),
        ],
        if (cardData!['expiryDate'] != null) ...[
          const SizedBox(height: 8),
          _buildDetailRow('Expiry Date', cardData!['expiryDate']),
        ],
        // Only show technical details in non-compact mode
        if (!isCompact) ...[
          if (cardData!['capabilities'] != null && (cardData!['capabilities'] as List).isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildDetailRow('Capabilities', _formatCapabilities(cardData!['capabilities'])),
          ],
          if (cardData!['atqa'] != null) ...[
            const SizedBox(height: 8),
            _buildDetailRow('ATQA', cardData!['atqa']),
          ],
          if (cardData!['sak'] != null) ...[
            const SizedBox(height: 8),
            _buildDetailRow('SAK', cardData!['sak']),
          ],
        ],
        const SizedBox(height: 8),
        _buildDetailRow('Scan Time', _formatScanTime()),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: isCompact ? 70 : 80,
          child: Text(
            label,
            style: Get.textTheme.bodySmall?.copyWith(
              color: AppColors.onSurface.withOpacity(0.7),
              fontWeight: FontWeight.w600,
              fontSize: isCompact ? 11 : 12,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value,
            style: Get.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
              fontSize: isCompact ? 12 : 13,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoNote() {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            Icons.info_outline_rounded,
            size: isCompact ? 14 : 16,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'This shows ACTUAL data from your physical NFC card',
              style: Get.textTheme.bodySmall?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w500,
                fontSize: isCompact ? 10 : 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Debug method to print all card data
  void _printCardData() {
    print('🎯 === CARD DETAILS DEBUG ===');
    cardData?.forEach((key, value) {
      print('$key: $value');
    });
    print('🎯 =========================');
  }

  String _getCardTypeDisplay(String? cardType) {
    if (cardType == null) return 'Unknown';
    
    switch (cardType.toLowerCase()) {
      case 'mifare_classic':
        return 'Mifare Classic';
      case 'mifare_ultralight':
        return 'Mifare Ultralight';
      case 'contactless_card':
        return 'Contactless Card';
      case 'felica_card':
        return 'FeliCa Card';
      case 'visa':
        return 'Visa';
      case 'mastercard':
        return 'Mastercard';
      case 'amex':
        return 'American Express';
      default:
        return cardType.replaceAll('_', ' ').split(' ').map((word) => 
          word.isNotEmpty ? word[0].toUpperCase() + word.substring(1) : ''
        ).join(' ');
    }
  }

  String _getTechnologyDisplay() {
    final technologies = cardData!['technologies'] as List<dynamic>?;
    if (technologies == null || technologies.isEmpty) {
      return 'Unknown';
    }
    
    return technologies.map((tech) => tech.toString().toUpperCase()).join(', ');
  }

  String _formatCardIdentifier(String identifier) {
    if (identifier.length <= 8) return identifier;
    return '${identifier.substring(0, 4)}...${identifier.substring(identifier.length - 4)}';
  }

  String _formatScanTime() {
    final scanTime = cardData!['scanTime'];
    if (scanTime == null) return 'Just now';
    
    try {
      final dateTime = DateTime.parse(scanTime);
      return '${dateTime.hour}:${dateTime.minute.toString().padLeft(2, '0')}:${dateTime.second.toString().padLeft(2, '0')}';
    } catch (e) {
      return 'Just now';
    }
  }

  String _formatCapabilities(dynamic capabilities) {
    if (capabilities is List) {
      return capabilities.join(', ');
    }
    return capabilities.toString();
  }
}
