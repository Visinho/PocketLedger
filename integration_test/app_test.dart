import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import 'package:pocket_ledger/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('end-to-end test', () {
    testWidgets('verify dashboard and add transaction', (tester) async {
      app.main();
      await tester.pumpAndSettle();

      // Verify that the dashboard loads
      expect(find.text('Balance'), findsOneWidget);

      // Verify that the Add transaction FAB exists and tap it
      final fab = find.byIcon(Icons.add_rounded);
      expect(fab, findsOneWidget);
      await tester.tap(fab);
      await tester.pumpAndSettle();

      // Verify that the add transaction dialog or screen appears
      expect(find.text('New transaction'), findsOneWidget);

      // Enter some details (Title is the first TextFormField)
      await tester.enterText(find.byType(TextFormField).at(0), 'Test Income');
      
      // Enter amount (Amount is the second TextFormField)
      await tester.enterText(find.byType(TextFormField).at(1), '100');

      // Attempt to save (find the save button)
      final saveButton = find.widgetWithText(FilledButton, 'Save transaction');
      expect(saveButton, findsOneWidget);
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      // We should be back on the dashboard and the balance should update (but testing UI presence for now)
      expect(find.text('Balance'), findsOneWidget);
    });
  });
}
