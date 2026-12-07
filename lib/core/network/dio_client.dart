import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:jamz/app/config/app_config.dart';

import '../storage/secure_storage.dart';
import 'auth_interceptor.dart';

/// Called when a private request returns 401. The auth feature overrides this
/// in `main.dart` to clear the session (keeps core free of feature imports).
final unauthorizedHandlerProvider = Provider<void Function()>((ref) => () {});

final dioProvider = Provider<Dio>((ref) {
  final Dio dio = Dio(
    BaseOptions(
      baseUrl: AppConfig.apiBaseUrl,
      connectTimeout: AppConfig.connectTimeout,
      receiveTimeout: AppConfig.receiveTimeout,
      contentType: Headers.jsonContentType,
      responseType: ResponseType.json,
    ),
  );

  dio.interceptors.add(
    AuthInterceptor(
      storage: ref.watch(secureStorageProvider),
      onUnauthorized: () => ref.read(unauthorizedHandlerProvider)(),
    ),
  );

  if (AppConfig.logNetwork) {
    dio.interceptors.add(
      LogInterceptor(
        requestBody: true,
        responseBody: true,
        logPrint: (line) => debugPrint(line.toString()),
      ),
    );
  }

  return dio;
});
