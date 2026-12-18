/// Centralized API endpoint paths relative to [EnvConfig.apiBaseUrl].
abstract final class ApiEndpoints {
  static const String health = '/health';
  static const String authLogin = '/auth/login';
  static const String authRefresh = '/auth/refresh';
}
