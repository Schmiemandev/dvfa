import 'package:dvfa/dashboard_screen.dart';
import 'package:dvfa/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _login(WidgetTester tester) async {
  await tester.enterText(find.byType(TextField).at(0), '88888888');
  await tester.enterText(find.byType(TextField).at(1), '1234');
  await tester.tap(find.text('LOGIN'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('logging out returns to a working login screen', (tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    await tester.pumpAndSettle();

    await _login(tester);
    expect(find.byType(DashboardScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();
    expect(find.byType(LoginScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);

    await _login(tester);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
