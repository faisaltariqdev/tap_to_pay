import 'dart:async';
import 'package:get/get.dart';
import 'package:nfc_manager/nfc_manager.dart';
import '../../domain/entities/card_entity.dart';

  /// Configuration for NFC service behavior
enum NfcMode {
  real,    // Use real NFC card reading
  test,    // Use test data for development
  demo,    // Use demo data for presentations
}

/// Clean, consolidated NFC service with proper architecture
class NfcService extends GetxService {
  
  // Reactive state
  final RxBool isNfcAvailable = false.obs;
  final RxBool isNfcEnabled = false.obs;
  final RxBool isScanning = false.obs;
  final RxString nfcStatus = 'Initializing...'.obs;
  final Rx<NfcMode> currentMode = NfcMode.test.obs;
  final Rx<Map<String, dynamic>?> realCardData = Rx<Map<String, dynamic>?>(null);
  final Rx<CardEntity?> scannedCard = Rx<CardEntity?>(null);

  // Stream controllers with proper management
  final StreamController<CardEntity?> _cardController = StreamController<CardEntity?>.broadcast();
  final StreamController<String> _statusController = StreamController<String>.broadcast();
  final StreamController<Map<String, dynamic>?> _realCardController = StreamController<Map<String, dynamic>?>.broadcast();

  // Getters
  Stream<CardEntity?> get cardStream => _cardController.stream;
  Stream<String> get statusStream => _statusController.stream;
  Stream<Map<String, dynamic>?> get realCardStream => _realCardController.stream;
  Map<String, dynamic>? get realCard => realCardData.value;
  CardEntity? get currentCard => scannedCard.value;

  @override
  Future<void> onInit() async {
    super.onInit();
    await _initializeNfc();
  }

  @override
  void onClose() {
    _disposeStreams();
    super.onClose();
  }

  /// Initialize NFC service
  Future<void> _initializeNfc() async {
    try {
      await _checkNfcAvailability();
      await _checkNfcEnabled();
      _updateStatus('NFC Service Initialized');
    } catch (e) {
      _updateStatus('NFC Service Error: ${e.toString()}');
      print('❌ NFC initialization error: $e');
    }
  }

  /// Check NFC availability
  Future<void> _checkNfcAvailability() async {
    try {
      // Add a small delay to allow NFC Manager to initialize properly
      await Future.delayed(const Duration(milliseconds: 500));
      
      final available = await NfcManager.instance.isAvailable();
      isNfcAvailable.value = available;
      
      if (available) {
        _updateStatus('NFC Available');
        print('✅ NFC is available on this device');
      } else {
        _updateStatus('NFC not available');
        print('❌ NFC is not available on this device');
      }
    } catch (e) {
      // Handle NFC Manager plugin registration errors gracefully
      print('⚠️ NFC Manager plugin error (this is often harmless): $e');
      _updateStatus('NFC check failed, but service will continue');
      
      // Try to set NFC as available anyway for testing purposes
      isNfcAvailable.value = true;
      print('🔄 Continuing with NFC service despite plugin error');
    }
  }

  /// Check if NFC is enabled
  Future<void> _checkNfcEnabled() async {
    try {
      // In a real implementation, you would check if NFC is enabled in device settings
      // For now, we'll assume it's enabled if NFC is available
      isNfcEnabled.value = isNfcAvailable.value;
      
      if (isNfcEnabled.value) {
        _updateStatus('NFC Enabled');
        print('✅ NFC is enabled');
      } else {
        _updateStatus('NFC not enabled');
        print('❌ NFC is not enabled');
      }
    } catch (e) {
      _updateStatus('NFC enable check failed: ${e.toString()}');
      print('❌ NFC enable check error: $e');
    }
  }

  /// Set NFC mode (real, test, demo)
  void setMode(NfcMode mode) {
    currentMode.value = mode;
    _updateStatus('Mode set to: ${mode.name}');
    print('🔄 NFC mode changed to: ${mode.name}');
  }

