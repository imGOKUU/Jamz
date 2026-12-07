import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jamz/core/utils/validators.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/usecases/register_usecase.dart';
import '../state/auth_form_state.dart';
import 'auth_form_view_model.dart';
import 'auth_providers.dart';

final signUpViewModelProvider =
    NotifierProvider.autoDispose<SignUpViewModel, AuthFormState>(
  SignUpViewModel.new,
);

class SignUpViewModel extends AuthFormViewModel {
  /// Returns the new user on success; errors are exposed through [state].
  Future<AppUser?> register({
    required String fullName,
    required String email,
    required String phone,
    required String password,
  }) async {
    final bool valid = validate({
      AuthFields.fullName: Validators.required(fullName, 'Full name'),
      AuthFields.email: Validators.email(email),
      AuthFields.phone: Validators.phone(phone),
      AuthFields.password: Validators.password(password),
    });
    if (!valid) return null;

    return submit(
      () => ref.read(registerUseCaseProvider)(
        RegisterParams(
          fullName: fullName,
          email: email,
          phone: phone,
          password: password,
        ),
      ),
    );
  }
}
