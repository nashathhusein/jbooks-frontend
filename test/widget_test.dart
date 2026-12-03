import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:jbooks/main.dart';
import 'package:jbooks/screens/contacts_screen.dart';
import 'package:jbooks/services/contact_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('JBooks launches into LoginScreen', (tester) async {
    await tester.pumpWidget(const JbooksApp());

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text('Welcome back to JBooks.'), findsOneWidget);
    expect(find.text('SIGN IN'), findsOneWidget);
    expect(find.text('© 2026 JBooks. All rights reserved.'), findsOneWidget);
  });

  testWidgets('ContactsScreen switches between Customers and Suppliers tabs', (
    tester,
  ) async {
    await ContactService.instance.ensureLoaded(forceRefresh: true);

    await tester.pumpWidget(const MaterialApp(home: ContactsScreen()));
    await tester.pumpAndSettle();

    expect(find.text('CONTACTS'), findsOneWidget);
    expect(find.text('Customers'), findsOneWidget);
    expect(find.text('Suppliers'), findsOneWidget);
    expect(
      find.text('No customers added yet. Tap + Add Customer to create one.'),
      findsOneWidget,
    );
    expect(find.text('Add Customer'), findsOneWidget);

    await tester.tap(find.text('Suppliers'));
    await tester.pumpAndSettle();

    expect(
      find.text('No suppliers added yet. Tap + Add Supplier to create one.'),
      findsOneWidget,
    );
    expect(find.text('Add Supplier'), findsOneWidget);
  });
}
