import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../app/themes/colors.dart';
import '../../../domain/entities/card_entity.dart';
import '../../../domain/repositories/incf_repository.dart';
import '../../../shared/services/nfc_service.dart';
import '../../../core/utils/helpers.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/values/strings.dart';

class NfcController extends GetxController {
  // Repository
  final INfcRepository _nfcRepository;

  // Constructor
  NfcController(this._nfcRepository);

  // Reactive variables
  final RxBool isNfcAvailable = false.obs;
  final RxBool isNfcEnabled = false.obs;
  final RxBool isScanning = false.obs;
  final RxString nfcStatus = 'Checking NFC...'.obs;
  final Rx<CardEntity?> detectedCard = Rx<CardEntity?>(null);
  final RxList<CardEntity> storedCards = <CardEntity>[].obs;
  final Rx<CardEntity?> defaultCard = Rx<CardEntity?>(null);
  final RxString errorMessage = ''.obs;

  // Stream subscriptions
  StreamSubscription<CardEntity?>? _cardSubscription;
  StreamSubscription<String>? _statusSubscription;

  @override
  void onInit() {
    super.onInit();
    _initializeNfc();
  }

  @override
  void onClose() {
    _cardSubscription?.cancel();
    _statusSubscription?.cancel();
    super.onClose();
  }

  /// Initialize NFC functionality
  Future<void> _initializeNfc() async {
    try {
      await _checkNfcAvailability();
      await _checkNfcEnabled();
      await _loadStoredCards();
      await _loadDefaultCard();
      _setupNfcListeners();
    } catch (e) {
      errorMessage.value = 'Failed to initialize NFC: ${e.toString()}';
      Helpers.showErrorSnackBar(errorMessage.value);
    }
  }

  /// Check NFC availability
  Future<void> _checkNfcAvailability() async {
    try {
      final available = await _nfcRepository.isNfcAvailable();
      isNfcAvailable.value = available;
      
      if (available) {
        nfcStatus.value = 'NFC Available';
      } else {
        nfcStatus.value = 'NFC Not Available';
        errorMessage.value = AppStrings.nfcNotSupported;
      }
    } catch (e) {
      isNfcAvailable.value = false;
      nfcStatus.value = 'NFC Error';
      errorMessage.value = 'NFC check failed: ${e.toString()}';
    }
  }

  /// Check NFC enabled status
  Future<void> _checkNfcEnabled() async {
    try {
      final enabled = await _nfcRepository.isNfcEnabled();
      isNfcEnabled.value = enabled;
      
      if (!enabled) {
        nfcStatus.value = 'NFC Disabled';
        errorMessage.value = AppStrings.nfcNotEnabled;
      }
    } catch (e) {
      isNfcEnabled.value = false;
      errorMessage.value = 'NFC enabled check failed: ${e.toString()}';
    }
  }

  /// Setup NFC listeners
  void _setupNfcListeners() {
    _cardSubscription = _nfcRepository.nfcCardStream.listen(
      (card) {
        if (card != null) {
          detectedCard.value = card;
          _onCardDetected(card);
        }
      },
      onError: (error) {
        errorMessage.value = 'NFC Card Error: ${error.toString()}';
        stopScanning();
        Helpers.showErrorSnackBar(errorMessage.value);
      },
    );

    _statusSubscription = _nfcRepository.nfcStatusStream.listen(
      (status) {
        nfcStatus.value = status;
      },
    );
  }

  /// Start NFC scanning
  Future<void> startScanning() async {
    if (!isNfcAvailable.value) {
      Helpers.showErrorSnackBar(AppStrings.nfcNotSupported);
      return;
    }

    if (!isNfcEnabled.value) {
      Helpers.showErrorSnackBar(AppStrings.nfcNotEnabled);
      return;
    }

    if (isScanning.value) {
      return; // Already scanning
    }

    try {
      isScanning.value = true;
      nfcStatus.value = AppStrings.nfcScanning;
      errorMessage.value = '';
      
      await _nfcRepository.startNfcSession();
      
      Helpers.showInfoSnackBar('NFC scanning started. Hold your card near the device.');
    } catch (e) {
      isScanning.value = false;
      nfcStatus.value = 'Scanning Failed';
      errorMessage.value = 'Failed to start NFC scanning: ${e.toString()}';
      Helpers.showErrorSnackBar(errorMessage.value);
    }
  }

  /// Stop NFC scanning
  Future<void> stopScanning() async {
    if (!isScanning.value) {
      return; // Not currently scanning
    }

    try {
      await _nfcRepository.stopNfcSession();
      isScanning.value = false;
      nfcStatus.value = 'NFC Ready';
      detectedCard.value = null;
    } catch (e) {
      isScanning.value = false;
      errorMessage.value = 'Failed to stop NFC scanning: ${e.toString()}';
    }
  }

  /// Handle card detection
  void _onCardDetected(CardEntity card) {
    try {
      nfcStatus.value = AppStrings.nfcCardDetected;
      Helpers.showSuccessSnackBar('Card detected: ${card.cardTypeDisplayName}');
      
      // Auto-stop scanning after card detection
      stopScanning();
    } catch (e) {
      errorMessage.value = 'Failed to process detected card: ${e.toString()}';
      Helpers.showErrorSnackBar(errorMessage.value);
    }
  }

