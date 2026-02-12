import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

// String Extensions
extension StringExtensions on String {
  bool get isNullOrEmpty => isEmpty;
  
  bool get isNotNullOrEmpty => !isEmpty;
  
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
  
  String formatCurrency({String symbol = '\$'}) {
    try {
      final amount = double.parse(this);
      return NumberFormat.currency(symbol: symbol, decimalDigits: 2).format(amount);
    } catch (e) {
      return '$symbol$this';
    }
  }
  
  bool isValidAmount() {
    try {
      final amount = double.parse(this);
      return amount > 0 && amount <= 999999.99;
    } catch (e) {
      return false;
    }
  }
}

// Double Extensions
extension DoubleExtensions on double {
  String formatCurrency({String symbol = '\$'}) {
    return NumberFormat.currency(symbol: symbol, decimalDigits: 2).format(this);
  }
  
  int toCents() {
    return (this * 100).round();
  }
}

// Int Extensions
extension IntExtensions on int {
  double fromCents() {
    return this / 100.0;
  }
  
  String formatCurrency({String symbol = '\$'}) {
    return NumberFormat.currency(symbol: symbol, decimalDigits: 2).format(fromCents());
  }
}

// DateTime Extensions
extension DateTimeExtensions on DateTime {
  String formatDate({String pattern = 'MMM dd, yyyy'}) {
    return DateFormat(pattern).format(this);
  }
  
  String formatTime({String pattern = 'HH:mm'}) {
    return DateFormat(pattern).format(this);
  }
  
  String formatDateTime({String pattern = 'MMM dd, yyyy HH:mm'}) {
    return DateFormat(pattern).format(this);
  }
}

// BuildContext Extensions
extension BuildContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  
  TextTheme get textTheme => theme.textTheme;
  
  ColorScheme get colorScheme => theme.colorScheme;
  
  Size get screenSize => MediaQuery.of(this).size;
  
  double get screenWidth => screenSize.width;
  
  double get screenHeight => screenSize.height;
  
  EdgeInsets get padding => MediaQuery.of(this).padding;
  
  bool get isTablet => screenWidth > 600;
  
  bool get isMobile => screenWidth <= 600;
  
  void showSnackBar(String message, {Color? backgroundColor, Duration? duration}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: backgroundColor,
        duration: duration ?? const Duration(seconds: 3),
      ),
    );
  }
}