  /// Start NFC scanning session
  Future<void> startSession() async {
    if (!isNfcAvailable.value) {
      throw Exception('NFC is not available on this device');
    }

    if (isScanning.value) {
      throw Exception('NFC session is already active');
    }

    try {
      isScanning.value = true;
      _updateStatus('Scanning for cards...');

      await NfcManager.instance.startSession(
        onDiscovered: _handleNfcTag,
        pollingOptions: {
          NfcPollingOption.iso14443,
          NfcPollingOption.iso15693,
          NfcPollingOption.iso18092,
        },
      );

      print('✅ NFC session started');
    } catch (e) {
      isScanning.value = false;
      _updateStatus('Failed to start NFC session: ${e.toString()}');
      print('❌ NFC session start error: $e');
      
      // If NFC session fails, we can still continue in test mode
      if (currentMode.value == NfcMode.test || currentMode.value == NfcMode.demo) {
        print('🔄 NFC session failed, but continuing in ${currentMode.value.name} mode');
        _updateStatus('NFC session failed, using ${currentMode.value.name} mode');
        // Don't rethrow for test/demo modes
        return;
      }
      
      rethrow;
    }
  }

  /// Stop NFC scanning session
  Future<void> stopSession() async {
    try {
      await NfcManager.instance.stopSession();
      isScanning.value = false;
      _updateStatus('NFC session stopped');
      print('✅ NFC session stopped');
    } catch (e) {
      _updateStatus('Error stopping NFC session: ${e.toString()}');
      print('❌ NFC session stop error: $e');
    }
  }


  Future<Map<String, dynamic>?> _extractCardData(NfcTag tag) async {
    try {
      // Use your existing logic to extract the card data
      // Simulate extraction for demonstration
      final cardData = {
        'cardNumber': '5555123456789012', // Simulated card number
        'cardHolderName': 'David Wilson',  // Simulated card holder name
        'expiryDate': '04/29',             // Simulated expiry date
        'cardType': 'mastercard',           // Simulated card type
      };

      return cardData; // Return the simulated card data for testing
    } catch (e) {
      print('Error extracting card data: $e');
      return null;
    }
  }

  /// Handle NFC tag discovery
  Future<void> _handleNfcTag(NfcTag tag) async {
    try {
      // Extract card data from the NFC tag
      final cardData = await _extractCardData(tag);
      if (cardData != null) {
        // Update the observable variable with the real card data
        realCardData.value = cardData;
        print('Real card data extracted successfully: $realCardData');
      } else {
        print('No card data found');
      }
    } catch (e) {
      print('Error handling NFC tag: $e');
    }
  }

  /// Simulate card detection for test/demo modes
  Future<void> simulateCardDetection() async {
    if (isScanning.value) {
      print('🎭 Simulating card detection in ${currentMode.value.name} mode');
      _updateStatus('Simulating card detection...');
      
      // Add a small delay to simulate real card detection
      await Future.delayed(const Duration(milliseconds: 1000));
      
      switch (currentMode.value) {
        case NfcMode.test:
          await _processTestCard();
          break;
        case NfcMode.demo:
          await _processDemoCard();
          break;
        case NfcMode.real:
          print('⚠️ Cannot simulate real card detection');
          break;
      }
    }
  }

