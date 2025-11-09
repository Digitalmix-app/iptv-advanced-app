import 'package:shared_preferences/shared_preferences.dart';

class Storage {
  static late SharedPreferences _prefs;
  static Future init() async => _prefs = await SharedPreferences.getInstance();
  static Future setString(String k, String v) => _prefs.setString(k, v);
  static String? getStringSync(String k) => _prefs.getString(k);
  static Future<String?> getString(String k) async => _prefs.getString(k);
}
