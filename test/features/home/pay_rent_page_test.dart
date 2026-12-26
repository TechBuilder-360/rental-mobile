import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/features/home/presentation/screens/pages/pay_rent_page.dart';

void main() {
  testWidgets('reviews breakdown, authorizes with 4-digit PIN, and completes', (
    tester,
  ) async {
    var startedNewGoal = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PayRentPage(
            onStartNewGoal: () => startedNewGoal = true,
          ),
        ),
      ),
    );

    // Step 1: Review
    expect(find.text('Confirm rent transfer'), findsOneWidget);
    expect(find.text('Chinedu Eze'), findsOneWidget);
    expect(find.text('Palmview Apartments'), findsOneWidget);
    expect(find.text('PAYMENT BREAKDOWN'), findsOneWidget);
    expect(find.text('₦1,200,000'), findsOneWidget);
    expect(find.text('− ₦12,000'), findsOneWidget);
    expect(find.text('₦1,188,000'), findsOneWidget);
    expect(find.text('₦120,000'), findsOneWidget);
    expect(find.text('₦1,320,000'), findsOneWidget);

    await tester.ensureVisible(find.text('Yes, approve'));
    await tester.tap(find.text('Yes, approve'));
    await tester.pumpAndSettle();

    // Step 2: Authorize
    expect(find.text('Authorize payment'), findsNWidgets(2));
    expect(find.text('Enter your transaction PIN'), findsOneWidget);
    expect(find.text('Authorizing ₦1,320,000 total'), findsOneWidget);

    FilledButton authorizeButton() =>
        tester.widget<FilledButton>(find.byType(FilledButton));
    expect(authorizeButton().onPressed, isNull);

    await tester.enterText(find.byType(TextField), '123');
    await tester.pump();
    expect(authorizeButton().onPressed, isNull);

    await tester.enterText(find.byType(TextField), '1234');
    await tester.pump();
    expect(authorizeButton().onPressed, isNotNull);

    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();

    // Step 3: Done
    expect(find.text('Rent paid'), findsOneWidget);
    expect(find.text('Transaction TXN829374'), findsOneWidget);
    expect(find.text('Start your next rent savings goal?'), findsOneWidget);

    await tester.ensureVisible(find.text('Yes, start new goal'));
    await tester.tap(find.text('Yes, start new goal'));
    await tester.pumpAndSettle();

    expect(startedNewGoal, isTrue);
    expect(find.text('Confirm rent transfer'), findsOneWidget);
  });

  testWidgets('biometrics button completes authorization and back returns to review', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: PayRentPage()),
      ),
    );

    await tester.ensureVisible(find.text('Yes, approve'));
    await tester.tap(find.text('Yes, approve'));
    await tester.pumpAndSettle();

    // Back returns from auth step to review step.
    await tester.tap(find.byTooltip('Back'));
    await tester.pumpAndSettle();
    expect(find.text('Confirm rent transfer'), findsOneWidget);

    // Advance again and authorize via biometrics.
    await tester.ensureVisible(find.text('Yes, approve'));
    await tester.tap(find.text('Yes, approve'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Use biometrics'));
    await tester.tap(find.text('Use biometrics'));
    await tester.pumpAndSettle();

    expect(find.text('Rent paid'), findsOneWidget);
  });
}
