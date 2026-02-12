import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_constants.dart';
import 'helpers.dart';

class AppDialogs {
  // Confirmation Dialog
  static Future<bool> showConfirmationDialog({
    required String title,
    required String message,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    Color? confirmColor,
    Color? cancelColor,
  }) async {
    final result = await Get.dialog<bool>(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Get.back(result: false),
            style: TextButton.styleFrom(
              foregroundColor: cancelColor ?? Colors.grey,
            ),
            child: Text(cancelText),
          ),
          TextButton(
            onPressed: () => Get.back(result: true),
            style: TextButton.styleFrom(
              foregroundColor: confirmColor ?? Colors.blue,
            ),
            child: Text(confirmText),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    
    return result ?? false;
  }
  
  // Amount Input Dialog
  static Future<double?> showAmountInputDialog({
    String title = 'Enter Amount',
    String hintText = '0.00',
    double? initialAmount,
  }) async {
    final TextEditingController controller = TextEditingController(
      text: initialAmount?.toString() ?? '',
    );
    
    final result = await Get.dialog<double>(
      AlertDialog(
        title: Text(title),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: hintText,
            prefixText: '\$ ',
            border: const OutlineInputBorder(),
          ),
          onChanged: (value) {
            // Format the input
            final cleanValue = Helpers.cleanAmount(value);
            if (cleanValue != value) {
              controller.value = controller.value.copyWith(
                text: cleanValue,
                selection: TextSelection.collapsed(offset: cleanValue.length),
              );
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final amount = Helpers.parseDouble(controller.text);
              if (Helpers.isValidAmount(amount.toString())) {
                Get.back(result: amount);
              } else {
                Helpers.showErrorSnackBar('Please enter a valid amount');
              }
            },
            child: const Text('Confirm'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
    
    return result;
  }
  
  // NFC Status Dialog
  static void showNfcStatusDialog({
    required String status,
    required String message,
    bool isSuccess = false,
  }) {
    Get.dialog(
      AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              size: 48,
              color: isSuccess ? Colors.green : Colors.red,
            ),
            const SizedBox(height: 16),
            Text(
              status,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(message),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('OK'),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }
  
  // Payment Processing Dialog
  static void showPaymentProcessingDialog() {
    Get.dialog(
      const AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Processing payment...'),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }
  
  // Error Dialog
  static void showErrorDialog({
    required String title,
    required String message,
    String buttonText = 'OK',
    VoidCallback? onPressed,
  }) {
    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: onPressed ?? () => Get.back(),
            child: Text(buttonText),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }
  
  // Success Dialog
  static void showSuccessDialog({
    required String title,
    required String message,
    String buttonText = 'OK',
    VoidCallback? onPressed,
  }) {
    Get.dialog(
      AlertDialog(
        title: Text(title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle,
              size: 48,
              color: Colors.green,
            ),
            const SizedBox(height: 16),
            Text(message),
          ],
        ),
        actions: [
          TextButton(
            onPressed: onPressed ?? () => Get.back(),
            child: Text(buttonText),
          ),
        ],
      ),
      barrierDismissible: false,
    );
  }
  
  // Loading Dialog
  static void showLoadingDialog({String message = 'Loading...'}) {
    Get.dialog(
      AlertDialog(
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(message),
          ],
        ),
      ),
      barrierDismissible: false,
    );
  }
  
  // Hide any open dialog
  static void hideDialog() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }
}
