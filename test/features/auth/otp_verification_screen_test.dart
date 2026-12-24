import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/features/auth/presentation/screens/otp_verification_screen.dart';
import 'package:rental_mobile/shared/widgets/otp_field.dart';

void main() {
  testWidgets('enables submit after 6 digits for login flow', (tester) async {
    var verified = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OtpVerificationScreen(
          email: 'ada@example.com',
          flow: OtpVerificationFlow.login,
          onVerified: () => verified = true,
        ),
      ),
    );

    expect(find.byType(OtpField), findsOneWidget);
    expect(find.text('Enter your email code'), findsOneWidget);
    expect(find.textContaining('ada@example.com'), findsOneWidget);

    FilledButton submitButton() =>
        tester.widget<FilledButton>(find.byType(FilledButton));
    expect(submitButton().onPressed, isNull);

    await tester.enterText(find.byType(TextField), '12345');
    await tester.pump();
    expect(submitButton().onPressed, isNull);

    await tester.enterText(find.byType(TextField), '123456');
    await tester.pump();
    expect(submitButton().onPressed, isNotNull);

    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pump();

    expect(verified, isTrue);
    expect(
      find.text("Signed in. We've sent a login notification to your email."),
      findsOneWidget,
    );
  });

  testWidgets('displays registration verification copy and resend notice', (
    tester,
  ) async {
    var verified = false;

    await tester.pumpWidget(
      MaterialApp(
        home: OtpVerificationScreen(
          email: 'ada@example.com',
          flow: OtpVerificationFlow.register,
          onVerified: () => verified = true,
        ),
      ),
    );

    expect(find.text('Verify email'), findsOneWidget);
    expect(find.text('Verify & continue'), findsOneWidget);

    await tester.tap(find.text('Resend'));
    await tester.pump();
    expect(
      find.text('A new code was sent to ada@example.com.'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), '654321');
    await tester.pump();

    await tester.ensureVisible(find.text('Verify & continue'));
    await tester.tap(find.text('Verify & continue'));
    await tester.pump();

    expect(verified, isTrue);
    expect(
      find.text('Email verified. Your Santa account is ready.'),
      findsOneWidget,
    );
  });
}
