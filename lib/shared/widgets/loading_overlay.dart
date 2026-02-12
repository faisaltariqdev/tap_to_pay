import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../app/themes/colors.dart';
import '../../core/constants/app_constants.dart';

class LoadingOverlay extends StatelessWidget {
  final Widget child;
  final bool isLoading;
  final String? loadingText;
  final Color? backgroundColor;
  final Color? indicatorColor;
  final double? opacity;

  const LoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.loadingText,
    this.backgroundColor,
    this.indicatorColor,
    this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        child,
        if (isLoading) _buildLoadingOverlay(),
      ],
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: (backgroundColor ?? Colors.black).withOpacity(opacity ?? 0.5),
      child: Center(
        child: Container(
          padding: const EdgeInsets.all(AppConstants.largePadding),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  indicatorColor ?? AppColors.primary,
                ),
              ),
              
              if (loadingText != null) ...[
                const SizedBox(height: AppConstants.defaultPadding),
                Text(
                  loadingText!,
                  style: Get.textTheme.bodyMedium?.copyWith(
                    color: AppColors.onSurface,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// GetX-based loading overlay
class GetXLoadingOverlay extends StatelessWidget {
  final Widget child;
  final RxBool isLoading;
  final String? loadingText;
  final Color? backgroundColor;
  final Color? indicatorColor;
  final double? opacity;

  const GetXLoadingOverlay({
    super.key,
    required this.child,
    required this.isLoading,
    this.loadingText,
    this.backgroundColor,
    this.indicatorColor,
    this.opacity,
  });

  @override
  Widget build(BuildContext context) {
    return Obx(() => LoadingOverlay(
      isLoading: isLoading.value,
      loadingText: loadingText,
      backgroundColor: backgroundColor,
      indicatorColor: indicatorColor,
      opacity: opacity,
      child: child,
    ));
  }
}

// Full screen loading overlay
class FullScreenLoadingOverlay extends StatelessWidget {
  final bool isLoading;
  final String? loadingText;
  final Widget? child;

  const FullScreenLoadingOverlay({
    super.key,
    required this.isLoading,
    this.loadingText,
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    if (!isLoading) {
      return child ?? const SizedBox.shrink();
    }

    return Scaffold(
      backgroundColor: Colors.black.withOpacity(0.8),
      body: Center(
        child: Container(
          padding: const EdgeInsets.all(AppConstants.largePadding),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppConstants.defaultBorderRadius),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 16,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
              ),
              
              if (loadingText != null) ...[
                const SizedBox(height: AppConstants.defaultPadding),
                Text(
                  loadingText!,
                  style: Get.textTheme.bodyLarge?.copyWith(
                    color: AppColors.onSurface,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

// Custom loading indicator
class CustomLoadingIndicator extends StatelessWidget {
  final double? size;
  final Color? color;
  final double strokeWidth;
  final String? text;

  const CustomLoadingIndicator({
    super.key,
    this.size,
    this.color,
    this.strokeWidth = 4.0,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: size ?? 40,
          height: size ?? 40,
          child: CircularProgressIndicator(
            strokeWidth: strokeWidth,
            valueColor: AlwaysStoppedAnimation<Color>(
              color ?? AppColors.primary,
            ),
          ),
        ),
        
        if (text != null) ...[
          const SizedBox(height: AppConstants.defaultPadding),
          Text(
            text!,
            style: Get.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}

// Linear loading indicator
class LinearLoadingIndicator extends StatelessWidget {
  final double? value;
  final Color? backgroundColor;
  final Color? valueColor;
  final double height;
  final String? text;

  const LinearLoadingIndicator({
    super.key,
    this.value,
    this.backgroundColor,
    this.valueColor,
    this.height = 4.0,
    this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (text != null) ...[
          Text(
            text!,
            style: Get.textTheme.bodyMedium?.copyWith(
              color: AppColors.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: AppConstants.smallPadding),
        ],
        
        LinearProgressIndicator(
          value: value,
          backgroundColor: backgroundColor ?? AppColors.surfaceVariant,
          valueColor: AlwaysStoppedAnimation<Color>(
            valueColor ?? AppColors.primary,
          ),
          minHeight: height,
        ),
      ],
    );
  }
}
