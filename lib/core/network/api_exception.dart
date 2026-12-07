import 'package:dio/dio.dart';

import '../error/failure.dart';

enum ApiExceptionType { network, unauthorized, conflict, validation, server }

/// Thrown by remote data sources. Built from a [DioException] and the
/// backend's error body: `{"error": "...", "details": {"field": "..."}}`.
class ApiException implements Exception {
  const ApiException({
    required this.type,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  factory ApiException.fromDio(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return const ApiException(
          type: ApiExceptionType.network,
          message: 'Could not reach the server. Check your connection.',
        );
      default:
        break;
    }

    final int? status = e.response?.statusCode;
    final Object? body = e.response?.data;
    String? message;
    Map<String, String> fieldErrors = const {};

    if (body is Map) {
      final Object? error = body['error'] ?? body['message'];
      if (error is String) message = error;
      final Object? details = body['details'];
      if (details is Map) {
        fieldErrors = {
          for (final entry in details.entries)
            entry.key.toString(): entry.value.toString(),
        };
      }
    }

    final ApiExceptionType type = switch (status) {
      401 => ApiExceptionType.unauthorized,
      409 => ApiExceptionType.conflict,
      400 || 422 => ApiExceptionType.validation,
      _ => ApiExceptionType.server,
    };

    return ApiException(
      type: type,
      statusCode: status,
      message: message ?? 'Something went wrong (${status ?? 'no response'}).',
      fieldErrors: fieldErrors,
    );
  }

  final ApiExceptionType type;
  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  Failure toFailure() => switch (type) {
        ApiExceptionType.network => NetworkFailure(message),
        ApiExceptionType.unauthorized => UnauthorizedFailure(message),
        ApiExceptionType.conflict => ConflictFailure(message),
        ApiExceptionType.validation => ValidationFailure(
            message,
            fieldErrors: fieldErrors,
          ),
        ApiExceptionType.server =>
          ServerFailure(message, statusCode: statusCode),
      };

  @override
  String toString() => 'ApiException($statusCode, $type): $message';
}
