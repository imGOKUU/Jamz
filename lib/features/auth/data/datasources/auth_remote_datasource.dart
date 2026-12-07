import 'package:dio/dio.dart';
import 'package:jamz/core/constants/api_endpoints.dart';
import 'package:jamz/core/network/api_exception.dart';

import '../models/auth_requests.dart';
import '../models/auth_response_model.dart';

/// Talks to the auth endpoints. Throws [ApiException] on any failure.
class AuthRemoteDataSource {
  const AuthRemoteDataSource(this._dio);

  final Dio _dio;

  Future<AuthResponseModel> login(LoginRequest request) =>
      _post(ApiEndpoints.login, request.toJson());

  Future<AuthResponseModel> register(RegisterRequest request) =>
      _post(ApiEndpoints.register, request.toJson());

  Future<AuthResponseModel> _post(
    String path,
    Map<String, dynamic> body,
  ) async {
    try {
      final Response<Map<String, dynamic>> response =
          await _dio.post<Map<String, dynamic>>(path, data: body);
      final Map<String, dynamic>? data = response.data;
      if (data == null || data['user'] is! Map) {
        throw const ApiException(
          type: ApiExceptionType.server,
          message: 'Unexpected response from the server.',
        );
      }
      return AuthResponseModel.fromJson(data);
    } on DioException catch (e) {
      throw ApiException.fromDio(e);
    }
  }
}
