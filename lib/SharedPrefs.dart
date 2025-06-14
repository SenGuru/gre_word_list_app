import 'package:shared_preferences/shared_preferences.dart';

class SharedPrefsHelper {
  static late SharedPreferences _prefs;

  // Initialize SharedPreferences
  static Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
  }

  // Save a boolean value directly with key
  static Future<void> saveBool(String key, bool value) async {
    await _prefs.setBool(key, value);
  }

  // Retrieve a boolean value directly with key
  static bool getBool(String key, {bool defaultValue = false}) {
    return _prefs.getBool(key) ?? defaultValue;
  }

  // Save an integer value directly with key
  static Future<void> saveInt(String key, int value) async {
    await _prefs.setInt(key, value);
  }

  // Retrieve an integer value directly with key
  static int getInt(String key, {int defaultValue = 0}) {
    return _prefs.getInt(key) ?? defaultValue;
  }

  // Save a string value directly with key
  static Future<void> saveString(String key, String value) async {
    await _prefs.setString(key, value);
  }

  // Retrieve a string value directly with key
  static String? getString(String key, {String? defaultValue}) {
    return _prefs.getString(key) ?? defaultValue;
  }

  // Save a string list value directly with key
  static Future<void> saveStringList(String key, List<String> value) async {
    await _prefs.setStringList(key, value);
  }

  // Retrieve a string list value directly with key
  static List<String>? getStringList(String key, {List<String>? defaultValue}) {
    return _prefs.getStringList(key) ?? defaultValue;
  }

  // Save a double value directly with key
  static Future<void> saveDouble(String key, double value) async {
    await _prefs.setDouble(key, value);
  }

  // Retrieve a double value directly with key
  static double getDouble(String key, {double defaultValue = 0.0}) {
    return _prefs.getDouble(key) ?? defaultValue;
  }

  // Remove a key
  static Future<void> removeKey(String key) async {
    await _prefs.remove(key);
  }

  // Clear all preferences
  static Future<void> clearAll() async {
    await _prefs.clear();
  }

  // Check if key exists
  static bool containsKey(String key) {
    return _prefs.containsKey(key);
  }

  // Get all keys
  static Set<String> getAllKeys() {
    return _prefs.getKeys();
  }
}