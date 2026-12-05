import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yalafix/core/auth/auth_api.dart';
import 'package:yalafix/core/security/secure_store.dart';

import '../helpers/pump_app.dart';

Future<(AuthApi, SessionStore)> _signedIn() async {
  final session = SessionStore(MemorySecureStore());
  await session.save(access: 'a', refresh: 'r');
  await session.saveUser(
    jsonEncode({'id': 'u1', 'email': 'c@example.com', 'role': 'CUSTOMER'}),
  );
  final api = AuthApi(
    session: session,
    client: MockClient((_) async => http.Response('{}', 200)),
  );
  return (api, session);
}

void main() {
  testWidgets('account tab shows the signed-in email', (tester) async {
    final (api, _) = await _signedIn();
    await pumpApp(tester, auth: api);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    expect(find.text('Signed in as'), findsOneWidget);
    expect(find.text('c@example.com'), findsOneWidget);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('log out clears the saved session', (tester) async {
    final (api, session) = await _signedIn();
    await pumpApp(tester, auth: api);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(await session.isSignedIn, isFalse);
    expect(find.text('c@example.com'), findsNothing);
  });
}
