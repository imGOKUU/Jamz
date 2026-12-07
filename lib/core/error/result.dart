import 'failure.dart';

/// Outcome of a repository / use case call: either [Ok] with data or [Err]
/// with a [Failure]. Use a `switch` to handle both cases:
///
/// ```dart
/// switch (await loginUseCase(params)) {
///   case Ok(:final value): ...
///   case Err(:final failure): ...
/// }
/// ```
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.err(Failure failure) = Err<T>;

  bool get isOk => this is Ok<T>;

  /// The value when [Ok], otherwise null.
  T? get valueOrNull => switch (this) {
        Ok(:final value) => value,
        Err() => null,
      };
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);

  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);

  final Failure failure;
}
