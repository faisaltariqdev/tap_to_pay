import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/themes/colors.dart';
import '../../../app/themes/app_theme.dart';
import '../../../core/values/strings.dart';
import '../../../core/constants/app_constants.dart';
import '../../../shared/widgets/card_details_widget.dart';
import '../controllers/home_controller.dart';
import '../widgets/amount_input.dart';
import '../widgets/pay_button.dart';

class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text(
          AppStrings.homeTitle,
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(24),
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.history, size: 24),
            onPressed: () {},
            tooltip: 'Payment History',
          ),
          IconButton(
            icon: Icon(Icons.nfc, size: 24),
            onPressed: () {
              // Simulate card detection for testing
              controller.simulateCardDetection();
            },
            tooltip: 'Test Card Detection',
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8), // Reduced padding to fit screen
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Welcome Section
              _buildWelcomeSection(),

              const SizedBox(height: 14), // Reduced size

              // Amount Input Section
              _buildAmountSection(),

              const SizedBox(height: 8), // Reduced size

              // Card Details Section (if card detected)
              Obx(() => controller.detectedCard.value != null
                  ? _buildCardDetailsSection()
                  : const SizedBox.shrink()),

              if (controller.detectedCard.value != null)
                const SizedBox(height: 8), // Reduced size

              // Quick Amount Buttons
              _buildQuickAmountButtons(),

              const SizedBox(height: 8), // Reduced size

              // Status & Pay Button Section
              _buildBottomSection(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildWelcomeSection() {
    return Container(
      padding: const EdgeInsets.all(16), // Reduced padding
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppColors.primary.withOpacity(0.08),
            AppColors.secondary.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(16), // Reduced border radius
        border: Border.all(
          color: AppColors.primary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12), // Reduced padding
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.primary,
                  AppColors.primaryDark,
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.3),
                  blurRadius: 10, // Reduced blur radius
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Icon(
              Icons.contactless_outlined,
              size: 28, // Reduced icon size
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(width: 12), // Reduced space
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome to ${AppStrings.appName}',
                  style: Get.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: AppColors.onSurface,
                    fontSize: 16, // Reduced font size
                  ),
                ),
                const SizedBox(height: 4), // Reduced space
                Text(
                  'Tap your NFC card to make instant payments',
                  style: Get.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface.withOpacity(0.7),
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountSection() {
    return Container(
      padding: const EdgeInsets.all(14), // Reduced padding
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16), // Reduced border radius
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10, // Reduced blur radius
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withOpacity(0.1),
          width: 0.5,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.primary,
                      AppColors.primaryDark,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.attach_money_rounded,
                  size: 14, // Reduced icon size
                  color: AppColors.onPrimary,
                ),
              ),
              const SizedBox(width: 10), // Reduced space
              Text(
                AppStrings.enterAmount,
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14), // Reduced space
          AmountInput(
            onAmountChanged: controller.updateAmount,
            initialAmount: controller.amount.value,
          ),
          const SizedBox(height: 12), // Reduced space
          Obx(() => AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // Reduced padding
            decoration: BoxDecoration(
              color: controller.isAmountValid
                  ? AppColors.successLight
                  : AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: controller.isAmountValid
                    ? AppColors.success.withOpacity(0.3)
                    : AppColors.primary.withOpacity(0.1),
                width: 0.6,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  controller.isAmountValid
                      ? Icons.check_circle_rounded
                      : Icons.info_outline_rounded,
                  size: 18, // Reduced icon size
                  color: controller.isAmountValid
                      ? AppColors.success
                      : AppColors.onSurface.withOpacity(0.5),
                ),
                const SizedBox(width: 10), // Reduced space
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        controller.isAmountValid ? 'Amount Ready' : 'Enter Amount',
                        style: Get.textTheme.bodySmall?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: controller.isAmountValid
                              ? AppColors.success
                              : AppColors.onSurface.withOpacity(0.6),
                        ),
                      ),
                      const SizedBox(height: 2), // Reduced space
                      Text(
                        controller.formattedAmount.isNotEmpty
                            ? controller.formattedAmount
                            : 'Tap to enter payment amount',
                        style: Get.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: AppColors.onSurface,
                          fontSize: 12, // Reduced font size
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildQuickAmountButtons() {
    return Container(
      padding: const EdgeInsets.all(16), // Reduced padding
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16), // Reduced border radius
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10, // Reduced blur radius
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withOpacity(0.1),
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColors.secondary,
                      AppColors.secondaryDark,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.flash_on_rounded,
                  size: 18, // Reduced icon size
                  color: AppColors.onSecondary,
                ),
              ),
              const SizedBox(width: 10), // Reduced space
              Text(
                'Quick Amounts',
                style: Get.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppColors.onSurface,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12), // Reduced space
          Wrap(
            spacing: 10, // Reduced spacing
            runSpacing: 10, // Reduced runSpacing
            children: controller.quickAmounts.map((amount) {
              return _buildQuickAmountButton(amount);
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickAmountButton(double amount) {
    return Obx(() {
      final isSelected = controller.amount.value == amount.toString();
      return AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => controller.setQuickAmount(amount),
            borderRadius: BorderRadius.circular(14),
            child: Ink(
              padding: const EdgeInsets.symmetric(
                horizontal: 20, // Reduced horizontal padding
                vertical: 12,  // Reduced vertical padding
              ),
              decoration: BoxDecoration(
                gradient: isSelected
                    ? LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary,
                    AppColors.primaryDark,
                  ],
                )
                    : LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.surface,
                    AppColors.surfaceVariant,
                  ],
                ),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? AppColors.primary
                      : AppColors.primary.withOpacity(0.2),
                  width: isSelected ? 0 : 1.5,
                ),
                boxShadow: isSelected
                    ? [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.4),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
                    : [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Text(
                '\$${amount.toStringAsFixed(0)}',
                style: Get.textTheme.bodyMedium?.copyWith(
                  color: isSelected ? AppColors.onPrimary : AppColors.onSurface,
                  fontWeight: FontWeight.w700,
                  fontSize: 14, // Reduced font size
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildBottomSection() {
    return Column(
      children: [
        // NFC Status
        Obx(() => Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10), // Reduced padding
          decoration: BoxDecoration(
            color: AppColors.surfaceVariant,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AppColors.primary.withOpacity(0.1),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.nfc_rounded,
                size: 18, // Reduced icon size
                color: controller.isNfcAvailable.value
                    ? AppColors.nfcActive
                    : AppColors.nfcInactive,
              ),
              const SizedBox(width: 6), // Reduced space
              Text(
                controller.isNfcAvailable.value
                    ? 'NFC Ready - Tap to Pay'
                    : 'NFC Not Available',
                style: Get.textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: controller.isNfcAvailable.value
                      ? AppColors.nfcActive
                      : AppColors.nfcInactive,
                ),
              ),
            ],
          ),
        )),

        const SizedBox(height: 16), // Reduced size

        // Pay Button
        _buildPayButton(),

        const SizedBox(height: 6), // Reduced size

        // Security Note
        Text(
          'Secured with end-to-end encryption',
          textAlign: TextAlign.center,
          style: Get.textTheme.bodySmall?.copyWith(
            color: AppColors.onSurface.withOpacity(0.5),
          ),
        ),
      ],
    );
  }

  Widget _buildCardDetailsSection() {
    return Obx(() {
      final cardData = controller.detectedCard.value;
      if (cardData == null) return const SizedBox.shrink();
      
      return CardDetailsWidget(
        cardData: cardData,
        title: 'Card Detected',
        showInfoNote: false,
        isCompact: true,
        onTap: () {
          // Show full card details in a dialog
          _showCardDetailsDialog(cardData);
        },
      );
    });
  }

  void _showCardDetailsDialog(Map<String, dynamic> cardData) {
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Card Details',
                style: Get.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 16),
              CardDetailsWidget(
                cardData: cardData,
                title: 'NFC Card Information',
                showInfoNote: true,
                isCompact: false,
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Get.back(),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        side: BorderSide(color: AppColors.primary),
                      ),
                      child: Text(
                        'Close',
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
                      onPressed: () {
                        Get.back();
                        controller.clearDetectedCard();
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 12),
                      ),
                      child: Text(
                        'Clear Card',
                        style: Get.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPayButton() {
    return PayButton(
      onPressed: controller.navigateToPayment,
      isLoading: controller.isLoading.value,
    );
  }
}
