import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../app/themes/colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/helpers.dart';

class AmountInput extends StatefulWidget {
  final Function(String) onAmountChanged;
  final String initialAmount;
  final String? hintText;
  final bool enabled;
  final bool autoFocus;

  const AmountInput({
    super.key,
    required this.onAmountChanged,
    this.initialAmount = '',
    this.hintText,
    this.enabled = true,
    this.autoFocus = false,
  });

  @override
  State<AmountInput> createState() => _AmountInputState();
}

class _AmountInputState extends State<AmountInput> {
  late TextEditingController _controller;
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialAmount);
    _focusNode = FocusNode();

    _focusNode.addListener(() {
      setState(() {
        _isFocused = _focusNode.hasFocus;
      });
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8), // Adjusted to be less rounded
        border: Border.all(
          color: _isFocused ? AppColors.primary : Colors.grey.withOpacity(0.5), // Adjusted color and opacity
          width: _isFocused ? 2 : 1, // Border size when focused vs unfocused
        ),
        color: AppColors.surfaceVariant.withOpacity(0.5),
      ),
      child: TextField(
        controller: _controller,
        focusNode: _focusNode,
        enabled: widget.enabled,
        autofocus: widget.autoFocus,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
          LengthLimitingTextInputFormatter(AppConstants.maxAmountLength),
          _AmountInputFormatter(),
        ],
        style: Get.textTheme.bodyLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: AppColors.onSurface,
        ),
        decoration: InputDecoration(
          hintText: widget.hintText ?? '\$0.00',
          hintStyle: Get.textTheme.bodyLarge?.copyWith(
            fontWeight: FontWeight.bold,
            color: AppColors.onSurface.withOpacity(0.5),
          ),
          prefixIcon: Container(
            padding: const EdgeInsets.all(8),
            child: Icon(
              Icons.attach_money,
              color: _isFocused ? AppColors.primary : AppColors.onSurface.withOpacity(0.5),
              size: 24,
            ),
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 12,
          ),
          suffixIcon: _controller.text.isNotEmpty
              ? IconButton(
            icon: Icon(
              Icons.clear,
              color: AppColors.onSurface.withOpacity(0.5),
            ),
            onPressed: _clearAmount,
          )
              : null,
        ),
        onChanged: (value) {
          widget.onAmountChanged(value);
          setState(() {}); // Update suffix icon visibility
        },
        onTap: () {
          // Move cursor to end when tapped
          _controller.selection = TextSelection.fromPosition(
            TextPosition(offset: _controller.text.length),
          );
        },
      ),
    );
  }

  void _clearAmount() {
    _controller.clear();
    widget.onAmountChanged('');
    setState(() {});
  }
}

class _AmountInputFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue,
      TextEditingValue newValue,
      ) {
    // Allow empty string
    if (newValue.text.isEmpty) {
      return newValue;
    }

    // Clean the input (remove any non-numeric characters except decimal point)
    String cleaned = newValue.text.replaceAll(RegExp(r'[^\d.]'), '');

    // Ensure only one decimal point
    List<String> parts = cleaned.split('.');
    if (parts.length > 2) {
      cleaned = '${parts[0]}.${parts.sublist(1).join()}';
    }

    // Limit decimal places to 2
    if (parts.length == 2 && parts[1].length > 2) {
      cleaned = '${parts[0]}.${parts[1].substring(0, 2)}';
    }

    // Ensure it doesn't start with decimal point
    if (cleaned.startsWith('.')) {
      cleaned = '0$cleaned';
    }

    // Validate amount
    try {
      final amount = double.parse(cleaned);
      if (amount > AppConstants.maxAmount) {
        cleaned = AppConstants.maxAmount.toString();
      }
    } catch (e) {
      // If parsing fails, return old value
      return oldValue;
    }

    // Create new cursor position
    int cursorPosition = newValue.selection.baseOffset;
    if (cleaned.length != newValue.text.length) {
      cursorPosition = cleaned.length;
    }

    return TextEditingValue(
      text: cleaned,
      selection: TextSelection.collapsed(offset: cursorPosition),
    );
  }
}


