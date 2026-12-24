import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:rental_mobile/core/router/route_names.dart';
import 'package:rental_mobile/features/auth/presentation/screens/login_screen.dart';
import 'package:rental_mobile/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:rental_mobile/shared/widgets/otp_field.dart';

void main() {
  testWidgets('validates email and submits normalized email via callback', (
    tester,
  ) async {
    String? sentEmail;

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          onSendCode: (email) => sentEmail = email,
        ),
      ),
    );

    expect(find.text('Log in'), findsOneWidget);
    expect(find.text('Welcome back'), findsOneWidget);
    expect(
      find.text("Enter your email. We'll send a one-time code."),
      findsOneWidget,
    );

    FilledButton sendCodeButton() =>
        tester.widget<FilledButton>(find.byType(FilledButton));
    expect(sendCodeButton().onPressed, isNull);

    await tester.enterText(find.byType(TextFormField), 'not-an-email');
    await tester.pump();
    expect(sendCodeButton().onPressed, isNotNull);

    await tester.ensureVisible(find.text('Send code'));
    await tester.tap(find.text('Send code'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(sentEmail, isNull);

    await tester.enterText(find.byType(TextFormField), '  Ada@Example.com  ');
    await tester.pump();
    await tester.ensureVisible(find.text('Send code'));
    await tester.tap(find.text('Send code'));
    await tester.pump();

    expect(sentEmail, 'ada@example.com');
  });

  testWidgets('navigates from login screen to OTP screen and back', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: RoutePaths.login,
      routes: [
        GoRoute(
          path: RoutePaths.login,
          builder: (context, state) => const LoginScreen(),
        ),
        GoRoute(
          path: RoutePaths.verify,
          builder: (context, state) => OtpVerificationScreen(
            email: state.uri.queryParameters['email'] ?? '',
            flow: OtpVerificationFlow.login,
          ),
        ),
      ],
    );

    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField), 'ada@example.com');
    await tester.pump();
    await tester.ensureVisible(find.text('Send code'));
    await tester.tap(find.text('Send code'));
    await tester.pumpAndSettle();

    expect(find.byType(OtpVerificationScreen), findsOneWidget);
    expect(find.byType(OtpField), findsOneWidget);
    expect(find.textContaining('ada@example.com'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();

    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(OtpVerificationScreen), findsNothing);
  });
}
