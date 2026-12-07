import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jamz/core/error/failure.dart';
import 'package:jamz/core/error/result.dart';

import '../../domain/entities/app_user.dart';
import '../state/auth_form_state.dart';
import 'auth_providers.dart';
import 'auth_session_provider.dart';

/// Shared behaviour for the login and sign-up view models: loading state,
/// field errors, mapping failures, and starting the session on success.
abstract class AuthFormViewModel extends Notifier<AuthFormState> {
  @override
  AuthFormState build() => const AuthFormState();

  /// Clears a field's error once the user edits it.
  void clearFieldError(String field) {
    if (!state.fieldErrors.containsKey(field)) return;
    state = state.copyWith(
      fieldErrors: Map.of(state.fieldErrors)..remove(field),
    );
  }

  /// Call after the snackbar has shown [AuthFormState.errorMessage].
  void clearErrorMessage() => state = state.copyWith(errorMessage: () => null);

  /// Returns false (and shows the errors) if any validator failed.
  bool validate(Map<String, String?> checks) {
    final Map<String, String> errors = {
      for (final entry in checks.entries)
        if (entry.value != null) entry.key: entry.value!,
    };
    state = state.copyWith(fieldErrors: errors, errorMessage: () => null);
    return errors.isEmpty;
  }

  /// Runs [request] with loading state; on success stores the user in the
  /// session and returns it, otherwise shows the failure and returns null.
  Future<AppUser?> submit(Future<Result<AppUser>> Function() request) async {
    if (state.isLoading) return null;
    state = state.copyWith(isLoading: true, errorMessage: () => null);

    final Result<AppUser> result = await request();
    if (!ref.mounted) return null;

    switch (result) {
      case Ok(:final value):
        ref.read(authSessionProvider.notifier).setUser(value);
        state = const AuthFormState();
        return value;
      case Err(:final failure):
        state = AuthFormState(
          fieldErrors:
              failure is ValidationFailure ? failure.fieldErrors : const {},
          // Field errors already explain a validation failure.
          errorMessage:
              failure is ValidationFailure && failure.fieldErrors.isNotEmpty
                  ? null
                  : failure.message,
        );
        return null;
    }
  }

  /// Google sign-in is native-only for now: the API has no Google endpoint
  /// to exchange the account for a session.
  Future<void> signInWithGoogle() async {
    final account = await ref.read(googleAuthDataSourceProvider).signIn();
    if (account != null && ref.mounted) {
      state = state.copyWith(
        errorMessage: () =>
            'Google sign-in isn\'t connected to the server yet. '
            'Please use email instead.',
      );
    }
  }
}
