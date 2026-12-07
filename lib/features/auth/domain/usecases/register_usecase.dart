import 'package:jamz/core/error/result.dart';
import 'package:jamz/core/utils/validators.dart';

import '../entities/app_user.dart';
import '../repositories/auth_repository.dart';

class RegisterParams {
  const RegisterParams({
    required this.fullName,
    required this.email,
    required this.phone,
    required this.password,
  });

  final String fullName;
  final String email;
  final String phone;
  final String password;
}

class RegisterUseCase {
  const RegisterUseCase(this._repository);

  final AuthRepository _repository;

  Future<Result<AppUser>> call(RegisterParams params) => _repository.register(
        fullName: params.fullName.trim(),
        email: params.email.trim().toLowerCase(),
        phone: Validators.normalizePhone(params.phone),
        password: params.password,
      );
}
