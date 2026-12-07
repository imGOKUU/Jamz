import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jamz/core/utils/validators.dart';

import '../../domain/entities/app_user.dart';
import '../../domain/usecases/login_usecase.dart';
import '../state/auth_form_state.dart';
import 'auth_form_view_model.dart';
import 'auth_providers.dart';

final loginViewModelProvider =
    NotifierProvider.autoDispose<LoginViewModel, AuthFormState>(
  LoginViewModel.new,
);

class LoginViewModel extends AuthFormViewModel {
  /// Returns the user on success; errors are exposed through [state].
  Future<AppUser?> login({
    required String identifier,
    required String password,
  }) async {
    final bool valid = validate({
      AuthFields.identifier: Validators.required(identifier, 'Email or phone'),
      AuthFields.password: password.isEmpty ? 'Password is required' : null,
    });
    if (!valid) return null;

    return submit(
      () => ref.read(loginUseCaseProvider)(
        LoginParams(identifier: identifier, password: password),
      ),
    );
  }
}
