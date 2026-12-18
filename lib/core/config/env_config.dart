import 'package:flutter_dotenv/flutter_dotenv.dart';

/// Typed access to environment variables loaded from `.env`.
abstract final class EnvConfig {
  static String _read(String key, String fallback) {
    if (!dotenv.isInitialized) return fallback;
    final value = dotenv.env[key]?.trim();
    return (value == null || value.isEmpty) ? fallback : value;
  }

  static String get appName => _read('APP_NAME', 'Rental Mobile');

  static String get appEnv => _read('APP_ENV', 'development');

  static String get apiBaseUrl =>
      _read('API_BASE_URL', 'http://localhost:8000/api/v1');

  static Duration get apiTimeout {
    final ms = int.tryParse(_read('API_TIMEOUT_MS', '30000')) ?? 30000;
    return Duration(milliseconds: ms);
  }

  static bool get enableNetworkLogs =>
      _read('ENABLE_NETWORK_LOGS', 'false').toLowerCase() == 'true';

  static bool get isDevelopment => appEnv == 'development';
  static bool get isProduction => appEnv == 'production';
}
