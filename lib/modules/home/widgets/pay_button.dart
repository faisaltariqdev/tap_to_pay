import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/themes/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/values/strings.dart';
import '../controllers/home_controller.dart';

class PayButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final bool enabled;
  final String? text;

  const PayButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) {
        return Obx(() {
          final isButtonEnabled = enabled && controller.isAmountValid && !isLoading;
          final buttonText = text ?? AppStrings.tapToPay;
          
          return Container(
            width: double.infinity,
            height: 56,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
              gradient: isButtonEnabled
                  ? LinearGradient(
                      colors: [AppColors.primary, AppColors.primaryDark],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    )
                  : null,
              color: isButtonEnabled ? null : AppColors.surfaceVariant,
              boxShadow: isButtonEnabled
                  ? [
                      BoxShadow(
                        color: AppColors.primary.withOpacity(0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: isButtonEnabled ? onPressed : null,
                borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.largePadding,
                    vertical: AppConstants.defaultPadding,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (isLoading) ...[
                        const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        ),
                        const SizedBox(width: AppConstants.defaultPadding),
                      ] else ...[
                        Icon(
                          Icons.contactless,
                          color: isButtonEnabled ? AppColors.onPrimary : AppColors.onSurface.withOpacity(0.5),
                          size: 24,
                        ),
                        const SizedBox(width: AppConstants.smallPadding),
                      ],
                      Flexible(
                        child: Text(
                          isLoading ? AppStrings.processingPayment : buttonText,
                          style: Get.textTheme.titleMedium?.copyWith(
                            color: isButtonEnabled ? AppColors.onPrimary : AppColors.onSurface.withOpacity(0.5),
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        });
      },
    );
  }
}

// Alternative compact pay button
class CompactPayButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final bool enabled;
  final String? text;

  const CompactPayButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) {
        return Obx(() {
          final isButtonEnabled = enabled && controller.isAmountValid && !isLoading;
          final buttonText = text ?? AppStrings.tapToPay;
          
          return SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: isButtonEnabled ? onPressed : null,
              icon: isLoading
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : const Icon(Icons.contactless),
              label: Text(
                isLoading ? AppStrings.processingPayment : buttonText,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: isButtonEnabled ? AppColors.primary : AppColors.surfaceVariant,
                foregroundColor: isButtonEnabled ? AppColors.onPrimary : AppColors.onSurface.withOpacity(0.5),
                elevation: isButtonEnabled ? 4 : 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.largePadding,
                  vertical: AppConstants.defaultPadding,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
                ),
              ),
            ),
          );
        });
      },
    );
  }
}

// Floating action button style pay button
class FloatingPayButton extends StatelessWidget {
  final VoidCallback onPressed;
  final bool isLoading;
  final bool enabled;

  const FloatingPayButton({
    super.key,
    required this.onPressed,
    this.isLoading = false,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return GetBuilder<HomeController>(
      builder: (controller) {
        return Obx(() {
          final isButtonEnabled = enabled && controller.isAmountValid && !isLoading;
          
          return FloatingActionButton.extended(
            onPressed: isButtonEnabled ? onPressed : null,
            backgroundColor: isButtonEnabled ? AppColors.primary : AppColors.surfaceVariant,
            foregroundColor: isButtonEnabled ? AppColors.onPrimary : AppColors.onSurface.withOpacity(0.5),
            icon: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                : const Icon(Icons.contactless),
            label: Text(
              isLoading ? AppStrings.processingPayment : AppStrings.tapToPay,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        });
      },
    );
  }
}
