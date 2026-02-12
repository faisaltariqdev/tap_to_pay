import 'package:get/get.dart';
import '../../../shared/services/storage_service.dart';
import '../../../shared/services/nfc_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/utils/dialogs.dart';
import '../../../core/utils/extensions.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/constants/payment_constants.dart';
import '../../../core/values/strings.dart';
import '../../../app/routes/app_routes.dart';

class HomeController extends GetxController {
  // Services
  final StorageService _storageService;
  final NfcService _nfcService = Get.find<NfcService>();

  // Constructor
  HomeController(this._storageService);

  // Reactive variables
  final RxString amount = ''.obs;
  final RxBool isLoading = false.obs;
  final RxBool isNfcAvailable = false.obs;
  final RxString lastAmount = ''.obs;
  final Rx<Map<String, dynamic>?> detectedCard = Rx<Map<String, dynamic>?>(null);

  // Getters
  String get formattedAmount => amount.value.formatCurrency();
  bool get isAmountValid => amount.value.isValidAmount();
  double? get amountValue => Helpers.parseDouble(amount.value);

  @override
  void onInit() {
    super.onInit();
    _initializeController();
  }

  /// Initialize controller
  void _initializeController() {
    _loadLastAmount();
    _checkNfcAvailability();
    _setupNfcListeners();
  }

  /// Load last entered amount from storage
  void _loadLastAmount() {
    final lastAmountValue = _storageService.getLastAmount();
    if (lastAmountValue != null) {
      lastAmount.value = lastAmountValue.toString();
      amount.value = lastAmountValue.toString();
    }
  }

  /// Check NFC availability
  void _checkNfcAvailability() {
    isNfcAvailable.value = _nfcService.isNfcAvailable.value;
  }

  /// Setup NFC listeners
  void _setupNfcListeners() {
    // Listen to NFC service real card data
    _nfcService.realCardStream.listen((cardData) {
      if (cardData != null) {
        detectedCard.value = cardData;
        Helpers.showSuccessSnackBar('Card detected: ${cardData['cardType'] ?? 'Unknown'}');
      }
    });
  }

  /// Update amount input
  void updateAmount(String value) {
    // Clean the input (remove non-numeric characters except decimal point)
    final cleanedValue = Helpers.cleanAmount(value);
    
    // Limit the length
    if (cleanedValue.length <= AppConstants.maxAmountLength) {
      amount.value = cleanedValue;
    }
  }

  /// Clear amount
  void clearAmount() {
    amount.value = '';
  }

  /// Set amount from quick selection
  void setQuickAmount(double quickAmount) {
    amount.value = quickAmount.toString();
  }

  /// Validate amount
  bool validateAmount() {
    if (amount.value.isEmpty) {
      Helpers.showErrorSnackBar(AppStrings.pleaseEnterAmount);
      return false;
    }

    final amountValue = Helpers.parseDouble(amount.value);
    
    if (amountValue < PaymentConstants.minAmount) {
      Helpers.showErrorSnackBar(AppStrings.amountTooSmall);
      return false;
    }

    if (amountValue > PaymentConstants.maxAmount) {
      Helpers.showErrorSnackBar(AppStrings.amountTooLarge);
      return false;
    }

    return true;
  }

  /// Save current amount for next time
  void _saveCurrentAmount() {
    final amountValue = Helpers.parseDouble(amount.value);
    if (amountValue > 0) {
      _storageService.storeLastAmount(amountValue);
    }
  }

  /// Navigate to payment screen
  void navigateToPayment() {
    if (!validateAmount()) {
      return;
    }

    _saveCurrentAmount();
    
    final amountValue = Helpers.parseDouble(amount.value);
    
    Get.toNamed(
      Routes.PAYMENT,
      arguments: {
        'amount': amountValue,
        'currency': PaymentConstants.defaultCurrency,
      },
    );
  }

  /// Show amount input dialog
  void showAmountDialog() async {
    final enteredAmount = await AppDialogs.showAmountInputDialog(
      initialAmount: amountValue,
    );
    if (enteredAmount != null) {
      amount.value = enteredAmount.toString();
    }
  }

  /// Quick amount buttons
  final List<double> quickAmounts = [5.0, 10.0, 20.0, 50.0, 100.0];

  /// Format amount for display
  String formatAmountForDisplay(String value) {
    if (value.isEmpty) return '';
    
    final amountValue = Helpers.parseDouble(value);
    return amountValue.formatCurrency();
  }

  /// Get amount suggestions based on last amount
  List<double> getAmountSuggestions() {
    final currentAmount = amountValue ?? 0;
    final suggestions = <double>[];
    
    // Add current amount if valid
    if (currentAmount > 0) {
      suggestions.add(currentAmount);
    }
    
    // Add quick amounts
    suggestions.addAll(quickAmounts);
    
    // Remove duplicates and sort
    return suggestions.toSet().toList()..sort();
  }

  /// Clear detected card
  void clearDetectedCard() {
    detectedCard.value = null;
  }

  /// Simulate card detection for testing
  void simulateCardDetection() {
    _nfcService.simulateRealCardDetection();
  }

  /// Reset to default state
  void reset() {
    amount.value = '';
    isLoading.value = false;
    detectedCard.value = null;
  }

  /// Handle back button
  bool onWillPop() {
    // Allow back navigation
    return true;
  }

  @override
  void onClose() {
    super.onClose();
  }
}

