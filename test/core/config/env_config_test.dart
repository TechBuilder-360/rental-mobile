import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/core/config/env_config.dart';

void main() {
  group('EnvConfig', () {
    test('reads values loaded via dotenv', () {
      dotenv.loadFromString(
        envString: '''
APP_NAME=Rental Staging
APP_ENV=staging
API_BASE_URL=https://api.example.com/v1
API_TIMEOUT_MS=12000
ENABLE_NETWORK_LOGS=true
''',
      );

      expect(EnvConfig.appName, 'Rental Staging');
      expect(EnvConfig.appEnv, 'staging');
      expect(EnvConfig.apiBaseUrl, 'https://api.example.com/v1');
      expect(EnvConfig.apiTimeout, const Duration(milliseconds: 12000));
      expect(EnvConfig.enableNetworkLogs, isTrue);
      expect(EnvConfig.isDevelopment, isFalse);
      expect(EnvConfig.isProduction, isFalse);
    });

    test('falls back to defaults when values are blank', () {
      dotenv.loadFromString(
        envString: '''
APP_NAME=
APP_ENV=
API_BASE_URL=
API_TIMEOUT_MS=
ENABLE_NETWORK_LOGS=
''',
      );

      expect(EnvConfig.appName, 'Rental Mobile');
      expect(EnvConfig.appEnv, 'development');
      expect(EnvConfig.apiBaseUrl, 'http://localhost:8000/api/v1');
      expect(EnvConfig.apiTimeout, const Duration(milliseconds: 30000));
      expect(EnvConfig.enableNetworkLogs, isFalse);
      expect(EnvConfig.isDevelopment, isTrue);
    });
  });
}
