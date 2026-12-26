import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/features/home/presentation/screens/pages/home_page.dart';

void main() {
  testWidgets('renders tenant rent savings dashboard and updates on deposit', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomePage(now: DateTime(2026, 12, 24, 19)),
        ),
      ),
    );

    expect(find.text('Good Evening,'), findsOneWidget);
    expect(find.text('Ada Okafor'), findsOneWidget);
    expect(find.text('RENT SAVINGS'), findsOneWidget);
    expect(find.text('75%'), findsOneWidget);
    expect(find.text('₦900,000'), findsOneWidget);
    expect(find.text('of ₦1,200,000 target'), findsOneWidget);
    expect(find.text('Suggested savings'), findsOneWidget);
    expect(find.text('My tenancy'), findsOneWidget);
    expect(find.text('Recent activity'), findsOneWidget);

    // Open deposit sheet and deposit default ₦50,000.
    await tester.ensureVisible(find.text('Add to rent savings'));
    await tester.tap(find.text('Add to rent savings'));
    await tester.pumpAndSettle();

    expect(find.text('Paid securely through our payment partner.'), findsOneWidget);
    expect(find.text('Deposit ₦50,000'), findsOneWidget);

    await tester.tap(find.text('Deposit ₦50,000'));
    await tester.pumpAndSettle();

    expect(find.text('₦950,000'), findsOneWidget);
    expect(find.text('79%'), findsOneWidget);
    expect(find.textContaining('₦50,000 added · Ref TXN'), findsOneWidget);
  });

  testWidgets('preview button jumps to rent target reached state', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomePage(now: DateTime(2026, 12, 24, 19)),
        ),
      ),
    );

    await tester.ensureVisible(find.text('Preview: jump to target reached'));
    await tester.tap(find.text('Preview: jump to target reached'));
    await tester.pumpAndSettle();

    expect(find.text('100%'), findsOneWidget);
    expect(find.text('Rent target reached'), findsOneWidget);
    expect(find.text('Approve transfer to landlord'), findsOneWidget);
    expect(find.text('Suggested savings'), findsNothing);
  });

  testWidgets('notification bell and rate button trigger feedback', (
    tester,
  ) async {
    var notificationsTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomePage(
            onNotificationsTap: () => notificationsTapped = true,
          ),
        ),
      ),
    );

    await tester.tap(find.bySemanticsLabel('Notifications'));
    await tester.pump();
    expect(notificationsTapped, isTrue);

    await tester.ensureVisible(find.text('Rate'));
    await tester.tap(find.text('Rate'));
    await tester.pump();
    expect(
      find.text('Thanks! Your rating was submitted.'),
      findsOneWidget,
    );
  });

  testWidgets('shows greeting matching morning, afternoon, and evening', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomePage(now: DateTime(2026, 12, 24, 9))),
      ),
    );
<<<<<<< HEAD
    expect(find.text('Good Morning,'), findsOneWidget);
=======
    expect(find.text('Good morning,'), findsOneWidget);
>>>>>>> 063b7364e76469ef304e6cfdffc25d31d1d5ca31

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomePage(now: DateTime(2026, 12, 24, 14))),
      ),
    );
<<<<<<< HEAD
    expect(find.text('Good Afternoon,'), findsOneWidget);
=======
    expect(find.text('Good afternoon,'), findsOneWidget);
>>>>>>> 063b7364e76469ef304e6cfdffc25d31d1d5ca31

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: HomePage(now: DateTime(2026, 12, 24, 20))),
      ),
    );
<<<<<<< HEAD
    expect(find.text('Good Evening,'), findsOneWidget);
=======
    expect(find.text('Good evening,'), findsOneWidget);
>>>>>>> 063b7364e76469ef304e6cfdffc25d31d1d5ca31
  });
}
