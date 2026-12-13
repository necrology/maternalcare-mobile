// SharedPreferences wrapper for session management.
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:maternalcare/models/user_model.dart';
import 'package:maternalcare/constants/app_constants.dart';

class LocalStorage {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // --- Auth tokens ---
  static Future<void> saveToken(String token) async {
    await _prefs?.setString(AppConstants.tokenKey, token);
  }

  static Future<String?> getToken() async {
    return _prefs?.getString(AppConstants.tokenKey);
  }

  static Future<void> removeToken() async {
    await _prefs?.remove(AppConstants.tokenKey);
  }

  // --- User session ---
  static Future<void> saveUser(User user) async {
    await _prefs?.setString(AppConstants.userKey, jsonEncode(user.toJson()));
    await _prefs?.setBool(AppConstants.isLoggedInKey, true);
  }

  static Future<User?> getUser() async {
    final str = _prefs?.getString(AppConstants.userKey);
    if (str != null) {
      return User.fromJson(jsonDecode(str));
    }
    return null;
  }

  static Future<bool> isLoggedIn() async {
    final hasToken = await getToken() != null;
    final hasFlag = _prefs?.getBool(AppConstants.isLoggedInKey) ?? false;
    return hasToken && hasFlag;
  }

  static Future<void> clearAuth() async {
    await removeToken();
    await _prefs?.remove(AppConstants.userKey);
    await _prefs?.setBool(AppConstants.isLoggedInKey, false);
  }

  // --- Generic helpers ---
  static Future<void> setString(String key, String value) async {
    await _prefs?.setString(key, value);
  }

  static Future<String?> getString(String key) async {
    return _prefs?.getString(key);
  }

  static Future<bool?> getBool(String key) async {
    return _prefs?.getBool(key);
  }

  static Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  static Future<void> setInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }

  static Future<int?> getInt(String key) async {
    return _prefs?.getInt(key);
  }

  static Future<void> setDouble(String key, double value) async {
    await _prefs?.setDouble(key, value);
  }

  static Future<double?> getDouble(String key) async {
    return _prefs?.getDouble(key);
  }

  static Future<void> remove(String key) async {
    await _prefs?.remove(key);
  }

  static Future<void> clearAll() async {
    await _prefs?.clear();
  }
}
