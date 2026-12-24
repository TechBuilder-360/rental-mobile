import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/features/home/presentation/screens/profile_page.dart';

void main() {
  testWidgets('renders tenant profile details, menu rows, and log out button', (
    tester,
  ) async {
    var backTapped = false;
    var personalTapped = false;
    var securityTapped = false;
    var helpTapped = false;
    var loggedOut = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ProfilePage(
            onBack: () => backTapped = true,
            onPersonalDetailsTap: () => personalTapped = true,
            onSecurityTap: () => securityTapped = true,
            onHelpSupportTap: () => helpTapped = true,
            onLogOut: () => loggedOut = true,
          ),
        ),
      ),
    );

    expect(find.text('Profile'), findsOneWidget);
    expect(find.text('Ada Okafor'), findsOneWidget);
    expect(find.text('Tenant Account'), findsOneWidget);
    expect(find.text('Personal details'), findsOneWidget);
    expect(find.text('Name, phone and email'), findsOneWidget);
    expect(find.text('Security'), findsOneWidget);
    expect(find.text('Transaction PIN and devices'), findsOneWidget);
    expect(find.text('Help & support'), findsOneWidget);
    expect(find.text('FAQs and contact'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
    expect(find.text('Santa preview · Version 1.0'), findsOneWidget);

    await tester.tap(find.byTooltip('Back'));
    await tester.tap(find.text('Personal details'));
    await tester.tap(find.text('Security'));
    await tester.tap(find.text('Help & support'));
    await tester.ensureVisible(find.text('Log out'));
    await tester.tap(find.text('Log out'));
    await tester.pump();

    expect(backTapped, isTrue);
    expect(personalTapped, isTrue);
    expect(securityTapped, isTrue);
    expect(helpTapped, isTrue);
    expect(loggedOut, isTrue);
  });
}
