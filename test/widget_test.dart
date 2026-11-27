import 'package:championship_manager/models/club.dart';
import 'package:championship_manager/widgets/club_form_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Adding a club requires both a name and a badge',
      (tester) async {
    Club? result;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () async => result = await showClubFormDialog(context),
              child: const Text('Open club form'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open club form'));
    await tester.pumpAndSettle();

    final submit = find.widgetWithText(FilledButton, 'Add club');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter a club name.'), findsOneWidget);
    expect(result, isNull);

    await tester.enterText(find.byType(TextFormField), '  Harbour FC  ');
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Choose a club badge.'), findsOneWidget);
    expect(result, isNull);
  });
}
