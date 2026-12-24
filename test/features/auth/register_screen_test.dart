import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/features/auth/presentation/screens/register_screen.dart';

void main() {
  testWidgets('validates registration fields and submits normalized email', (
    tester,
  ) async {
    String? submittedEmail;

    await tester.pumpWidget(
      MaterialApp(
        home: RegisterScreen(
          onContinue: (email) => submittedEmail = email,
        ),
      ),
    );

    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Create your account'), findsOneWidget);
    expect(find.text('Everyone starts with one Santa account.'), findsOneWidget);
    expect(
      find.text(
        "We'll send a one-time code to your email to confirm it's you.",
      ),
      findsOneWidget,
    );

    // Submitting empty fields shows the form error alert.
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(
      find.text(
        'Enter your first name, last name, and a valid email address.',
      ),
      findsOneWidget,
    );
    expect(submittedEmail, isNull);

    // Editing a field clears the error message.
    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Ada');
    await tester.pump();

    expect(
      find.text(
        'Enter your first name, last name, and a valid email address.',
      ),
      findsNothing,
    );

    // Invalid email still fails validation.
    await tester.enterText(fields.at(1), 'Okafor');
    await tester.enterText(fields.at(2), 'invalid-email');
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(
      find.text(
        'Enter your first name, last name, and a valid email address.',
      ),
      findsOneWidget,
    );
    expect(submittedEmail, isNull);

    // Valid values submit cleanly with normalized email.
    await tester.enterText(fields.at(2), '  Ada@Example.com  ');
    await tester.ensureVisible(find.text('Continue'));
    await tester.tap(find.text('Continue'));
    await tester.pump();

    expect(submittedEmail, 'ada@example.com');
  });
}
