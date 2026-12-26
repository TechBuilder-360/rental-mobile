import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/features/agent/presentation/screens/agent_screen.dart';

void main() {
  testWidgets('renders agent dashboard stats, placement, vacancies, and CTA', (
    tester,
  ) async {
    var browseTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: AgentScreen(
          now: DateTime(2026, 12, 25, 19),
          onBrowseVacancies: () => browseTapped = true,
        ),
      ),
    );

    expect(find.text('Agent dashboard'), findsOneWidget);
    expect(find.text('Good Evening, Sam'), findsOneWidget);
    expect(find.text('Commission earned'), findsOneWidget);
    expect(find.text('₦75,000'), findsOneWidget);
    expect(find.text('Renter rating'), findsOneWidget);
    expect(find.text('4.8 / 5'), findsOneWidget);
    expect(find.text('Latest placement'), findsOneWidget);
    expect(find.text('Successful'), findsOneWidget);
    expect(find.text('Ada Okafor · Unit 4C'), findsOneWidget);
    expect(
      find.text('Palmview Apartments · ₦1,200,000 annual rent'),
      findsOneWidget,
    );
    expect(find.text('₦75,000 commission recorded'), findsOneWidget);
    expect(find.text('Open vacancies'), findsOneWidget);
    expect(find.text('2 available'), findsOneWidget);
    expect(find.text('Palmview Apartments · B204'), findsOneWidget);
    expect(find.text('Palmview Apartments · C102'), findsOneWidget);
    expect(find.text('Vacant'), findsNWidgets(2));

    await tester.ensureVisible(find.text('Browse vacancies'));
    await tester.tap(find.text('Browse vacancies'));
    await tester.pump();
    expect(browseTapped, isTrue);
  });

  testWidgets('navigates agent bottom navigation tabs', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AgentScreen(now: DateTime(2026, 12, 25, 10)),
      ),
    );

    expect(find.text('Good Morning, Sam'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Sam Adeyemi'), findsOneWidget);
    expect(find.text('Agent account'), findsOneWidget);
  });
}
