import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yalafix/core/auth/auth_api.dart';
import 'package:yalafix/core/security/secure_store.dart';

import '../helpers/pump_app.dart';

Future<AuthApi> _signedInApi() async {
  final session = SessionStore(MemorySecureStore());
  await session.save(access: 'a', refresh: 'r');
  await session.saveUser(
    jsonEncode({'id': 'u1', 'email': 'c@example.com', 'role': 'CUSTOMER'}),
  );
  return AuthApi(
    session: session,
    client: MockClient((_) async => http.Response('{}', 200)),
  );
}

void main() {
  // The selected tab shows its icon; the others show their label.
  testWidgets('requests tab lists orders and filters them', (tester) async {
    await pumpApp(tester, auth: await _signedInApi());

    await tester.tap(find.text('My requests'));
    await tester.pumpAndSettle();

    expect(find.text('Ongoing requests'), findsOneWidget);
    expect(find.text('Order #1239 - Microwave fault'), findsOneWidget);
    expect(find.text('Order #4567 - Water heater not working'), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byType(AnimatedContainer),
        matching: find.text('Completed'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Order #1239 - Microwave fault'), findsOneWidget);
    expect(find.text('Order #4567 - Water heater not working'), findsNothing);
  });

  testWidgets('search narrows the list and shows the empty state', (tester) async {
    await pumpApp(tester, auth: await _signedInApi());
    await tester.tap(find.text('My requests'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'microwave');
    await tester.pumpAndSettle();
    expect(find.text('Order #1239 - Microwave fault'), findsOneWidget);
    expect(find.text('Order #5678 - TV does not turn on'), findsNothing);

    await tester.enterText(find.byType(TextField), 'zzz');
    await tester.pumpAndSettle();
    expect(find.text('You have no maintenance requests'), findsOneWidget);
  });
}
