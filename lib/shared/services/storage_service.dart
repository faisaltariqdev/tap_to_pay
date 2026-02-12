import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../../core/constants/app_constants.dart';

class StorageService extends GetxService {
  late GetStorage _storage;

  @override
  Future<void> onInit() async {
    super.onInit();
    await GetStorage.init();
    _storage = GetStorage();
  }

  /// Store user preferences
  Future<void> storeUserPreferences(Map<String, dynamic> preferences) async {
    try {
      await _storage.write(AppConstants.userPreferencesKey, json.encode(preferences));
    } catch (e) {
      throw Exception('Failed to store user preferences: ${e.toString()}');
    }
  }

  /// Get user preferences
  Map<String, dynamic>? getUserPreferences() {
    try {
      final preferencesJson = _storage.read(AppConstants.userPreferencesKey) as String?;
      if (preferencesJson != null) {
        return json.decode(preferencesJson) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Store payment history
  Future<void> storePaymentHistory(List<Map<String, dynamic>> payments) async {
    try {
      await _storage.write(AppConstants.paymentHistoryKey, json.encode(payments));
    } catch (e) {
      throw Exception('Failed to store payment history: ${e.toString()}');
    }
  }

  /// Get payment history
  List<Map<String, dynamic>> getPaymentHistory() {
    try {
      final historyJson = _storage.read(AppConstants.paymentHistoryKey) as String?;
      if (historyJson != null) {
        final List<dynamic> historyList = json.decode(historyJson);
        return historyList.cast<Map<String, dynamic>>();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Add payment to history
  Future<void> addPaymentToHistory(Map<String, dynamic> payment) async {
    try {
      final history = getPaymentHistory();
      history.insert(0, payment); // Add to beginning of list
      
      // Keep only last 50 payments
      if (history.length > 50) {
        history.removeRange(50, history.length);
      }
      
      await storePaymentHistory(history);
    } catch (e) {
      throw Exception('Failed to add payment to history: ${e.toString()}');
    }
  }

  /// Store last entered amount
  Future<void> storeLastAmount(double amount) async {
    try {
      await _storage.write(AppConstants.lastAmountKey, amount);
    } catch (e) {
      throw Exception('Failed to store last amount: ${e.toString()}');
    }
  }

  /// Get last entered amount
  double? getLastAmount() {
    try {
      return _storage.read(AppConstants.lastAmountKey) as double?;
    } catch (e) {
      return null;
    }
  }

  /// Store generic data with key
  Future<void> storeData(String key, dynamic value) async {
    try {
      if (value is Map || value is List) {
        await _storage.write(key, json.encode(value));
      } else {
        await _storage.write(key, value);
      }
    } catch (e) {
      throw Exception('Failed to store data: ${e.toString()}');
    }
  }

  /// Get generic data with key
  T? getData<T>(String key) {
    try {
      final value = _storage.read(key);
      if (value is String) {
        // Try to decode as JSON for Map and List types
        try {
          final decoded = json.decode(value);
          if (decoded is Map<String, dynamic> || decoded is List) {
            return decoded as T;
          }
        } catch (jsonError) {
          // Not JSON, return as string
        }
      }
      return value as T?;
    } catch (e) {
      return null;
    }
  }

  /// Remove data by key
  Future<void> removeData(String key) async {
    try {
      await _storage.remove(key);
    } catch (e) {
      throw Exception('Failed to remove data: ${e.toString()}');
    }
  }

  /// Check if key exists
  bool hasData(String key) {
    return _storage.hasData(key);
  }

  /// Clear all stored data
  Future<void> clearAllData() async {
    try {
      await _storage.erase();
    } catch (e) {
      throw Exception('Failed to clear all data: ${e.toString()}');
    }
  }

  /// Get storage size
  int getStorageSize() {
    return _storage.getKeys().length;
  }

  /// Get all keys
  Set<String> getAllKeys() {
    return _storage.getKeys();
  }

  /// Store app settings
  Future<void> storeAppSettings(Map<String, dynamic> settings) async {
    try {
      await _storage.write('app_settings', json.encode(settings));
    } catch (e) {
      throw Exception('Failed to store app settings: ${e.toString()}');
    }
  }

  /// Get app settings
  Map<String, dynamic>? getAppSettings() {
    try {
      final settingsJson = _storage.read('app_settings') as String?;
      if (settingsJson != null) {
        return json.decode(settingsJson) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Update specific setting
  Future<void> updateSetting(String key, dynamic value) async {
    try {
      final settings = getAppSettings() ?? {};
      settings[key] = value;
      await storeAppSettings(settings);
    } catch (e) {
      throw Exception('Failed to update setting: ${e.toString()}');
    }
  }

  /// Get specific setting
  T? getSetting<T>(String key) {
    try {
      final settings = getAppSettings();
      return settings?[key] as T?;
    } catch (e) {
      return null;
    }
  }

  /// Store user session data
  Future<void> storeSessionData(Map<String, dynamic> sessionData) async {
    try {
      await _storage.write('session_data', json.encode(sessionData));
    } catch (e) {
      throw Exception('Failed to store session data: ${e.toString()}');
    }
  }

  /// Get user session data
  Map<String, dynamic>? getSessionData() {
    try {
      final sessionJson = _storage.read('session_data') as String?;
      if (sessionJson != null) {
        return json.decode(sessionJson) as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Clear session data
  Future<void> clearSessionData() async {
    try {
      await _storage.remove('session_data');
    } catch (e) {
      throw Exception('Failed to clear session data: ${e.toString()}');
    }
  }
}