  /// Read NFC card with timeout
  Future<CardEntity?> readCardWithTimeout() async {
    if (!isNfcAvailable.value || !isNfcEnabled.value) {
      throw Exception(AppStrings.nfcNotSupported);
    }

    try {
      isScanning.value = true;
      nfcStatus.value = AppStrings.nfcScanning;
      
      final card = await _nfcRepository.readNfcCard();
      
      if (card != null) {
        detectedCard.value = card;
        nfcStatus.value = AppStrings.nfcCardRead;
        Helpers.showSuccessSnackBar('Card read successfully');
      } else {
        nfcStatus.value = 'No card detected';
        Helpers.showWarningSnackBar('No card detected within timeout period');
      }
      
      return card;
    } catch (e) {
      nfcStatus.value = 'Card read failed';
      errorMessage.value = 'Failed to read card: ${e.toString()}';
      Helpers.showErrorSnackBar(errorMessage.value);
      rethrow;
    } finally {
      isScanning.value = false;
    }
  }

  /// Write data to NFC card
  Future<void> writeToCard(CardEntity card) async {
    if (!isNfcAvailable.value || !isNfcEnabled.value) {
      throw Exception(AppStrings.nfcNotSupported);
    }

    try {
      isScanning.value = true;
      nfcStatus.value = 'Writing to card...';
      
      await _nfcRepository.writeNfcCard(card);
      
      nfcStatus.value = 'Card written successfully';
      Helpers.showSuccessSnackBar('Card data written successfully');
    } catch (e) {
      nfcStatus.value = 'Card write failed';
      errorMessage.value = 'Failed to write to card: ${e.toString()}';
      Helpers.showErrorSnackBar(errorMessage.value);
      rethrow;
    } finally {
      isScanning.value = false;
    }
  }

  /// Load stored cards
  Future<void> _loadStoredCards() async {
    try {
      final cards = await _nfcRepository.getStoredCards();
      storedCards.value = cards;
    } catch (e) {
      errorMessage.value = 'Failed to load stored cards: ${e.toString()}';
    }
  }

  /// Load default card
  Future<void> _loadDefaultCard() async {
    try {
      final card = await _nfcRepository.getDefaultCard();
      defaultCard.value = card;
    } catch (e) {
      errorMessage.value = 'Failed to load default card: ${e.toString()}';
    }
  }

  /// Save card to storage
  Future<void> saveCard(CardEntity card) async {
    try {
      await _nfcRepository.saveCard(card);
      await _loadStoredCards();
      Helpers.showSuccessSnackBar('Card saved successfully');
    } catch (e) {
      errorMessage.value = 'Failed to save card: ${e.toString()}';
      Helpers.showErrorSnackBar(errorMessage.value);
    }
  }

  /// Delete card from storage
  Future<void> deleteCard(String cardId) async {
    try {
      await _nfcRepository.deleteCard(cardId);
      await _loadStoredCards();
      
      // If deleted card was default, clear default
      if (defaultCard.value?.id == cardId) {
        defaultCard.value = null;
      }
      
      Helpers.showSuccessSnackBar('Card deleted successfully');
    } catch (e) {
      errorMessage.value = 'Failed to delete card: ${e.toString()}';
      Helpers.showErrorSnackBar(errorMessage.value);
    }
  }

  /// Set default card
  Future<void> setDefaultCard(String cardId) async {
    try {
      await _nfcRepository.setDefaultCard(cardId);
      await _loadDefaultCard();
      Helpers.showSuccessSnackBar('Default card updated');
    } catch (e) {
      errorMessage.value = 'Failed to set default card: ${e.toString()}';
      Helpers.showErrorSnackBar(errorMessage.value);
    }
  }

  /// Refresh NFC status
  Future<void> refreshNfcStatus() async {
    await _checkNfcAvailability();
    await _checkNfcEnabled();
  }

  /// Clear error message
  void clearError() {
    errorMessage.value = '';
  }

  /// Reset NFC state
  void resetNfcState() {
    isScanning.value = false;
    detectedCard.value = null;
    nfcStatus.value = 'NFC Ready';
    errorMessage.value = '';
  }

  /// Get NFC status color
  Color getNfcStatusColor() {
    if (!isNfcAvailable.value) return AppColors.error;
    if (!isNfcEnabled.value) return AppColors.warning;
    if (isScanning.value) return AppColors.primary;
    return AppColors.success;
  }

  /// Get NFC status icon
  IconData getNfcStatusIcon() {
    if (!isNfcAvailable.value) return Icons.error;
    if (!isNfcEnabled.value) return Icons.warning;
    if (isScanning.value) return Icons.contactless;
    return Icons.contactless;
  }

  /// Check if NFC is ready for use
  bool get isNfcReady {
    return isNfcAvailable.value && isNfcEnabled.value && !isScanning.value;
  }

  /// Get formatted status message
  String get formattedStatus {
    if (!isNfcAvailable.value) return 'NFC Not Available';
    if (!isNfcEnabled.value) return 'NFC Disabled';
    if (isScanning.value) return 'Scanning for Cards...';
    return 'NFC Ready';
  }
}
