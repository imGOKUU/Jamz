import 'package:dio/dio.dart';

import '../constants/api_endpoints.dart';
import '../storage/secure_storage.dart';

/// Adds `Authorization: Bearer <token>` to private requests and reports a 401
/// on them (expired / revoked session) through [onUnauthorized].
class AuthInterceptor extends Interceptor {
  AuthInterceptor({required this.storage, required this.onUnauthorized});

  final SecureStorage storage;
  final void Function() onUnauthorized;

  bool _isPublic(RequestOptions options) =>
      ApiEndpoints.public.contains(options.path);

  @override
  Future<void> onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    if (!_isPublic(options)) {
      final String? token = await storage.readToken();
      if (token != null && token.isNotEmpty) {
        options.headers['Authorization'] = 'Bearer $token';
      }
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.response?.statusCode == 401 && !_isPublic(err.requestOptions)) {
      onUnauthorized();
    }
    handler.next(err);
  }
}
