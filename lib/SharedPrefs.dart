import 'package:shared_preferences/shared_preferences.dart';

class ConfigurationService {
  static SharedPreferences? prefs;
  static bool canMoveAutomatically = false;
  static bool canSpellOutAutomatically=false;
  static Future init() async =>prefs= await SharedPreferences.getInstance();

}