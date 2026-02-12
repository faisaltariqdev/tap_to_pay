import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../constants/app_constants.dart';

class Helpers {
  // Validation Helpers
  static bool isValidAmount(String amount) {
    if (amount.isEmpty) return false;
    
    try {
      final value = double.parse(amount);
      return value >= AppConstants.minAmount && value <= AppConstants.maxAmount;
    } catch (e) {
      return false;
    }
  }
  
  static bool isValidEmail(String email) {
    return GetUtils.isEmail(email);
  }
  
  static bool isValidPhone(String phone) {
    return GetUtils.isPhoneNumber(phone);
  }
  
  // Format Helpers
  static String formatAmount(String amount) {
    if (amount.isEmpty) return '';
    
    try {
      final value = double.parse(amount);
      return value.toStringAsFixed(2);
    } catch (e) {
      return amount;
    }
  }
  
  static String cleanAmount(String amount) {
    // Remove any non-numeric characters except decimal point
    return amount.replaceAll(RegExp(r'[^\d.]'), '');
  }
  
  // UI Helpers
  static void showLoadingDialog() {
    Get.dialog(
      const Center(
        child: CircularProgressIndicator(),
      ),
      barrierDismissible: false,
    );
  }
  
  static void hideLoadingDialog() {
    if (Get.isDialogOpen == true) {
      Get.back();
    }
  }
  
  static void showSuccessSnackBar(String message) {
    Get.snackbar(
      'Success',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
  
  static void showErrorSnackBar(String message) {
    Get.snackbar(
      'Error',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
  
  static void showWarningSnackBar(String message) {
    Get.snackbar(
      'Warning',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.orange,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
  
  static void showInfoSnackBar(String message) {
    Get.snackbar(
      'Info',
      message,
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.blue,
      colorText: Colors.white,
      duration: const Duration(seconds: 3),
    );
  }
  
  // Navigation Helpers
  static Future<T?> navigateTo<T>(String routeName, {dynamic arguments}) async {
    return Get.toNamed<T>(routeName, arguments: arguments);
  }
  
  static Future<T?> navigateAndReplace<T>(String routeName, {dynamic arguments}) async {
    return Get.offNamed<T>(routeName, arguments: arguments);
  }
  
  static void navigateBack<T>([T? result]) {
    Get.back<T>(result: result);
  }
  
  static void navigateBackUntil(String routeName) {
    Get.until((route) => route.settings.name == routeName);
  }
  
  static void navigateToRoot() {
    Get.until((route) => route.isFirst);
  }
  
  // Device Helpers
  static bool isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width > 600;
  }
  
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width <= 600;
  }
  
  // String Helpers
  static String capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1).toLowerCase();
  }
  
  static String truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
  
  // Number Helpers
  static String formatNumber(double number, {int decimals = 2}) {
    return number.toStringAsFixed(decimals);
  }
  
  static double parseDouble(String value, {double defaultValue = 0.0}) {
    try {
      return double.parse(value);
    } catch (e) {
      return defaultValue;
    }
  }
  
  static int parseInt(String value, {int defaultValue = 0}) {
    try {
      return int.parse(value);
    } catch (e) {
      return defaultValue;
    }
  }
}
