/// UI state shared by the login and sign-up forms.
class AuthFormState {
  const AuthFormState({
    this.isLoading = false,
    this.fieldErrors = const {},
    this.errorMessage,
  });

  final bool isLoading;

  /// Per-field messages keyed by request field name (e.g. `email`).
  final Map<String, String> fieldErrors;

  /// Form-level error (wrong password, no connection…), shown in a snackbar.
  final String? errorMessage;

  String? errorFor(String field) => fieldErrors[field];

  AuthFormState copyWith({
    bool? isLoading,
    Map<String, String>? fieldErrors,
    String? Function()? errorMessage,
  }) {
    return AuthFormState(
      isLoading: isLoading ?? this.isLoading,
      fieldErrors: fieldErrors ?? this.fieldErrors,
      errorMessage: errorMessage != null ? errorMessage() : this.errorMessage,
    );
  }
}

/// Request field names, used as [AuthFormState.fieldErrors] keys so server
/// validation `details` map straight onto the right input.
abstract final class AuthFields {
  static const String identifier = 'identifier';
  static const String password = 'password';
  static const String fullName = 'fullName';
  static const String email = 'email';
  static const String phone = 'phone';
}
