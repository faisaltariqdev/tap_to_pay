import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/themes/colors.dart';
import '../../core/constants/app_constants.dart';

class CustomSnackBar {
  static void showSuccess({
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    Get.snackbar(
      title ?? 'Success',
      message,
      snackPosition: position,
      backgroundColor: AppColors.success,
      colorText: AppColors.onPrimary,
      duration: duration,
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      borderRadius: AppConstants.smallBorderRadius,
      icon: const Icon(
        Icons.check_circle,
        color: AppColors.onPrimary,
      ),
      shouldIconPulse: false,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
    );
  }

  static void showError({
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 4),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    Get.snackbar(
      title ?? 'Error',
      message,
      snackPosition: position,
      backgroundColor: AppColors.error,
      colorText: AppColors.onPrimary,
      duration: duration,
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      borderRadius: AppConstants.smallBorderRadius,
      icon: const Icon(
        Icons.error,
        color: AppColors.onPrimary,
      ),
      shouldIconPulse: false,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
    );
  }

  static void showWarning({
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    Get.snackbar(
      title ?? 'Warning',
      message,
      snackPosition: position,
      backgroundColor: AppColors.warning,
      colorText: AppColors.onPrimary,
      duration: duration,
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      borderRadius: AppConstants.smallBorderRadius,
      icon: const Icon(
        Icons.warning,
        color: AppColors.onPrimary,
      ),
      shouldIconPulse: false,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
    );
  }

  static void showInfo({
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    Get.snackbar(
      title ?? 'Info',
      message,
      snackPosition: position,
      backgroundColor: AppColors.primary,
      colorText: AppColors.onPrimary,
      duration: duration,
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      borderRadius: AppConstants.smallBorderRadius,
      icon: const Icon(
        Icons.info,
        color: AppColors.onPrimary,
      ),
      shouldIconPulse: false,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
    );
  }

  static void showCustom({
    required String message,
    String? title,
    Color? backgroundColor,
    Color? textColor,
    IconData? icon,
    Duration duration = const Duration(seconds: 3),
    SnackPosition position = SnackPosition.BOTTOM,
    bool isDismissible = true,
    VoidCallback? onTap,
  }) {
    Get.snackbar(
      title ?? '',
      message,
      snackPosition: position,
      backgroundColor: backgroundColor ?? AppColors.surface,
      colorText: textColor ?? AppColors.onSurface,
      duration: duration,
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      borderRadius: AppConstants.smallBorderRadius,
      icon: icon != null
          ? Icon(
              icon,
              color: textColor ?? AppColors.onSurface,
            )
          : null,
      shouldIconPulse: false,
      isDismissible: isDismissible,
      dismissDirection: DismissDirection.horizontal,
      onTap: onTap != null ? (_) => onTap() : null,
    );
  }

  static void showLoading({
    required String message,
    String? title,
    Duration duration = const Duration(seconds: 2),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    Get.snackbar(
      title ?? 'Loading',
      message,
      snackPosition: position,
      backgroundColor: AppColors.primary,
      colorText: AppColors.onPrimary,
      duration: duration,
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      borderRadius: AppConstants.smallBorderRadius,
      icon: const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(AppColors.onPrimary),
        ),
      ),
      shouldIconPulse: false,
      isDismissible: false,
    );
  }

  static void showWithAction({
    required String message,
    String? title,
    required String actionText,
    required VoidCallback onActionPressed,
    Color? backgroundColor,
    Color? textColor,
    IconData? icon,
    Duration duration = const Duration(seconds: 5),
    SnackPosition position = SnackPosition.BOTTOM,
  }) {
    Get.snackbar(
      title ?? '',
      message,
      snackPosition: position,
      backgroundColor: backgroundColor ?? AppColors.surface,
      colorText: textColor ?? AppColors.onSurface,
      duration: duration,
      margin: const EdgeInsets.all(AppConstants.defaultPadding),
      borderRadius: AppConstants.smallBorderRadius,
      icon: icon != null
          ? Icon(
              icon,
              color: textColor ?? AppColors.onSurface,
            )
          : null,
      shouldIconPulse: false,
      isDismissible: true,
      dismissDirection: DismissDirection.horizontal,
      mainButton: TextButton(
        onPressed: onActionPressed,
        child: Text(
          actionText,
          style: TextStyle(
            color: AppColors.primary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }
}

// Custom snackbar widget
class CustomSnackBarWidget extends StatelessWidget {
  final String title;
  final String message;
  final Color backgroundColor;
  final Color textColor;
  final IconData icon;
  final VoidCallback? onTap;

  const CustomSnackBarWidget({
    super.key,
    required this.title,
    required this.message,
    required this.backgroundColor,
    required this.textColor,
    required this.icon,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.defaultPadding),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.smallBorderRadius),
        child: Row(
          children: [
            Icon(
              icon,
              color: textColor,
              size: 24,
            ),
            
            const SizedBox(width: AppConstants.defaultPadding),
            
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title.isNotEmpty)
                    Text(
                      title,
                      style: Get.textTheme.titleSmall?.copyWith(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  
                  if (title.isNotEmpty && message.isNotEmpty)
                    const SizedBox(height: 4),
                  
                  if (message.isNotEmpty)
                    Text(
                      message,
                      style: Get.textTheme.bodyMedium?.copyWith(
                        color: textColor,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Snackbar types
enum SnackBarType {
  success,
  error,
  warning,
  info,
  loading,
  custom,
}

// Snackbar configuration
class SnackBarConfig {
  final String? title;
  final String message;
  final SnackBarType type;
  final Duration duration;
  final SnackPosition position;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final bool isDismissible;
  final VoidCallback? onTap;
  final String? actionText;
  final VoidCallback? onActionPressed;

  const SnackBarConfig({
    this.title,
    required this.message,
    this.type = SnackBarType.custom,
    this.duration = const Duration(seconds: 3),
    this.position = SnackPosition.BOTTOM,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.isDismissible = true,
    this.onTap,
    this.actionText,
    this.onActionPressed,
  });
}
