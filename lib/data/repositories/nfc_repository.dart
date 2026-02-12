import 'package:get/get.dart';
import '../../domain/entities/card_entity.dart';
import '../../domain/repositories/incf_repository.dart';
import '../models/nfc_card_model.dart';
import '../datasources/nfc_local_datasource.dart';

class NfcRepository implements INfcRepository {
  final NfcLocalDatasource _nfcDatasource;

  NfcRepository(this._nfcDatasource);

  @override
  Future<bool> isNfcAvailable() async {
    try {
      return await _nfcDatasource.isNfcAvailable();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<bool> isNfcEnabled() async {
    try {
      return await _nfcDatasource.isNfcEnabled();
    } catch (e) {
      return false;
    }
  }

  @override
  Future<void> startNfcSession() async {
    try {
      await _nfcDatasource.startNfcSession();
    } catch (e) {
      throw Exception('Failed to start NFC session: ${e.toString()}');
    }
  }

  @override
  Future<void> stopNfcSession() async {
    try {
      await _nfcDatasource.stopNfcSession();
    } catch (e) {
      throw Exception('Failed to stop NFC session: ${e.toString()}');
    }
  }

  @override
  Future<CardEntity?> readNfcCard() async {
    try {
      final cardData = await _nfcDatasource.readNfcCard();
      if (cardData != null) {
        return NfcCardModel.fromJson(cardData);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to read NFC card: ${e.toString()}');
    }
  }

  @override
  Future<void> writeNfcCard(CardEntity card) async {
    try {
      final cardModel = NfcCardModel.fromEntity(card);
      await _nfcDatasource.writeNfcCard(cardModel.toJson());
    } catch (e) {
      throw Exception('Failed to write NFC card: ${e.toString()}');
    }
  }

  @override
  Future<List<CardEntity>> getStoredCards() async {
    try {
      final cardsData = await _nfcDatasource.getStoredCards();
      return cardsData
          .map((cardData) => NfcCardModel.fromJson(cardData))
          .toList();
    } catch (e) {
      throw Exception('Failed to get stored cards: ${e.toString()}');
    }
  }

  @override
  Future<void> saveCard(CardEntity card) async {
    try {
      final cardModel = NfcCardModel.fromEntity(card);
      await _nfcDatasource.saveCard(cardModel.toJson());
    } catch (e) {
      throw Exception('Failed to save card: ${e.toString()}');
    }
  }

  @override
  Future<void> deleteCard(String cardId) async {
    try {
      await _nfcDatasource.deleteCard(cardId);
    } catch (e) {
      throw Exception('Failed to delete card: ${e.toString()}');
    }
  }

  @override
  Future<CardEntity?> getDefaultCard() async {
    try {
      final cardData = await _nfcDatasource.getDefaultCard();
      if (cardData != null) {
        return NfcCardModel.fromJson(cardData);
      }
      return null;
    } catch (e) {
      throw Exception('Failed to get default card: ${e.toString()}');
    }
  }

  @override
  Future<void> setDefaultCard(String cardId) async {
    try {
      await _nfcDatasource.setDefaultCard(cardId);
    } catch (e) {
      throw Exception('Failed to set default card: ${e.toString()}');
    }
  }

  @override
  Stream<CardEntity?> get nfcCardStream {
    return _nfcDatasource.nfcCardStream.map((cardData) {
      if (cardData != null) {
        return NfcCardModel.fromJson(cardData);
      }
      return null;
    });
  }

  @override
  Stream<String> get nfcStatusStream {
    return _nfcDatasource.nfcStatusStream;
  }
}
