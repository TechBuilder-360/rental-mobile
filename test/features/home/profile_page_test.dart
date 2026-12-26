import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/features/home/presentation/screens/pages/profile_page.dart';

void main() {
  testWidgets(
    'renders profile details, switch dashboard menu, settings rows, and log out',
    (tester) async {
      var backTapped = false;
      var personalTapped = false;
      var securityTapped = false;
      var helpTapped = false;
      var loggedOut = false;
      ProfileRole? switchedRole;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ProfilePage(
              onBack: () => backTapped = true,
              onSwitchDashboard: (role) => switchedRole = role,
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
      expect(find.text('Renter account'), findsOneWidget);
      expect(find.text('Switch dashboard'), findsOneWidget);
      expect(find.text('Personal details'), findsOneWidget);
      expect(find.text('Name, phone and email'), findsOneWidget);
      expect(find.text('Security'), findsOneWidget);
      expect(find.text('Transaction PIN and devices'), findsOneWidget);
      expect(find.text('Help & support'), findsOneWidget);
      expect(find.text('FAQs and contact'), findsOneWidget);
      expect(find.text('Log out'), findsOneWidget);
      expect(find.text('Santa preview · Version 1.0'), findsOneWidget);

      // Open Switch dashboard dropdown and select Agent dashboard.
      await tester.tap(find.text('Switch dashboard'));
      await tester.pumpAndSettle();

      expect(find.text('Choose a dashboard'), findsOneWidget);
      expect(find.text('Agent dashboard'), findsOneWidget);
      expect(find.text('Property manager dashboard'), findsOneWidget);

      await tester.tap(find.text('Agent dashboard'));
      await tester.pumpAndSettle();
      expect(switchedRole, ProfileRole.agent);

      // Open again and select Property manager dashboard.
      await tester.tap(find.text('Switch dashboard'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Property manager dashboard'));
      await tester.pumpAndSettle();
      expect(switchedRole, ProfileRole.landlord);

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
    },
  );

  testWidgets('displays role-specific name and label', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: ProfilePage(role: ProfileRole.agent)),
      ),
    );

    expect(find.text('Sam Adeyemi'), findsOneWidget);
    expect(find.text('Agent account'), findsOneWidget);
  });
}
