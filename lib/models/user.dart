/// User model for authentication and profile.
class UserModel {
  final int id;
  final String name;
  final String email;
  final double? height;
  final int? age;
  final String? gender;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.height,
    this.age,
    this.gender,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      name: json['name'] as String,
      email: json['email'] as String,
      height: (json['height'] as num?)?.toDouble(),
      age: json['age'] as int?,
      gender: json['gender'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'height': height,
      'age': age,
      'gender': gender,
    };
  }
}

/// Auth token response containing JWT and user info.
class AuthResponse {
  final String accessToken;
  final String tokenType;
  final UserModel user;

  AuthResponse({
    required this.accessToken,
    required this.tokenType,
    required this.user,
  });

  factory AuthResponse.fromJson(Map<String, dynamic> json) {
    return AuthResponse(
      accessToken: json['access_token'] as String,
      tokenType: json['token_type'] as String,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
    );
  }
}