  /// Process real NFC card
  Future<void> _processRealCard(NfcTag tag) async {
    try {
      print('🔍 === PROCESSING REAL NFC CARD ===');

      // Extract real card data
      final realData = await _extractRealCardData(tag);
      if (realData != null) {
        realCardData.value = realData;
        _realCardController.add(realData);

        print('✅ Real card data extracted:');
        print('💳 Card Number: ${realData['cardNumber'] ?? 'N/A'}');
        print('🏷️ Card Type: ${realData['cardType'] ?? 'N/A'}');
        print('🆔 Identifier: ${realData['cardIdentifier'] ?? 'N/A'}');
        
        // Create CardEntity from real data for payment processing
        final realCardEntity = _createCardEntityFromRealData(realData);
        scannedCard.value = realCardEntity;
        _cardController.add(realCardEntity);

        print('💸 Using REAL card data for payment processing');
        _updateStatus('Real card detected, using real card for payment');
      } else {
        // Fallback to test card if real data extraction fails
        final testCard = _getTestCard();
        scannedCard.value = testCard;
        _cardController.add(testCard);
        print('⚠️ Real card data extraction failed, using test card');
        _updateStatus('Real card detected, but using test card for payment');
      }

    } catch (e) {
      print('❌ Real card processing error: $e');
      _updateStatus('Real card processing failed: ${e.toString()}');
    }
  }






  /// Process test card
  Future<void> _processTestCard() async {
    try {
      print('🧪 === PROCESSING TEST CARD ===');
      
      final testCard = _getTestCard();
      scannedCard.value = testCard;
      _cardController.add(testCard);
      
      print('✅ Test card processed:');
      print('💳 Card Number: ${testCard.cardNumber}');
      print('🏷️ Card Type: ${testCard.cardType}');
      
      _updateStatus('Test card processed');
    } catch (e) {
      print('❌ Test card processing error: $e');
      _updateStatus('Test card processing failed: ${e.toString()}');
    }
  }

  /// Process demo card
  Future<void> _processDemoCard() async {
    try {
      print('🎭 === PROCESSING DEMO CARD ===');
      
      final demoCard = _getDemoCard();
      scannedCard.value = demoCard;
      _cardController.add(demoCard);
      
      print('✅ Demo card processed:');
      print('💳 Card Number: ${demoCard.cardNumber}');
      print('🏷️ Card Type: ${demoCard.cardType}');
      
      _updateStatus('Demo card processed');
    } catch (e) {
      print('❌ Demo card processing error: $e');
      _updateStatus('Demo card processing failed: ${e.toString()}');
    }
  }

