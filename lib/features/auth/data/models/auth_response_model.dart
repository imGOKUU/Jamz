import 'user_model.dart';

/// `{"user": {...}, "token": "..."}` returned by login and register.
class AuthResponseModel {
  const AuthResponseModel({required this.user, this.token});

  factory AuthResponseModel.fromJson(Map<String, dynamic> json) =>
      AuthResponseModel(
        user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
        token: json['token'] as String?,
      );

  final UserModel user;

  /// Null if the endpoint doesn't log the user in (handled by the repository).
  final String? token;
}
