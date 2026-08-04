import 'package:shared_preferences/shared_preferences.dart';

class LocalStorage {
  static String token = '';

  static Future<void> loadToken() async {
    final prefs = await SharedPreferences.getInstance();
    token = prefs.getString('token') ?? '';
  }

  static Future<void> saveToken(String value) async {
    token = value;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('token', value);
  }

  static Future<void> clear() async {
    token = '';
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }
}
