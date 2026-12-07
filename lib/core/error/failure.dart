/// What the domain and presentation layers see when something goes wrong.
/// Data sources throw exceptions; repositories convert them to a [Failure].
sealed class Failure {
  const Failure(this.message);

  /// User-facing message.
  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// No connection, DNS failure or timeout.
final class NetworkFailure extends Failure {
  const NetworkFailure([
    super.message = 'Could not reach the server. Check your connection.',
  ]);
}

/// 401: wrong credentials or expired session.
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Please log in again.']);
}

/// 409: e.g. the email or phone is already registered.
final class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

/// 400/422 with per-field messages, keyed by request field name.
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.fieldErrors = const {}});

  final Map<String, String> fieldErrors;
}

/// Any other non-2xx response.
final class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;
}

/// Local storage / database problems.
final class CacheFailure extends Failure {
  const CacheFailure([super.message = 'Could not read saved data.']);
}

final class UnknownFailure extends Failure {
  const UnknownFailure([
    super.message = 'Something went wrong. Please try again.',
  ]);
}
