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

  testWidgets('a rejected refresh returns the app to onboarding', (tester) async {
    final session = SessionStore(MemorySecureStore());
    await session.save(access: 'expired-access', refresh: 'rejected-refresh');
    await session.saveUser(
      jsonEncode({'id': 'u1', 'email': 'c@example.com', 'role': 'CUSTOMER'}),
    );
    final api = AuthApi(
      session: session,
      client: MockClient((request) async {
        if (request.url.path.endsWith('/auth/refresh')) {
          return http.Response(
            '{"error":{"code":"refresh_token_rejected"}}',
            401,
            headers: {'content-type': 'application/json'},
          );
        }
        return http.Response(
          '{"error":{"code":"token_expired"}}',
          401,
          headers: {'content-type': 'application/json'},
        );
      }),
    );

    await pumpApp(tester, auth: api);
    expect(find.text('Messages'), findsWidgets);

    await expectLater(
      api.authorizedSend('GET', '/api/v1/private'),
      throwsA(isA<ApiException>()),
    );
    await tester.pumpAndSettle();

    expect(await session.accessToken, isNull);
    expect(await session.refreshToken, isNull);
    expect(find.text('Diagnose faults with AI'), findsOneWidget);
    expect(find.text('Messages'), findsNothing);
  });

}