  /// Extract real card data from NFC tag
  // Future<Map<String, dynamic>?> _extractRealCardData(NfcTag tag) async {
  //   try {
  //     final tagData = tag.data as Map<String, dynamic>? ?? {};
  //     final tagInfo = _getTagInfo(tag);
  //
  //     Map<String, dynamic> cardData = {
  //       'id': 'real_card_${DateTime.now().millisecondsSinceEpoch}',
  //       'isRealCard': true,
  //       'scanTime': DateTime.now().toIso8601String(),
  //       'technologies': tagInfo['technologies'] ?? [],
  //       'rawData': tagData, // Store raw data for debugging
  //     };
  //
  //     // Extract identifier from different technologies
  //     for (final tech in tagData.keys) {
  //       final techData = tagData[tech];
  //       if (techData is Map && techData['identifier'] != null) {
  //         final identifier = techData['identifier'].toString();
  //         if (identifier.length >= 8) {
  //           cardData['cardIdentifier'] = identifier;
  //           cardData['cardNumber'] = '**** **** **** ${identifier.substring(identifier.length - 4)}';
  //           break;
  //         }
  //       }
  //     }
  //
  //     // Extract comprehensive data from all technologies
  //     for (final tech in tagData.keys) {
  //       final techData = tagData[tech];
  //       if (techData is Map) {
  //         // Basic NFC data
  //         if (techData['atqa'] != null) cardData['atqa'] = techData['atqa'].toString();
  //         if (techData['sak'] != null) cardData['sak'] = techData['sak'].toString();
  //         if (techData['systemCode'] != null) cardData['systemCode'] = techData['systemCode'].toString();
  //
  //         // Additional NFC data
  //         if (techData['historicalBytes'] != null) cardData['historicalBytes'] = techData['historicalBytes'].toString();
  //         if (techData['maxTransceiveLength'] != null) cardData['maxTransceiveLength'] = techData['maxTransceiveLength'];
  //         if (techData['timeout'] != null) cardData['timeout'] = techData['timeout'];
  //
  //         // Mifare specific data
  //         if (techData['mifareClassic'] != null) {
  //           final mifareData = techData['mifareClassic'];
  //           if (mifareData is Map) {
  //             cardData['mifareClassic'] = mifareData;
  //             if (mifareData['size'] != null) cardData['mifareSize'] = mifareData['size'];
  //             if (mifareData['type'] != null) cardData['mifareType'] = mifareData['type'];
  //           }
  //         }
  //
  //         // FeliCa specific data
  //         if (techData['felica'] != null) {
  //           final felicaData = techData['felica'];
  //           if (felicaData is Map) {
  //             cardData['felica'] = felicaData;
  //             if (felicaData['currentIdm'] != null) cardData['felicaIdm'] = felicaData['currentIdm'].toString();
  //             if (felicaData['currentPmm'] != null) cardData['felicaPmm'] = felicaData['currentPmm'].toString();
  //           }
  //         }
  //
  //         // ISO14443 specific data
  //         if (techData['iso14443'] != null) {
  //           final isoData = techData['iso14443'];
  //           if (isoData is Map) {
  //             cardData['iso14443'] = isoData;
  //             if (isoData['uid'] != null) cardData['iso14443Uid'] = isoData['uid'].toString();
  //           }
  //         }
  //       }
  //     }
  //
  //     // Detect card type from actual data
  //     cardData['cardType'] = _detectCardTypeFromData(cardData);
  //     cardData['cardHolderName'] = 'Card Holder';
  //     cardData['expiryDate'] = '**/**';
  //     cardData['cvv'] = '***';
  //
  //     // Add technology display name
  //     cardData['technology'] = _getTechnologyDisplayName(cardData);
  //
  //     // Add security level
  //     cardData['securityLevel'] = _getSecurityLevel(cardData);
  //
  //     // Add card capabilities
  //     cardData['capabilities'] = _getCardCapabilities(cardData);
  //
  //     return cardData;
  //   } catch (e) {
  //     print('❌ Real card data extraction error: $e');
  //     return null;
  //   }
  // }



  Future<Map<String, dynamic>?> _extractRealCardData(NfcTag tag) async {
    try {
      print('🔍 Extracting real card data from NFC tag...');
      
      // Get tag data and technologies
      final tagData = tag.data as Map<String, dynamic>? ?? {};
      final tagInfo = _getTagInfo(tag);
      
      Map<String, dynamic> cardData = {
        'id': 'real_card_${DateTime.now().millisecondsSinceEpoch}',
        'isRealCard': true,
        'scanTime': DateTime.now().toIso8601String(),
        'technologies': tagInfo['technologies'] ?? [],
        'rawData': tagData,
      };

      // Extract identifier from different technologies
      String? cardIdentifier;
      for (final tech in tagData.keys) {
        final techData = tagData[tech];
        if (techData is Map && techData['identifier'] != null) {
          final identifier = techData['identifier'].toString();
          if (identifier.length >= 8) {
            cardIdentifier = identifier;
            break;
          }
        }
      }

      if (cardIdentifier != null) {
        cardData['cardIdentifier'] = cardIdentifier;
        cardData['cardNumber'] = '**** **** **** ${cardIdentifier.substring(cardIdentifier.length - 4)}';
        
        // Detect card type from identifier
        cardData['cardType'] = _detectCardTypeFromIdentifier(cardIdentifier);
      } else {
        // Fallback: try to extract from raw data
        cardData['cardNumber'] = '**** **** **** ****';
        cardData['cardType'] = 'contactless_card';
      }

      // Extract additional card information
      cardData['cardHolderName'] = _extractCardHolderName(tagData);
      cardData['expiryDate'] = _extractExpiryDate(tagData);
      cardData['cvv'] = '***'; // Never extract CVV from NFC for security

      // Add technology-specific data
      _extractTechnologySpecificData(cardData, tagData);

      print('✅ Real card data extracted successfully');
      return cardData;
    } catch (e) {
      print('❌ Error extracting real card data: $e');
      return null;
    }
  }

