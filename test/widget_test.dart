import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_ledger/main.dart';
import 'package:pocket_ledger/services/ledger_controller.dart';
import 'package:pocket_ledger/services/storage_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  SharedPreferences.setMockInitialValues(<String, Object>{});

  testWidgets('PocketLedger shows its dashboard', (WidgetTester tester) async {
    final LedgerController controller = LedgerController(StorageService());
    await controller.initialize();
    await tester.pumpWidget(PocketLedgerApp(controller: controller));
    await tester.pumpAndSettle();
    expect(find.text('PocketLedger'), findsOneWidget);
    expect(find.text('Financial overview'), findsOneWidget);
  });
}
