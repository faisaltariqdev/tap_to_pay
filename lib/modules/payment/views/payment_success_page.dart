// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../../app/themes/colors.dart';
// import '../../../core/constants/app_constants.dart';
// import '../../../core/utils/extensions.dart';
// import '../../../core/values/strings.dart';
// import '../../../domain/entities/payment_entity.dart';
// import '../../../domain/entities/card_entity.dart';
// import '../controllers/payment_controller.dart';
//
// class PaymentSuccessPage extends GetView<PaymentController> {
//   const PaymentSuccessPage({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     // Get payment and card data from arguments
//     final arguments = Get.arguments as Map<String, dynamic>?;
//     final PaymentEntity payment = arguments?['payment'];
//     final CardEntity? card = arguments?['card'];
//
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       body: SafeArea(
//         child: Container(
//           padding: const EdgeInsets.all(20),
//           child: Column(
//             children: [
//               // Success Header - Fixed height
//               _buildSuccessHeader(),
//
//               const SizedBox(height: 16),
//
//               // Payment Details - Flexible to take available space
//               Expanded(
//                 child: _buildPaymentDetails(payment, card),
//               ),
//
//               const SizedBox(height: 16),
//
//               // Action Buttons - Fixed at bottom
//               _buildActionButtons(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildSuccessHeader() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(24),
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topCenter,
//           end: Alignment.bottomCenter,
//           colors: [
//             AppColors.success.withOpacity(0.1),
//             AppColors.success.withOpacity(0.05),
//           ],
//         ),
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           // Success Icon
//           Container(
//             width: 80,
//             height: 80,
//             decoration: BoxDecoration(
//               color: AppColors.success,
//               shape: BoxShape.circle,
//               boxShadow: [
//                 BoxShadow(
//                   color: AppColors.success.withOpacity(0.3),
//                   blurRadius: 12,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: const Icon(
//               Icons.check_rounded,
//               size: 40,
//               color: Colors.white,
//             ),
//           ),
//
//           const SizedBox(height: 16),
//
//           // Success Title
//           Text(
//             AppStrings.successTitle,
//             style: Get.textTheme.headlineSmall?.copyWith(
//               fontWeight: FontWeight.w700,
//               color: AppColors.success,
//               fontSize: 22,
//             ),
//             textAlign: TextAlign.center,
//           ),
//
//           const SizedBox(height: 8),
//
//           // Success Message
//           Text(
//             AppStrings.paymentCompleted,
//             style: Get.textTheme.bodyMedium?.copyWith(
//               color: AppColors.onSurface.withOpacity(0.7),
//               height: 1.4,
//             ),
//             textAlign: TextAlign.center,
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPaymentDetails(PaymentEntity payment, CardEntity? card) {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         borderRadius: BorderRadius.circular(16),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.06),
//             blurRadius: 8,
//             offset: const Offset(0, 3),
//           ),
//         ],
//         border: Border.all(
//           color: AppColors.success.withOpacity(0.1),
//           width: 1,
//         ),
//       ),
//       child: SingleChildScrollView(
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Row(
//               children: [
//                 Container(
//                   padding: const EdgeInsets.all(6),
//                   decoration: BoxDecoration(
//                     color: AppColors.success.withOpacity(0.1),
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                   child: Icon(
//                     Icons.receipt_long_rounded,
//                     size: 18,
//                     color: AppColors.success,
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Text(
//                   'Payment Details',
//                   style: Get.textTheme.titleMedium?.copyWith(
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.onSurface,
//                   ),
//                 ),
//               ],
//             ),
//
//             const SizedBox(height: 16),
//
//             // Amount Paid
//             _buildDetailRow(
//               icon: Icons.attach_money_rounded,
//               label: AppStrings.amountPaid,
//               value: payment.formattedAmount,
//               valueColor: AppColors.success,
//             ),
//
//             const SizedBox(height: 12),
//
//             // Transaction ID
//             if (payment.transactionId != null) ...[
//               _buildDetailRow(
//                 icon: Icons.receipt_rounded,
//                 label: AppStrings.transactionId,
//                 value: payment.transactionId!,
//               ),
//               const SizedBox(height: 12),
//             ],
//
//             // Card Information
//             if (card != null) ...[
//               _buildDetailRow(
//                 icon: Icons.credit_card_rounded,
//                 label: 'Card',
//                 value: card.cardNumber.isNotEmpty
//                     ? '${card.cardTypeDisplayName} •••• ${card.cardNumber.substring(card.cardNumber.length - 4)}'
//                     : '${card.cardTypeDisplayName} •••• 0000',
//               ),
//               const SizedBox(height: 12),
//             ],
//
//             // Payment Date
//             _buildDetailRow(
//               icon: Icons.access_time_rounded,
//               label: 'Date',
//               value: payment.createdAt.formatDateTime(),
//             ),
//
//             const SizedBox(height: 12),
//
//             // Payment Status
//             _buildDetailRow(
//               icon: Icons.check_circle_rounded,
//               label: 'Status',
//               value: payment.statusDisplayName,
//               valueColor: AppColors.success,
//             ),
//           ],
//         ),
//       ),
//     );
//   }
//
//   Widget _buildDetailRow({
//     required IconData icon,
//     required String label,
//     required String value,
//     Color? valueColor,
//   }) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Container(
//           padding: const EdgeInsets.all(6),
//           decoration: BoxDecoration(
//             color: (valueColor == AppColors.success
//                 ? AppColors.success
//                 : AppColors.primary).withOpacity(0.1),
//             borderRadius: BorderRadius.circular(6),
//           ),
//           child: Icon(
//             icon,
//             size: 16,
//             color: valueColor == AppColors.success
//                 ? AppColors.success
//                 : AppColors.primary,
//           ),
//         ),
//
//         const SizedBox(width: 10),
//
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 label,
//                 style: Get.textTheme.bodySmall?.copyWith(
//                   color: AppColors.onSurface.withOpacity(0.7),
//                   fontWeight: FontWeight.w500,
//                   fontSize: 12,
//                 ),
//               ),
//               const SizedBox(height: 2),
//               Text(
//                 value,
//                 style: Get.textTheme.bodyMedium?.copyWith(
//                   fontWeight: FontWeight.w600,
//                   color: valueColor ?? AppColors.onSurface,
//                   height: 1.3,
//                   fontSize: 13,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
//
//   Widget _buildActionButtons() {
//     return Column(
//       children: [
//         SizedBox(
//           width: double.infinity,
//           child: ElevatedButton(
//             onPressed: controller.navigateToHome,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: AppColors.primary,
//               foregroundColor: AppColors.onPrimary,
//               padding: const EdgeInsets.symmetric(vertical: 14),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               elevation: 2,
//             ),
//             child: Text(
//               AppStrings.backToHome,
//               style: Get.textTheme.titleMedium?.copyWith(
//                 fontWeight: FontWeight.w700,
//                 fontSize: 16,
//                 color: Colors.white
//               ),
//             ),
//           ),
//         ),
//
//         const SizedBox(height: 10),
//
//         SizedBox(
//           width: double.infinity,
//           child: OutlinedButton(
//             onPressed: controller.navigateToNewPayment,
//             style: OutlinedButton.styleFrom(
//               padding: const EdgeInsets.symmetric(vertical: 14),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(12),
//               ),
//               side: BorderSide(
//                 color: AppColors.primary,
//                 width: 1.5,
//               ),
//             ),
//             child: Text(
//               AppStrings.newPayment,
//               style: Get.textTheme.titleMedium?.copyWith(
//                 fontWeight: FontWeight.w600,
//                 color: AppColors.primary,
//                 fontSize: 16,
//               ),
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../app/themes/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/values/strings.dart';
import '../../../core/values/assets.dart';
import '../../../domain/entities/payment_entity.dart';
import '../../../domain/entities/card_entity.dart';
import '../../../shared/widgets/card_details_widget.dart';
import '../controllers/payment_controller.dart';

class PaymentSuccessPage extends GetView<PaymentController> {
  const PaymentSuccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    // Get payment and card data from arguments
    final arguments = Get.arguments as Map<String, dynamic>?;
    final PaymentEntity payment = arguments?['payment'];
    final CardEntity? card = arguments?['card'];
    final Map<String, dynamic>? realCard = arguments?['realCard'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Success Header - Fixed height
              _buildSuccessHeader(),

              const SizedBox(height: 16),

              // Payment Details - Flexible to take available space
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      _buildPaymentDetails(payment, card),
                      
                      // Real Card Details (if available)
                      if (realCard != null) ...[
                        const SizedBox(height: 16),
                        _buildRealCardDetails(realCard),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Action Buttons - Fixed at bottom
              _buildActionButtons(payment, card),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSuccessHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.success.withOpacity(0.1),
            AppColors.success.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Success Icon
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AppColors.success,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.success.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: const Icon(
              Icons.check_rounded,
              size: 40,
              color: Colors.white,
            ),
          ),

          const SizedBox(height: 16),

          // Success Title
          Text(
            AppStrings.successTitle,
            style: Get.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.success,
              fontSize: 22,
            ),
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 8),

          // Success Message
          Text(
            AppStrings.paymentCompleted,
            style: Get.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurface.withOpacity(0.7),
              height: 1.4,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentDetails(PaymentEntity payment, CardEntity? card) {
    return Container(
      width: double.infinity,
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
          color: AppColors.success.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppColors.success.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.receipt_long_rounded,
                  size: 18,
                  color: AppColors.success,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Payment Details',
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Amount Paid
          _buildDetailRow(
            icon: Icons.attach_money_rounded,
            label: AppStrings.amountPaid,
            value: payment.formattedAmount,
            valueColor: AppColors.success,
          ),

          const SizedBox(height: 12),

          // Transaction ID
          if (payment.transactionId != null) ...[
            _buildDetailRow(
              icon: Icons.receipt_rounded,
              label: AppStrings.transactionId,
              value: payment.transactionId!,
            ),
            const SizedBox(height: 12),
          ],

          // Card Information
          if (card != null) ...[
            _buildDetailRow(
              icon: Icons.credit_card_rounded,
              label: 'Card',
              value: '${card.cardTypeDisplayName} •••• ${card.cardNumber.substring(card.cardNumber.length - 4)}',
            ),
            const SizedBox(height: 12),
          ],

          // Payment Date
          _buildDetailRow(
            icon: Icons.access_time_rounded,
            label: 'Date',
            value: payment.createdAt.formatDateTime(),
          ),

          const SizedBox(height: 12),

          // Payment Status
          _buildDetailRow(
            icon: Icons.check_circle_rounded,
            label: 'Status',
            value: payment.statusDisplayName,
            valueColor: AppColors.success,
          ),
        ],
      ),
    );
  }

  Widget _buildRealCardDetails(Map<String, dynamic> realCard) {
    return CardDetailsWidget(
      cardData: realCard,
      title: 'NFC Card Information',
      showInfoNote: true,
      isCompact: false,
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
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: (valueColor == AppColors.success
                ? AppColors.success
                : AppColors.primary).withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            size: 16,
            color: valueColor == AppColors.success
                ? AppColors.success
                : AppColors.primary,
          ),
        ),

        const SizedBox(width: 10),

        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: Get.textTheme.bodySmall?.copyWith(
                  color: AppColors.onSurface.withOpacity(0.7),
                  fontWeight: FontWeight.w500,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: Get.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: valueColor ?? AppColors.onSurface,
                  height: 1.3,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionButtons(PaymentEntity payment, CardEntity? card) {
    return Column(
      children: [
        // Share Receipt Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            onPressed: () => _shareReceipt(payment, card),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.secondary,
              foregroundColor: AppColors.onSecondary,
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 2,
            ),
            icon: Icon(
              Icons.share_rounded,
              size: 20,
              color: Colors.white,
            ),
            label: Text(
              'Share Receipt',
              style: Get.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Colors.white
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Back to Home Button
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: controller.navigateToHome,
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
              AppStrings.backToHome,
              style: Get.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
                fontSize: 16,
                color: Colors.white
              ),
            ),
          ),
        ),

        const SizedBox(height: 10),

        // New Payment Button
        SizedBox(
          width: double.infinity,
          child: OutlinedButton(
            onPressed: controller.navigateToNewPayment,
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
              AppStrings.newPayment,
              style: Get.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: AppColors.primary,
                fontSize: 16,
              ),
            ),
          ),
        ),
      ],
    );
  }

  void _shareReceipt(PaymentEntity payment, CardEntity? card) async {
    try {
      // Show loading
      Get.dialog(
        const Center(
          child: CircularProgressIndicator(),
        ),
        barrierDismissible: false,
      );

      // Generate receipt text
      String receiptText = _generateReceiptText(payment, card);

      // Simulate share functionality
      await Future.delayed(const Duration(milliseconds: 500));

      // Close loading
      Get.back();

      // Show share options
      _showShareOptions(receiptText, payment);

    } catch (e) {
      Get.back();
      Get.snackbar(
        'Error',
        'Failed to share receipt: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: AppColors.error,
        colorText: Colors.white,
      );
    }
  }

  String _generateReceiptText(PaymentEntity payment, CardEntity? card) {
    StringBuffer receipt = StringBuffer();

    receipt.writeln('=== PAYMENT RECEIPT ===');
    receipt.writeln();
    receipt.writeln('Amount: ${payment.formattedAmount}');
    receipt.writeln('Status: ${payment.statusDisplayName}');
    receipt.writeln('Date: ${payment.createdAt.formatDateTime()}');

    if (payment.transactionId != null) {
      receipt.writeln('Transaction ID: ${payment.transactionId}');
    }

    if (card != null) {
      receipt.writeln('Card: ${card.cardTypeDisplayName} •••• ${card.cardNumber.substring(card.cardNumber.length - 4)}');
    }

    receipt.writeln();
    receipt.writeln('Thank you for your payment!');
    receipt.writeln('${AppStrings.appName}');

    return receipt.toString();
  }

  void _showShareOptions(String receiptText, PaymentEntity payment) {
    Get.bottomSheet(
      Container(
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Share Receipt',
              style: Get.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
                color: AppColors.onSurface,
              ),
            ),

            const SizedBox(height: 16),

            // Share via WhatsApp
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.chat, color: Colors.green),
              ),
              title: Text('Share via WhatsApp'),
              onTap: () {
                Get.back();
                _shareViaWhatsApp(receiptText);
              },
            ),

            // Share via Email
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.email, color: AppColors.primary),
              ),
              title: Text('Share via Email'),
              onTap: () {
                Get.back();
                _shareViaEmail(receiptText, payment);
              },
            ),

            // Copy to Clipboard
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.copy, color: AppColors.secondary),
              ),
              title: Text('Copy to Clipboard'),
              onTap: () {
                Get.back();
                _copyToClipboard(receiptText);
              },
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () => Get.back(),
                child: Text('Cancel'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _shareViaWhatsApp(String receiptText) {
    // In real app, use share_plus package
    Get.snackbar(
      'Share via WhatsApp',
      'Receipt ready to share on WhatsApp',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
    );
  }

  void _shareViaEmail(String receiptText, PaymentEntity payment) {
    // In real app, use share_plus package
    Get.snackbar(
      'Share via Email',
      'Receipt ready to share via Email',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.primary,
      colorText: Colors.white,
    );
  }

  void _copyToClipboard(String receiptText) async {
    // In real app, use clipboard package
    Get.snackbar(
      'Copied!',
      'Receipt copied to clipboard',
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: AppColors.success,
      colorText: Colors.white,
    );
  }
}