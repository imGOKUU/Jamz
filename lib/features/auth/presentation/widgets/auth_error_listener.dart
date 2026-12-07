import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jamz/core/core.dart';

import '../providers/auth_form_view_model.dart';
import '../state/auth_form_state.dart';

/// Shows a form-level error (wrong password, offline…) as a snackbar once,
/// then clears it. Call from a ConsumerWidget's `build`.
void listenForAuthErrors<T extends AuthFormViewModel>(
  WidgetRef ref,
  BuildContext context,
  NotifierProvider<T, AuthFormState> provider,
) {
  ref.listen<AuthFormState>(provider, (previous, next) {
    final String? message = next.errorMessage;
    if (message == null || message == previous?.errorMessage) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: AppColors.textPrimary,
          behavior: SnackBarBehavior.floating,
        ),
      );
    ref.read(provider.notifier).clearErrorMessage();
  });
}
