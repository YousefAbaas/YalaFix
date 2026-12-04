import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yalafix/core/auth/auth_api.dart';
import 'package:yalafix/core/security/secure_store.dart';

import '../helpers/pump_app.dart';

void main() {
  testWidgets('a saved customer session opens the app, not onboarding', (
    tester,
  ) async {
    final session = SessionStore(MemorySecureStore());
    await session.save(access: 'a', refresh: 'r');
    await session.saveUser(
      jsonEncode({'id': 'u1', 'email': 'c@example.com', 'role': 'CUSTOMER'}),
    );
    final api = AuthApi(
      session: session,
      client: MockClient((_) async => http.Response('{}', 200)),
    );

    await pumpApp(tester, auth: api);

    expect(find.text('Diagnose faults with AI'), findsNothing);
    expect(find.text('Messages'), findsWidgets);
  });

  testWidgets('without a session the app starts with onboarding', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.text('Diagnose faults with AI'), findsOneWidget);
  });
}
