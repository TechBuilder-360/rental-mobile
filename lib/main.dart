import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/utils/logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  try {
    await dotenv.load(fileName: '.env');
  } catch (error, stackTrace) {
    AppLogger.warning(
      'Failed to load .env file; falling back to default EnvConfig values.',
      error: error,
      stackTrace: stackTrace,
    );
  }

  runApp(const ProviderScope(child: RentalMobileApp()));
}
