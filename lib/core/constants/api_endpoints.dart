/// Backend paths, relative to [AppConfig.apiBaseUrl].
class ApiEndpoints {
  ApiEndpoints._();

  static const String login = '/auth/login';
  static const String register = '/auth/register';

  /// Endpoints that must not carry a bearer token or trigger a logout on 401.
  static const Set<String> public = {login, register};
}
