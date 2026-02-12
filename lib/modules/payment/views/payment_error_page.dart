import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/themes/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/values/strings.dart';
import '../../../shared/widgets/card_details_widget.dart';
import '../controllers/payment_controller.dart';

class PaymentErrorPage extends GetView<PaymentController> {
  const PaymentErrorPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get error details from arguments
    final arguments = Get.arguments as Map<String, dynamic>?;
    final String error = arguments?['error'] ?? 'Unknown error';
    final double amount = arguments?['amount'] ?? 0.0;
    final String currency = arguments?['currency'] ?? 'USD';
    final Map<String, dynamic>? realCard = arguments?['realCard'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.defaultPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Error Animation/Icon
                _buildErrorHeader(),

                const SizedBox(height: 24),

                // Error Details
                _buildErrorDetails(error, amount, currency),

                // Real Card Details (if available)
                if (realCard != null) ...[
                  const SizedBox(height: 24),
                  _buildRealCardDetails(realCard),
                ],

                const SizedBox(height: 32),

                // Action Buttons
                _buildActionButtons(),

                const SizedBox(height: 16),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorHeader() {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.error.withOpacity(0.1),
            AppColors.error.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Error Icon
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: AppColors.error,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.error.withOpacity(0.3),
                  blurRadius: 15,
                  offset: const Offset(0, 5),
                ),
              ],
            ),
            child: const Icon(
              Icons.error_outline_rounded,
              size: 30,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 24),

          // Error Title
          Text(
            AppStrings.errorTitle,
            style: Get.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.error,
              fontSize: 24,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 12),

          // Error Message
          Text(
            AppStrings.paymentNotCompleted,
            style: Get.textTheme.bodyLarge?.copyWith(
              color: AppColors.onSurface.withOpacity(0.7),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildErrorDetails(String error, double amount, String currency) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
        border: Border.all(
          color: AppColors.error.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.info_outline_rounded,
                  size: 20,
                  color: AppColors.error,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Transaction Details',
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          // Amount
          _buildDetailRow(
            icon: Icons.attach_money_rounded,
            label: AppStrings.amountPaid,
            value: '\$${amount.toStringAsFixed(2)} $currency',
            valueColor: AppColors.onSurface,
          ),

          const SizedBox(height: 16),

          // Error Reason
          _buildDetailRow(
            icon: Icons.error_outline_rounded,
            label: AppStrings.errorReason,
            value: _getErrorMessage(error),
            valueColor: AppColors.error,
          ),

          const SizedBox(height: 16),

          // Timestamp
          _buildDetailRow(
            icon: Icons.access_time_rounded,
            label: 'Time',
            value: DateTime.now().formatDateTime(),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: (valueColor == AppColors.error
                ? AppColors.error
                : AppColors.primary).withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 18,
            color: valueColor == AppColors.error
                ? AppColors.error
                : AppColors.primary,
          ),
        ),

        const SizedBox(width: 12),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Get.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurface.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: Get.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? AppColors.onSurface,
                  height: 1.3,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.retryPayment,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.onPrimary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            child: Text(
              AppStrings.retryPayment,
              style: Get.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                color: Colors.white
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: controller.navigateToHome,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              side: BorderSide(
                color: AppColors.primary,
                width: 1.5,
              ),
            ),
            child: Text(
              AppStrings.backToHome,
              style: Get.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
              ),
            ),
          ),
        ),

        const SizedBox(height: 12),

        TextButton(
          onPressed: _contactSupport,
          style: TextButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.help_outline_rounded,
                size: 18,
                color: AppColors.onSurface.withOpacity(0.7),
              ),
              const SizedBox(width: 8),
              Text(
                AppStrings.contactSupport,
                style: Get.textTheme.bodyMedium?.copyWith(
                  color: AppColors.onSurface.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _getErrorMessage(String error) {
    // Parse common error messages
    if (error.toLowerCase().contains('insufficient')) {
      return AppStrings.insufficientFunds;
    } else if (error.toLowerCase().contains('declined')) {
      return AppStrings.cardDeclined;
    } else if (error.toLowerCase().contains('expired')) {
      return AppStrings.expiredCard;
    } else if (error.toLowerCase().contains('cvc')) {
      return AppStrings.incorrectCvc;
    } else if (error.toLowerCase().contains('network')) {
      return AppStrings.networkError;
    } else if (error.toLowerCase().contains('timeout')) {
      return 'Payment timed out';
    } else {
      return error.length > 100 ? '${error.substring(0, 100)}...' : error;
    }
  }

  Widget _buildRealCardDetails(Map<String, dynamic> realCard) {
    return CardDetailsWidget(
      cardData: realCard,
      title: 'NFC Card Information',
      showInfoNote: true,
      isCompact: false,
    );
  }

  void _contactSupport() {
    // In a real app, this would open support contact options
    Get.snackbar(
      'Contact Support',
      'Support contact options would be shown here',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.surface,
      colorText: AppColors.onSurface,
    );
  }
}