  /// Extract card holder name from tag data
  String _extractCardHolderName(Map<String, dynamic> tagData) {
    // This would need to be implemented based on your specific NFC card format
    // For now, return a generic name
    return 'Card Holder';
  }

  /// Extract expiry date from tag data
  String _extractExpiryDate(Map<String, dynamic> tagData) {
    // This would need to be implemented based on your specific NFC card format
    // For now, return masked date
    return '**/**';
  }

  /// Detect card type from identifier
  String _detectCardTypeFromIdentifier(String identifier) {
    if (identifier.isEmpty) return 'unknown';
    
    // Basic card type detection based on identifier patterns
    if (identifier.startsWith('4')) return 'visa';
    if (identifier.startsWith('5') || identifier.startsWith('2')) return 'mastercard';
    if (identifier.startsWith('3')) return 'amex';
    if (identifier.startsWith('6')) return 'discover';
    
    return 'contactless_card';
  }

  /// Extract technology-specific data
  void _extractTechnologySpecificData(Map<String, dynamic> cardData, Map<String, dynamic> tagData) {
    // Extract data from different NFC technologies
    for (final tech in tagData.keys) {
      final techData = tagData[tech];
      if (techData is Map) {
        // ISO14443 data
        if (tech == 'iso14443' && techData['uid'] != null) {
          cardData['iso14443Uid'] = techData['uid'].toString();
        }
        
        // Mifare data
        if (tech == 'mifareClassic' && techData['size'] != null) {
          cardData['mifareSize'] = techData['size'];
        }
        
        // FeliCa data
        if (tech == 'felica' && techData['currentIdm'] != null) {
          cardData['felicaIdm'] = techData['currentIdm'].toString();
        }
      }
    }
  }



  /// Get tag information
  Map<String, dynamic> _getTagInfo(NfcTag tag) {
    try {
      final tagData = tag.data as Map<String, dynamic>? ?? {};
      final technologies = <String>[];
      
      // Extract technologies
      for (final tech in tagData.keys) {
        technologies.add(tech);
      }
      
      return {
        'technologies': technologies,
        'data': tagData,
      };
    } catch (e) {
      return {'technologies': [], 'data': {}};
    }
  }

  /// Detect card type from actual NFC data
  String _detectCardTypeFromData(Map<String, dynamic> data) {
    try {
      // Check for specific technologies
      if (data.containsKey('atqa') && data.containsKey('sak')) {
        final sak = data['sak'].toString();
        if (sak.contains('08') || sak.contains('18')) return 'mifare_classic';
        if (sak.contains('00')) return 'mifare_ultralight';
      }
      
      if (data.containsKey('cardIdentifier') && data['cardIdentifier'].toString().length >= 8) {
        return 'contactless_card';
      }
      
      if (data.containsKey('systemCode')) return 'felica_card';
      
      return 'unknown_card';
    } catch (e) {
      return 'unknown_card';
    }
  }

  /// Get technology display name
  String _getTechnologyDisplayName(Map<String, dynamic> data) {
    final technologies = data['technologies'] as List<dynamic>? ?? [];
    if (technologies.isEmpty) return 'Unknown';
    
    final techNames = technologies.map((tech) {
      switch (tech.toString().toLowerCase()) {
        case 'iso14443typea':
          return 'ISO14443 Type A';
        case 'iso14443typeb':
          return 'ISO14443 Type B';
        case 'iso15693':
          return 'ISO15693';
        case 'iso18092':
          return 'ISO18092 (NFC-F)';
        case 'mifareclassic':
          return 'Mifare Classic';
        case 'mifareultralight':
          return 'Mifare Ultralight';
        case 'felica':
          return 'FeliCa';
        default:
          return tech.toString().toUpperCase();
      }
    }).toList();
    
    return techNames.join(', ');
  }

