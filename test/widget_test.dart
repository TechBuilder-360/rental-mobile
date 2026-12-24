import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/app.dart';
import 'package:rental_mobile/features/onboarding/presentation/screens/onboarding_screen.dart';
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

  testWidgets('renders Santa onboarding screen with features and actions', (
    tester,
  ) async {
    await tester.pumpWidget(const ProviderScope(child: RentalMobileApp()));
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    expect(find.byType(AppLogo), findsOneWidget);
    expect(find.text('Santa'), findsOneWidget);
    expect(
      find.text(
        'Save toward your rent, little by little — and pay your landlord in one tap.',
      ),
      findsOneWidget,
    );
    expect(
      find.text('Rent savings with smart monthly targets'),
      findsOneWidget,
    );
    expect(
      find.text('Only verified landlords and properties'),
      findsOneWidget,
    );
    expect(
      find.text('Tenancies, units and agents in one place'),
      findsOneWidget,
    );
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Log in'), findsOneWidget);
    expect(
      find.text(
        'Payments are processed by a licensed payment provider. Santa is not a bank.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('invokes onboarding action callbacks when tapped', (tester) async {
    var createAccountTapped = false;
    var logInTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OnboardingScreen(
          onCreateAccount: () => createAccountTapped = true,
          onLogIn: () => logInTapped = true,
        ),
      ),
    );

    await tester.ensureVisible(find.text('Create account'));
    await tester.tap(find.text('Create account'));
    await tester.ensureVisible(find.text('Log in'));
    await tester.tap(find.text('Log in'));

    expect(createAccountTapped, isTrue);
    expect(logInTapped, isTrue);
  });
}
