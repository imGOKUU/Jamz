import 'package:jamz/core/error/result.dart';

import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class LoginParams {
  const LoginParams({required this.identifier, required this.password});

  final String identifier;
  final String password;
}

class LoginUseCase {
  const LoginUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AppUser>> call(LoginParams params) => _repository.login(
        identifier: params.identifier.trim(),
        password: params.password,
      );
}