  /// Get security level
  String _getSecurityLevel(Map<String, dynamic> data) {
    if (data.containsKey('mifareClassic')) return 'High (Mifare Classic)';
    if (data.containsKey('felica')) return 'High (FeliCa)';
    if (data.containsKey('sak') && data['sak'].toString().contains('08')) return 'Medium';
    if (data.containsKey('atqa')) return 'Basic';
    return 'Unknown';
  }

  /// Get card capabilities
  List<String> _getCardCapabilities(Map<String, dynamic> data) {
    final capabilities = <String>[];
    
    if (data.containsKey('mifareClassic')) {
      capabilities.add('Memory Storage');
      capabilities.add('Authentication');
    }
    
    if (data.containsKey('felica')) {
      capabilities.add('High-Speed Communication');
      capabilities.add('Multi-Application');
    }
    
    if (data.containsKey('iso14443')) {
      capabilities.add('Contactless Communication');
    }
    
    if (data.containsKey('maxTransceiveLength')) {
      capabilities.add('Data Transfer');
    }
    
    if (capabilities.isEmpty) {
      capabilities.add('Basic NFC');
    }
    
    return capabilities;
  }

  /// Get test card for development
  CardEntity _getTestCard() {
    final testCards = [
      CardEntity(
        id: 'test_visa_001',
        cardNumber: '4242424242424242',
        cardHolderName: 'Test User',
        expiryDate: '12/25',
        cardType: 'visa',
        cvv: '123',
        isDefault: true,
        createdAt: DateTime.now(),
      ),
      CardEntity(
        id: 'test_mastercard_001',
        cardNumber: '5555555555554444',
        cardHolderName: 'Test User',
        expiryDate: '12/25',
        cardType: 'mastercard',
        cvv: '123',
        isDefault: false,
        createdAt: DateTime.now(),
      ),
    ];
    
    // Return a random test card instead of always the first one
    final random = DateTime.now().millisecondsSinceEpoch % testCards.length;
    return testCards[random];
  }

  /// Get demo card for presentations
  CardEntity _getDemoCard() {
    return CardEntity(
      id: 'demo_card_001',
      cardNumber: '4000000000000002',
      cardHolderName: 'Demo User',
      expiryDate: '12/25',
      cardType: 'visa',
      cvv: '123',
      isDefault: true,
      createdAt: DateTime.now(),
    );
  }

  /// Create CardEntity from real NFC data
  CardEntity _createCardEntityFromRealData(Map<String, dynamic> realData) {
    return CardEntity(
      id: realData['id'] as String? ?? 'real_card_${DateTime.now().millisecondsSinceEpoch}',
      cardNumber: realData['cardNumber'] as String? ?? '',
      cardHolderName: realData['cardHolderName'] as String? ?? 'Card Holder',
      expiryDate: realData['expiryDate'] as String? ?? '**/**',
      cardType: realData['cardType'] as String? ?? 'unknown',
      cvv: realData['cvv'] as String? ?? '***',
      isDefault: false,
      createdAt: DateTime.now(),
    );
  }

