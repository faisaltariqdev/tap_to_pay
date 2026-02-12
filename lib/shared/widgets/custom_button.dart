import 'package:flutter/material.dart';
import '../../app/themes/colors.dart';
import '../../core/constants/app_constants.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool enabled;
  final IconData? icon;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double? width;
  final double? height;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final ButtonType type;
  final bool fullWidth;

  const CustomButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isLoading = false,
    this.enabled = true,
    this.icon,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.width,
    this.height,
    this.padding,
    this.borderRadius,
    this.type = ButtonType.primary,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final isButtonEnabled = enabled && !isLoading && onPressed != null;

    return SizedBox(
      width: fullWidth ? double.infinity : width,
      height: height ?? 48,
      child: _buildButton(isButtonEnabled),
    );
  }

  Widget _buildButton(bool isButtonEnabled) {
    switch (type) {
      case ButtonType.primary:
        return _buildElevatedButton(isButtonEnabled);
      case ButtonType.secondary:
        return _buildOutlinedButton(isButtonEnabled);
      case ButtonType.text:
        return _buildTextButton(isButtonEnabled);
      case ButtonType.icon:
        return _buildIconButton(isButtonEnabled);
    }
  }

  Widget _buildElevatedButton(bool isButtonEnabled) {
    return ElevatedButton(
      onPressed: isButtonEnabled ? onPressed : null,
      style: ElevatedButton.styleFrom(
        backgroundColor: backgroundColor ?? AppColors.primary,
        foregroundColor: textColor ?? AppColors.onPrimary,
        elevation: isButtonEnabled ? 2 : 0,
        padding: padding ?? const EdgeInsets.symmetric(
          horizontal: AppConstants.defaultPadding,
          vertical: AppConstants.smallPadding,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(AppConstants.smallBorderRadius),
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildOutlinedButton(bool isButtonEnabled) {
    return OutlinedButton(
      onPressed: isButtonEnabled ? onPressed : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: textColor ?? AppColors.primary,
        side: BorderSide(
          color: borderColor ?? AppColors.primary,
          width: 1,
        ),
        padding: padding ?? const EdgeInsets.symmetric(
          horizontal: AppConstants.defaultPadding,
          vertical: AppConstants.smallPadding,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(AppConstants.smallBorderRadius),
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildTextButton(bool isButtonEnabled) {
    return TextButton(
      onPressed: isButtonEnabled ? onPressed : null,
      style: TextButton.styleFrom(
        foregroundColor: textColor ?? AppColors.primary,
        padding: padding ?? const EdgeInsets.symmetric(
          horizontal: AppConstants.defaultPadding,
          vertical: AppConstants.smallPadding,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(AppConstants.smallBorderRadius),
        ),
      ),
      child: _buildButtonContent(),
    );
  }

  Widget _buildIconButton(bool isButtonEnabled) {
    return IconButton(
      onPressed: isButtonEnabled ? onPressed : null,
      icon: Icon(icon ?? Icons.help),
      style: IconButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: textColor,
        padding: padding ?? const EdgeInsets.all(AppConstants.smallPadding),
        shape: RoundedRectangleBorder(
          borderRadius: borderRadius ?? BorderRadius.circular(AppConstants.smallBorderRadius),
        ),
      ),
    );
  }

  Widget _buildButtonContent() {
    if (isLoading) {
      return SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation<Color>(
            _getProgressIndicatorColor(),
          ),
        ),
      );
    }

    if (icon != null && type != ButtonType.icon) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: 8),
          Text(text),
        ],
      );
    }

    return Text(text);
  }

  Color _getProgressIndicatorColor() {
    switch (type) {
      case ButtonType.primary:
        return textColor ?? AppColors.onPrimary;
      case ButtonType.secondary:
        return textColor ?? AppColors.primary;
      case ButtonType.text:
        return textColor ?? AppColors.primary;
      case ButtonType.icon:
        return textColor ?? AppColors.primary;
    }
  }
}

enum ButtonType {
  primary,
  secondary,
  text,
  icon,
}

// Predefined button variants
class PrimaryButton extends CustomButton {
  const PrimaryButton({
    super.key,
    required super.text,
    super.onPressed,
    super.isLoading = false,
    super.enabled = true,
    super.icon,
    super.width,
    super.height,
    super.fullWidth = false,
  }) : super(type: ButtonType.primary);
}

class SecondaryButton extends CustomButton {
  const SecondaryButton({
    super.key,
    required super.text,
    super.onPressed,
    super.isLoading = false,
    super.enabled = true,
    super.icon,
    super.width,
    super.height,
    super.fullWidth = false,
  }) : super(type: ButtonType.secondary);
}

class CustomTextButton extends CustomButton {
  const CustomTextButton({
    super.key,
    required super.text,
    super.onPressed,
    super.isLoading = false,
    super.enabled = true,
    super.icon,
    super.width,
    super.height,
    super.fullWidth = false,
  }) : super(type: ButtonType.text);
}

class CustomIconButton extends CustomButton {
  const CustomIconButton({
    super.key,
    required IconData super.icon,
    super.onPressed,
    super.isLoading = false,
    super.enabled = true,
    super.width,
    super.height,
    super.backgroundColor,
    super.textColor,
    super.borderRadius,
  }) : super(
    type: ButtonType.icon,
    text: '', // Empty text for icon-only button
  );
}

// Specialized buttons
class SuccessButton extends CustomButton {
  const SuccessButton({
    super.key,
    required super.text,
    super.onPressed,
    super.isLoading = false,
    super.enabled = true,
    super.icon,
    super.width,
    super.height,
    super.fullWidth = false,
  }) : super(
    type: ButtonType.primary,
    backgroundColor: AppColors.success,
    textColor: AppColors.onPrimary,
  );
}

class ErrorButton extends CustomButton {
  const ErrorButton({
    super.key,
    required super.text,
    super.onPressed,
    super.isLoading = false,
    super.enabled = true,
    super.icon,
    super.width,
    super.height,
    super.fullWidth = false,
  }) : super(
    type: ButtonType.primary,
    backgroundColor: AppColors.error,
    textColor: AppColors.onPrimary,
  );
}

class WarningButton extends CustomButton {
  const WarningButton({
    super.key,
    required super.text,
    super.onPressed,
    super.isLoading = false,
    super.enabled = true,
    super.icon,
    super.width,
    super.height,
    super.fullWidth = false,
  }) : super(
    type: ButtonType.primary,
    backgroundColor: AppColors.warning,
    textColor: AppColors.onPrimary,
  );
}