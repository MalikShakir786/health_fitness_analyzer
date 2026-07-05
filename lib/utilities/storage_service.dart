import 'dart:convert';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:health_fitness_analyzer/models/user.dart';

/// Local storage service for persisting auth tokens and user data.
class StorageService extends GetxService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  
  late SharedPreferences _prefs;

  Future<StorageService> init() async {
    _prefs = await SharedPreferences.getInstance();
    return this;
  }

  /// Save JWT token.
  Future<void> saveToken(String token) async {
    await _prefs.setString(_tokenKey, token);
  }

  /// Get stored JWT token.
  String? getToken() {
    return _prefs.getString(_tokenKey);
  }

  /// Save user data.
  Future<void> saveUser(UserModel user) async {
    await _prefs.setString(_userKey, jsonEncode(user.toJson()));
  }

  /// Get stored user data.
  UserModel? getUser() {
    final userStr = _prefs.getString(_userKey);
    if (userStr == null) return null;
    return UserModel.fromJson(jsonDecode(userStr));
  }

  /// Clear all stored data (logout).
  Future<void> clearAll() async {
    await _prefs.remove(_tokenKey);
    await _prefs.remove(_userKey);
  }
}
