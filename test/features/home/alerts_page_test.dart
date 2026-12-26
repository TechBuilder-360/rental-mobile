import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/features/home/presentation/screens/pages/alerts_page.dart';

void main() {
  testWidgets('renders notifications list and handles back action', (
    tester,
  ) async {
    var backTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AlertsPage(onBack: () => backTapped = true),
        ),
      ),
    );

    expect(find.text('Notifications'), findsOneWidget);
    expect(find.text('Rent reminder'), findsOneWidget);
    expect(find.text('2h'), findsOneWidget);
    expect(
      find.text(
        "Your rent is due in 90 days. You're currently ₦100,000 behind your suggested savings target.",
      ),
      findsOneWidget,
    );
    expect(find.text('Deposit confirmed'), findsOneWidget);
    expect(find.text('1d'), findsOneWidget);
    expect(
      find.text('₦250,000 was added to your rent savings. Ref TXN829201.'),
      findsOneWidget,
    );
    expect(find.text('Invitation'), findsOneWidget);
    expect(find.text('6mo'), findsOneWidget);
    expect(
      find.text('You have been invited to join Unit A001 at Kingsley Court.'),
      findsOneWidget,
    );

    await tester.tap(find.byTooltip('Back'));
    await tester.pump();

    expect(backTapped, isTrue);
  });
}
