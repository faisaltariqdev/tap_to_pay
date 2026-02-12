import 'dart:async';
import '../entities/card_entity.dart';

abstract class INfcRepository {
  /// Check if NFC is available on the device
  Future<bool> isNfcAvailable();

  /// Check if NFC is enabled on the device
  Future<bool> isNfcEnabled();

  /// Start an NFC session for reading/writing
  Future<void> startNfcSession();

  /// Stop the current NFC session
  Future<void> stopNfcSession();

  /// Read card data from an NFC tag
  /// Returns null if no card is detected
  Future<CardEntity?> readNfcCard();

  /// Write card data to an NFC tag
  Future<void> writeNfcCard(CardEntity card);

  /// Get all stored cards from local storage
  Future<List<CardEntity>> getStoredCards();

  /// Save a card to local storage
  Future<void> saveCard(CardEntity card);

  /// Delete a card from local storage
  Future<void> deleteCard(String cardId);

  /// Get the default card for payments
  Future<CardEntity?> getDefaultCard();

  /// Set a card as the default payment card
  Future<void> setDefaultCard(String cardId);

  /// Stream of NFC card data when a card is detected
  Stream<CardEntity?> get nfcCardStream;

  /// Stream of NFC status updates
  Stream<String> get nfcStatusStream;
}
