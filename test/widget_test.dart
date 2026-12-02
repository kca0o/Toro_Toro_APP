import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:toro_toro/main.dart';

void main() {
  // sqflite has no plugin in widget tests, so this only checks navigation.
  // The database itself is covered by the DAO tests.
  testWidgets('HomeShell shows the three tabs and switches between them',
      (WidgetTester tester) async {
    await tester.pumpWidget(const TorotoroApp());

    expect(find.text('Menu'), findsOneWidget);
    expect(find.text('Plan'), findsOneWidget);
    expect(find.text('Orders'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.history));
    await tester.pump();

    expect(find.text('Order Plans coming soon'), findsOneWidget);
  });
}
