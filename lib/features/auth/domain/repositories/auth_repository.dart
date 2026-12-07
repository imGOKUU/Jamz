import 'package:jamz/core/error/result.dart';

import '../entities/app_user.dart';

/// Contract the domain layer depends on; implemented in the data layer.
abstract interface class AuthRepository {
  /// [identifier] is an email or phone number.
  Future<Result<AppUser>> login({
    required String identifier,
    required String password,
  });

  Future<Result<AppUser>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  });

  /// The saved user if a valid (unexpired) session exists, else null.
  Future<Result<AppUser?>> getCurrentUser();

  Future<Result<void>> logout();
}
