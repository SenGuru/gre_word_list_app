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
  // Optional: Reset a key
  static Future<void> removeKey(String key) async {
    await _prefs.remove(key);
  }
}