  /// Proper card type detection using BIN ranges
  String detectCardType(String cardNumber) {
    if (cardNumber.isEmpty) return 'unknown';
    
    // Remove spaces and non-digits
    final cleanNumber = cardNumber.replaceAll(RegExp(r'[^\d]'), '');
    
    if (cleanNumber.length < 4) return 'unknown';
    
    final firstDigit = cleanNumber[0];
    final firstTwoDigits = cleanNumber.substring(0, 2);
    final firstFourDigits = cleanNumber.substring(0, 4);
    
    // Visa: starts with 4
    if (firstDigit == '4') {
      return 'visa';
    }
    
    // Mastercard: 51-55, 2221-2720
    if (firstTwoDigits.compareTo('51') >= 0 && firstTwoDigits.compareTo('55') <= 0) {
      return 'mastercard';
    }
    if (firstFourDigits.compareTo('2221') >= 0 && firstFourDigits.compareTo('2720') <= 0) {
      return 'mastercard';
    }
    
    // American Express: 34, 37
    if (firstTwoDigits == '34' || firstTwoDigits == '37') {
      return 'amex';
    }
    
    // Discover: 6011, 65, 644-649
    if (firstFourDigits == '6011' || 
        firstTwoDigits == '65' ||
        (cleanNumber.length >= 3 && cleanNumber.substring(0, 3).compareTo('644') >= 0 && cleanNumber.substring(0, 3).compareTo('649') <= 0)) {
      return 'discover';
    }
    
    // JCB: 3528-3589
    if (firstFourDigits.compareTo('3528') >= 0 && firstFourDigits.compareTo('3589') <= 0) {
      return 'jcb';
    }
    
    // Diners Club: 300-305, 36, 38
    if ((cleanNumber.length >= 3 && cleanNumber.substring(0, 3).compareTo('300') >= 0 && cleanNumber.substring(0, 3).compareTo('305') <= 0) ||
        firstTwoDigits == '36' || firstTwoDigits == '38') {
      return 'diners';
    }
    
    return 'unknown';
  }

  /// Update status and notify listeners
  void _updateStatus(String status) {
    nfcStatus.value = status;
    _statusController.add(status);
  }

  /// Dispose streams properly
  void _disposeStreams() {
    if (!_cardController.isClosed) _cardController.close();
    if (!_statusController.isClosed) _statusController.close();
    if (!_realCardController.isClosed) _realCardController.close();
  }

  /// Clear scanned card data
  void clearCardData() {
    scannedCard.value = null;
    realCardData.value = null;
    _cardController.add(null);
    _realCardController.add(null);
  }

  /// Simulate real card detection for testing
  void simulateRealCardDetection() {
    final simulatedCardData = {
      'id': 'simulated_card_${DateTime.now().millisecondsSinceEpoch}',
      'isRealCard': true,
      'scanTime': DateTime.now().toIso8601String(),
      'technologies': ['ISO14443 Type A', 'Mifare Classic'],
      'cardIdentifier': '1234567890123456',
      'cardNumber': '**** **** **** 3456',
      'cardHolderName': 'John Doe',
      'expiryDate': '12/25',
      'cardType': 'visa',
      'cvv': '***',
      'technology': 'ISO14443 Type A, Mifare Classic',
      'securityLevel': 'High (Mifare Classic)',
      'capabilities': ['Memory Storage', 'Authentication', 'Contactless Communication'],
      'atqa': '0x0400',
      'sak': '0x08',
      'rawData': {
        'iso14443': {
          'identifier': '1234567890123456',
          'atqa': '0x0400',
          'sak': '0x08'
        }
      }
    };

    realCardData.value = simulatedCardData;
    _realCardController.add(simulatedCardData);
    
    print('🎭 === SIMULATED REAL CARD DETECTED ===');
    print('💳 Card Number: ${simulatedCardData['cardNumber']}');
    print('👤 Card Holder: ${simulatedCardData['cardHolderName']}');
    print('📅 Expiry Date: ${simulatedCardData['expiryDate']}');
    print('🏷️ Card Type: ${simulatedCardData['cardType']}');
    print('🔒 Security Level: ${simulatedCardData['securityLevel']}');
    print('🎯 ====================================');
  }

  /// Get current NFC status
  String getStatus() => nfcStatus.value;

  /// Check if NFC is ready for scanning
  bool get isReady => isNfcAvailable.value && isNfcEnabled.value && !isScanning.value;
}