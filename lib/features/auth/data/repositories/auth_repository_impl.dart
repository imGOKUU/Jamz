import 'package:flutter/foundation.dart';
import 'package:jamz/core/error/failure.dart';
import 'package:jamz/core/error/result.dart';
import 'package:jamz/core/network/api_exception.dart';
import 'package:jamz/core/utils/jwt_utils.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_local_datasource.dart';
import '../datasources/auth_remote_datasource.dart';
import '../models/auth_requests.dart';
import '../models/auth_response_model.dart';
import '../models/user_model.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required AuthRemoteDataSource remote,
    required AuthLocalDataSource local,
  })  : _remote = remote,
        _local = local;

  final AuthRemoteDataSource _remote;
  final AuthLocalDataSource _local;

  @override
  Future<Result<AppUser>> login({
    required String identifier,
    required String password,
  }) {
    return _guard(() async {
      final AuthResponseModel response = await _remote.login(
        LoginRequest(identifier: identifier, password: password),
      );
      return _persist(response);
    });
  }

  @override
  Future<Result<AppUser>> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) {
    return _guard(() async {
      AuthResponseModel response = await _remote.register(
        RegisterRequest(
          fullName: fullName,
          email: email,
          phone: phone,
          password: password,
        ),
      );
      // If register doesn't return a token, log in to start the session.
      if (response.token == null) {
        response = await _remote.login(
          LoginRequest(identifier: email, password: password),
        );
      }
      return _persist(response);
    });
  }

  @override
  Future<Result<AppUser?>> getCurrentUser() async {
    try {
      final String? token = await _local.readToken();
      if (token == null || JwtUtils.isExpired(token)) {
        if (token != null) await _local.clear();
        return const Result.ok(null);
      }
      final UserModel? user = await _local.readUser();
      return Result.ok(user);
    } catch (e) {
      debugPrint('getCurrentUser failed: $e');
      return const Result.err(CacheFailure());
    }
  }

  @override
  Future<Result<void>> logout() async {
    try {
      await _local.clear();
      return const Result.ok(null);
    } catch (e) {
      debugPrint('logout failed: $e');
      return const Result.err(CacheFailure('Could not sign out.'));
    }
  }

  Future<AppUser> _persist(AuthResponseModel response) async {
    final String? token = response.token;
    if (token == null) {
      throw const ApiException(
        type: ApiExceptionType.server,
        message: 'The server did not return a session token.',
      );
    }
    await _local.saveSession(token: token, user: response.user);
    return response.user;
  }

  /// Converts thrown exceptions into [Failure]s.
  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Result.ok(await action());
    } on ApiException catch (e) {
      return Result.err(e.toFailure());
    } catch (e, st) {
      debugPrint('Auth request failed: $e\n$st');
      return const Result.err(UnknownFailure());
    }
  }
}
