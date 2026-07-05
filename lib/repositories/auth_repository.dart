import 'package:health_fitness_analyzer/constants/api_config.dart';
import 'package:health_fitness_analyzer/models/user.dart';
import 'package:health_fitness_analyzer/repositories/api_repository.dart';

/// Repository for handling authentication API requests.
class AuthRepository {
  final ApiRepository _api;

  AuthRepository(this._api);

  /// Register a new user.
  Future<AuthResponse> register({
    required String name,
    required String email,
    required String password,
    double? height,
    int? age,
    String? gender,
  }) async {
    final body = {
      'name': name,
      'email': email,
      'password': password,
      if (height != null) 'height': height,
      if (age != null) 'age': age,
      if (gender != null) 'gender': gender,
    };

    final data = await _api.post(ApiConfig.register, data: body);
    return AuthResponse.fromJson(data);
  }

  /// Login with email and password.
  Future<AuthResponse> login({
    required String email,
    required String password,
  }) async {
    final data = await _api.post(ApiConfig.login, data: {
      'email': email,
      'password': password,
    });

    return AuthResponse.fromJson(data);
  }

  /// Get current user profile.
  Future<UserModel> getProfile() async {
    final data = await _api.get(ApiConfig.me);
    return UserModel.fromJson(data);
  }

  /// Update user profile.
  Future<UserModel> updateProfile({
    String? name,
    double? height,
    int? age,
    String? gender,
  }) async {
    final body = <String, dynamic>{};
    if (name != null) body['name'] = name;
    if (height != null) body['height'] = height;
    if (age != null) body['age'] = age;
    if (gender != null) body['gender'] = gender;

    final data = await _api.put(ApiConfig.profile, data: body);
    return UserModel.fromJson(data);
  }
}
