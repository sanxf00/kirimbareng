import 'package:shared_preferences/shared_preferences.dart';

class TokenStorage {
  static const _key = 'access_token';

  static Future<void> saveToken(String token) async {
    final pref = await SharedPreferences.getInstance();
    await pref.setString(_key, token);
  }

  static Future<String?> getToken() async {
    final pref = await SharedPreferences.getInstance();
    return pref.getString(_key);
  }

  static Future<void> clear() async {
    final pref = await SharedPreferences.getInstance();
    await pref.remove(_key);
  }
}
