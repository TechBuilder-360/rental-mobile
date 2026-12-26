import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rental_mobile/features/agent/presentation/screens/pages/vacancies_page.dart';

void main() {
  testWidgets('lists verified vacancies, filters by search, and starts intro', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: VacanciesPage()),
      ),
    );

    expect(find.text('Verified vacancies'), findsOneWidget);
    expect(find.text('2 verified homes available'), findsOneWidget);
    expect(find.text('Palmview Apartments · B204'), findsOneWidget);
    expect(find.text('Palmview Apartments · C102'), findsOneWidget);
    expect(find.text('Verified'), findsNWidgets(2));

    // Filter down to a single vacancy.
    await tester.enterText(find.byType(TextField), 'studio');
    await tester.pump();

    expect(find.text('1 verified home available'), findsOneWidget);
    expect(find.text('Palmview Apartments · C102'), findsOneWidget);
    expect(find.text('Palmview Apartments · B204'), findsNothing);

    // Tap CTA and verify toast/snackbar.
    await tester.ensureVisible(find.text('Introduce a renter'));
    await tester.tap(find.text('Introduce a renter'));
    await tester.pump();
    expect(find.text('Introduction started for Unit C102.'), findsOneWidget);

    // Empty search result state.
    await tester.enterText(find.byType(TextField), 'penthouse');
    await tester.pump();

    expect(find.text('0 verified homes available'), findsOneWidget);
    expect(find.text('No matching vacancies'), findsOneWidget);
    expect(
      find.text('Try a different unit or property type.'),
      findsOneWidget,
    );
  });
}
