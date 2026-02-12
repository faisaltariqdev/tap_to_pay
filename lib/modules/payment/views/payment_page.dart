import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:lottie/lottie.dart';
import '../../../app/themes/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/payment_constants.dart';
import '../../../core/values/strings.dart';
import '../../../core/values/assets.dart';
import '../../../shared/widgets/card_details_widget.dart';
import '../controllers/payment_controller.dart';
import '../widgets/nfc_scanner.dart';
import '../widgets/payment_animation.dart';
import '../widgets/payment_status.dart';

class PaymentPage extends GetView<PaymentController> {
  const PaymentPage({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: AppColors.background,
//       appBar: AppBar(
//         title: Text(AppStrings.paymentTitle),
//         centerTitle: true,
//         backgroundColor: AppColors.primary,
//         foregroundColor: AppColors.onPrimary,
//         leading: IconButton(
//           icon: const Icon(Icons.arrow_back),
//           onPressed: controller.cancelPayment,
//         ),
//         actions: [
//           IconButton(
//             icon: const Icon(Icons.close),
//             onPressed: controller.cancelPayment,
//           ),
//         ],
//       ),
//       body: SafeArea(
//         child: Padding(
//           padding: const EdgeInsets.all(AppConstants.defaultPadding),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.stretch,
//             children: [
//               // Amount Display
//               _buildAmountDisplay(),
//
//               const SizedBox(height: AppConstants.largePadding),
//
//               // Real Card Details (if detected)
//               Obx(() => controller.scannedRealCard.value != null
//                   ? _buildRealCardDetails()
//                   : const SizedBox.shrink()),
//
//               if (controller.scannedRealCard.value != null)
//                 const SizedBox(height: AppConstants.defaultPadding),
//
//               // NFC Scanner Section
//               Expanded(
//                 child: _buildNfcScannerSection(),
//               ),
//
//               const SizedBox(height: AppConstants.defaultPadding),
//
//               // Payment Status
//               _buildPaymentStatus(),
//
//               const SizedBox(height: AppConstants.defaultPadding),
//
//               // Action Buttons
//               _buildActionButtons(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
//
//   Widget _buildAmountDisplay() {
//     return Container(
//       padding: const EdgeInsets.all(AppConstants.largePadding),
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         children: [
//           Text(
//             'Payment Amount',
//             style: Get.textTheme.bodyMedium?.copyWith(
//               color: AppColors.onSurface.withOpacity(0.7),
//             ),
//           ),
//           const SizedBox(height: AppConstants.smallPadding),
//           Obx(() => Text(
//             controller.formattedAmount,
//             style: Get.textTheme.headlineLarge?.copyWith(
//               fontWeight: FontWeight.bold,
//               color: AppColors.primary,
//             ),
//           )),
//           const SizedBox(height: AppConstants.smallPadding),
//           Text(
//             controller.currency.value.toUpperCase(),
//             style: Get.textTheme.bodyMedium?.copyWith(
//               color: AppColors.onSurface.withOpacity(0.7),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildNfcScannerSection() {
//     return Container(
//       padding: const EdgeInsets.all(AppConstants.largePadding),
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.1),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: [
//           // NFC Scanner Animation
//           Expanded(
//             flex: 3,
//             child: Obx(() {
//               if (controller.isPaymentProcessing) {
//                 return const PaymentAnimation();
//               } else {
//                 return NfcScanner(
//                   isScanning: controller.isNfcScanning.value,
//                   onStartScanning: controller.startNfcScanning,
//                 );
//               }
//             }),
//           ),
//
//           const SizedBox(height: AppConstants.largePadding),
//
//           // Instructions
//           Expanded(
//             flex: 1,
//             child: Column(
//               children: [
//                 Text(
//                   AppStrings.holdCardNearReader,
//                   style: Get.textTheme.headlineSmall?.copyWith(
//                     fontWeight: FontWeight.w600,
//                     color: AppColors.onSurface,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: AppConstants.smallPadding),
//                 Obx(() => Text(
//                   _getInstructionText(),
//                   style: Get.textTheme.bodyMedium?.copyWith(
//                     color: AppColors.onSurface.withOpacity(0.7),
//                   ),
//                   textAlign: TextAlign.center,
//                 )),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildPaymentStatus() {
//     return Obx(() {
//       if (controller.paymentStatus.value == PaymentConstants.paymentStatusPending) {
//         return const SizedBox.shrink();
//       }
//
//       return PaymentStatus(
//         status: controller.paymentStatus.value,
//         statusMessage: _getStatusMessage(),
//       );
//     });
//   }
//
//   Widget _buildActionButtons() {
//     return Obx(() {
//       if (controller.isPaymentProcessing) {
//         return const SizedBox.shrink();
//       }
//
//       return Row(
//         children: [
//           Expanded(
//             child: OutlinedButton(
//               onPressed: controller.cancelPayment,
//               style: OutlinedButton.styleFrom(
//                 padding: const EdgeInsets.symmetric(
//                   vertical: AppConstants.defaultPadding,
//                 ),
//               ),
//               child: Text(AppStrings.cancelPayment),
//             ),
//           ),
//
//           if (controller.isPaymentFailed) ...[
//             const SizedBox(width: AppConstants.defaultPadding),
//             Expanded(
//               child: ElevatedButton(
//                 onPressed: controller.retryPayment,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: AppColors.primary,
//                   padding: const EdgeInsets.symmetric(
//                     vertical: AppConstants.defaultPadding,
//                   ),
//                 ),
//                 child: Text(AppStrings.tryAgain),
//               ),
//             ),
//           ],
//         ],
//       );
//     });
//   }
//
//   String _getInstructionText() {
//     if (controller.isPaymentProcessing) {
//       return AppStrings.paymentProcessing;
//     } else if (controller.isNfcScanning.value) {
//       return 'Tap your NFC-enabled card on the back of your device';
//     } else {
//       return 'Tap the button below to start scanning for your card';
//     }
//   }
//
//   String _getStatusMessage() {
//     switch (controller.paymentStatus.value) {
//       case PaymentConstants.paymentStatusProcessing:
//         return AppStrings.paymentProcessing;
//       case PaymentConstants.paymentStatusSucceeded:
//         return AppStrings.paymentSuccessful;
//       case PaymentConstants.paymentStatusFailed:
//         return AppStrings.paymentFailed;
//       case PaymentConstants.paymentStatusCancelled:
//         return 'Payment cancelled';
//       default:
//         return '';
//     }
//   }
//
//   Widget _buildRealCardDetails() {
//     return Container(
//       padding: const EdgeInsets.all(16),
//       decoration: BoxDecoration(
//         color: AppColors.surface,
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(
//           color: AppColors.primary.withOpacity(0.3),
//           width: 1,
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 8,
//             offset: const Offset(0, 2),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               Icon(
//                 Icons.credit_card,
//                 color: AppColors.primary,
//                 size: 20,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 'Real Card Detected',
//                 style: Get.textTheme.titleSmall?.copyWith(
//                   fontWeight: FontWeight.w600,
//                   color: AppColors.primary,
//                 ),
//               ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           Obx(() {
//             final realCard = controller.scannedRealCard.value;
//             if (realCard == null) return const SizedBox.shrink();
//
//             return Column(
//               children: [
//                 _buildRealCardRow('Card Number', realCard['cardNumber'] ?? ''),
//                 const SizedBox(height: 8),
//                 _buildRealCardRow('Card Holder', realCard['cardHolderName'] ?? ''),
//                 const SizedBox(height: 8),
//                 _buildRealCardRow('Expiry Date', realCard['expiryDate'] ?? ''),
//                 const SizedBox(height: 8),
//                 _buildRealCardRow('Card Type', realCard['cardType'] ?? ''),
//               ],
//             );
//           }),
//         ],
//       ),
//     );
//   }
//
//   Widget _buildRealCardRow(String label, String value) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         SizedBox(
//           width: 80,
//           child: Text(
//             label,
//             style: Get.textTheme.bodySmall?.copyWith(
//               color: AppColors.onSurface.withOpacity(0.7),
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//         ),
//         const SizedBox(width: 8),
//         Expanded(
//           child: Text(
//             value,
//             style: Get.textTheme.bodyMedium?.copyWith(
//               fontWeight: FontWeight.w600,
//               color: AppColors.onSurface,
//             ),
//           ),
//         ),
//       ],
//     );
//   }
// }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Payment Processing'),
        centerTitle: true,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Amount Section
              _buildAmountSection(),

              const SizedBox(height: 16),

              // Real Card Details Section
              Obx(() => controller.scannedRealCard.value != null
                  ? _buildRealCardSection()
                  : _buildScanningSection()),

              const SizedBox(height: 16),

              // Status Section
              _buildStatusSection(),

              const SizedBox(height: 16),

              // Action Buttons
              _buildActionButtons(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAmountSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Payment Amount',
            style: Get.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurface.withOpacity(0.7),
            ),
          ),
          const SizedBox(height: 8),
          Obx(() => Text(
            controller.formattedAmount,
            style: Get.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildScanningSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.contactless_outlined,
            size: 60,
            color: AppColors.primary.withOpacity(0.5),
          ),
          const SizedBox(height: 16),
          Text(
            'Tap Your NFC Card',
            style: Get.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.w600,
              color: AppColors.onSurface,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Hold your card near the back of the device',
            style: Get.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurface.withOpacity(0.7),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildRealCardSection() {
    return Obx(() {
      final realCard = controller.scannedRealCard.value;
      if (realCard == null) return const SizedBox.shrink();  // Ensure that this checks for real card data

      return CardDetailsWidget(
        cardData: realCard,
        title: 'NFC Card Detected ✅', // This will show "Real Card Detected"
        showInfoNote: true, // Optionally, show any info note related to the card
      );
    });
  }



  Widget _buildStatusSection() {
    return Obx(() => Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _getStatusColor().withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _getStatusColor(),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            _getStatusIcon(),
            color: _getStatusColor(),
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getStatusTitle(),
                  style: Get.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: _getStatusColor(),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  controller.nfcStatus.value,
                  style: Get.textTheme.bodySmall?.copyWith(
                    color: AppColors.onSurface.withOpacity(0.7),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ));
  }

  Widget _buildActionButtons() {
    return Obx(() {
      if (controller.isProcessing.value) {
        return SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: null,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  'Processing Payment...',
                  style: Get.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return Row(
        children: [
          Expanded(
            child: OutlinedButton(
              onPressed: () => Get.back(),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: BorderSide(color: AppColors.primary),
              ),
              child: Text(
                'Cancel',
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: ElevatedButton(
              onPressed: controller.startNfcScanning,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: Text(
                'Scan Again',
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      );
    });
  }

  Color _getStatusColor() {
    if (controller.scannedRealCard.value != null) {
      return AppColors.success;
    } else if (controller.isNfcScanning.value) {
      return AppColors.primary;
    } else {
      return AppColors.onSurface.withOpacity(0.3);
    }
  }

  IconData _getStatusIcon() {
    if (controller.scannedRealCard.value != null) {
      return Icons.check_circle;
    } else if (controller.isNfcScanning.value) {
      return Icons.nfc;
    } else {
      return Icons.info_outline;
    }
  }

  String _getStatusTitle() {
    if (controller.scannedRealCard.value != null) {
      return 'Card Successfully Read';
    } else if (controller.isNfcScanning.value) {
      return 'Scanning for Card...';
    } else {
      return 'Ready to Scan';
    }
  }

}