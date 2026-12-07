/// Client-side form checks. Each returns an error message, or null if valid.
/// Rules mirror the backend so most mistakes are caught before a request.
class Validators {
  Validators._();

  static final RegExp _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');

  static String? required(String value, String fieldName) =>
      value.trim().isEmpty ? '$fieldName is required' : null;

  static String? email(String value) {
    if (value.trim().isEmpty) return 'Email is required';
    return _email.hasMatch(value.trim()) ? null : 'Enter a valid email';
  }

  /// 10–15 digits, optional leading +. Spaces and dashes are ignored.
  static String? phone(String value) {
    final String digits = value.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return 'Phone number is required';
    if (digits.length < 10 || digits.length > 15) {
      return 'Enter a valid phone number (10–15 digits)';
    }
    return null;
  }

  static String? password(String value) {
    if (value.isEmpty) return 'Password is required';
    return value.length < 8 ? 'Password must be at least 8 characters' : null;
  }

  /// Strips spaces/dashes/brackets, keeping a leading +.
  static String normalizePhone(String value) {
    final String trimmed = value.trim();
    final String digits = trimmed.replaceAll(RegExp(r'\D'), '');
    return trimmed.startsWith('+') ? '+$digits' : digits;
  }
}
