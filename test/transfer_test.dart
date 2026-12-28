import 'package:dvfa/dashboard_screen.dart';
import 'package:dvfa/transfer_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Transfer button opens an empty transfer form', (tester) async {
    // A small phone, so an overflowing Dashboard fails the test too.
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const MaterialApp(home: DashboardScreen()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Transfer'));
    await tester.pumpAndSettle();

    expect(find.byType(TransferScreen), findsOneWidget);
    expect(find.textContaining('Successfully transferred'), findsNothing);

    await tester.enterText(find.byType(TextField).at(0), '12345678');
    await tester.enterText(find.byType(TextField).at(1), '50');
    await tester.tap(find.text('TRANSFER'));
    await tester.pump();
    expect(find.text('Successfully transferred \$50 to 12345678'), findsOneWidget);
  });
}
