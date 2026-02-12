import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/themes/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/payment_constants.dart';

class PaymentStatus extends StatelessWidget {
  final String status;
  final String? statusMessage;
  final IconData? icon;
  final Color? color;

  const PaymentStatus({
    super.key,
    required this.status,
    this.statusMessage,
    this.icon,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
        border: Border.all(
          color: _getStatusColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          // Status Icon
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: _getStatusColor(),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getStatusIcon(),
              size: 20,
              color: Colors.white,
            ),
          ),
          
          const SizedBox(width: AppConstants.defaultPadding),
          
          // Status Text
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getStatusText(),
                  style: Get.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(),
                  ),
                ),
                
                if (statusMessage != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    statusMessage!,
                    style: Get.textTheme.bodySmall?.copyWith(
                      color: AppColors.onSurface.withOpacity(0.7),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    if (color != null) return color!;
    
    switch (status) {
      case PaymentConstants.paymentStatusPending:
        return AppColors.warning;
      case PaymentConstants.paymentStatusProcessing:
        return AppColors.paymentProcessing;
      case PaymentConstants.paymentStatusSucceeded:
        return AppColors.success;
      case PaymentConstants.paymentStatusFailed:
        return AppColors.error;
      case PaymentConstants.paymentStatusCancelled:
        return AppColors.onSurface.withOpacity(0.5);
      default:
        return AppColors.primary;
    }
  }

  IconData _getStatusIcon() {
    if (icon != null) return icon!;
    
    switch (status) {
      case PaymentConstants.paymentStatusPending:
        return Icons.schedule;
      case PaymentConstants.paymentStatusProcessing:
        return Icons.hourglass_empty;
      case PaymentConstants.paymentStatusSucceeded:
        return Icons.check_circle;
      case PaymentConstants.paymentStatusFailed:
        return Icons.error;
      case PaymentConstants.paymentStatusCancelled:
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getStatusText() {
    switch (status) {
      case PaymentConstants.paymentStatusPending:
        return 'Payment Pending';
      case PaymentConstants.paymentStatusProcessing:
        return 'Processing Payment';
      case PaymentConstants.paymentStatusSucceeded:
        return 'Payment Successful';
      case PaymentConstants.paymentStatusFailed:
        return 'Payment Failed';
      case PaymentConstants.paymentStatusCancelled:
        return 'Payment Cancelled';
      default:
        return 'Unknown Status';
    }
  }
}

// Compact version for smaller spaces
class CompactPaymentStatus extends StatelessWidget {
  final String status;
  final String? statusMessage;

  const CompactPaymentStatus({
    super.key,
    required this.status,
    this.statusMessage,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppConstants.smallPadding,
        vertical: 4,
      ),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor().withOpacity(0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            _getStatusIcon(),
            size: 16,
            color: _getStatusColor(),
          ),
          
          const SizedBox(width: 4),
          
          Text(
            _getStatusText(),
            style: Get.textTheme.bodySmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: _getStatusColor(),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor() {
    switch (status) {
      case PaymentConstants.paymentStatusPending:
        return AppColors.warning;
      case PaymentConstants.paymentStatusProcessing:
        return AppColors.paymentProcessing;
      case PaymentConstants.paymentStatusSucceeded:
        return AppColors.success;
      case PaymentConstants.paymentStatusFailed:
        return AppColors.error;
      case PaymentConstants.paymentStatusCancelled:
        return AppColors.onSurface.withOpacity(0.5);
      default:
        return AppColors.primary;
    }
  }

  IconData _getStatusIcon() {
    switch (status) {
      case PaymentConstants.paymentStatusPending:
        return Icons.schedule;
      case PaymentConstants.paymentStatusProcessing:
        return Icons.hourglass_empty;
      case PaymentConstants.paymentStatusSucceeded:
        return Icons.check_circle;
      case PaymentConstants.paymentStatusFailed:
        return Icons.error;
      case PaymentConstants.paymentStatusCancelled:
        return Icons.cancel;
      default:
        return Icons.info;
    }
  }

  String _getStatusText() {
    switch (status) {
      case PaymentConstants.paymentStatusPending:
        return 'Pending';
      case PaymentConstants.paymentStatusProcessing:
        return 'Processing';
      case PaymentConstants.paymentStatusSucceeded:
        return 'Success';
      case PaymentConstants.paymentStatusFailed:
        return 'Failed';
      case PaymentConstants.paymentStatusCancelled:
        return 'Cancelled';
      default:
        return 'Unknown';
    }
  }
}
