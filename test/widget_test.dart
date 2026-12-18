import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/app.dart';
import 'package:rental_mobile/features/home/presentation/screens/home_screen.dart';
import 'package:rental_mobile/features/home/presentation/screens/splash_screen.dart';
import 'package:rental_mobile/shared/widgets/app_logo.dart';

void main() {
  setUpAll(() {
    dotenv.loadFromString(
      envString: '''
APP_NAME=Rental Mobile
APP_ENV=test
API_BASE_URL=http://localhost:8000/api/v1
API_TIMEOUT_MS=15000
ENABLE_NETWORK_LOGS=false
''',
    );
  });

  testWidgets('shows splash screen for 5 seconds then navigates to home', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: RentalMobileApp()));
    await tester.pump();

    // Initially displays splash screen with app logo.
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    // Still on splash screen after 4 seconds.
    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(find.byType(HomeScreen), findsNothing);

    // Switches to home screen once 5 seconds elapse.
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(find.byType(SplashScreen), findsNothing);
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Welcome to Rental Mobile'), findsOneWidget);
    expect(find.text('Environment: test'), findsOneWidget);

    // Theme toggle works on home screen.
    await tester.tap(find.byIcon(Icons.dark_mode_outlined));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.light_mode_outlined), findsOneWidget);
  });
}
