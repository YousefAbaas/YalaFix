import 'dart:convert';

import 'package:flutter/widgets.dart' show Scrollable;
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yalafix/core/auth/auth_api.dart';
import 'package:yalafix/core/security/secure_store.dart';
import 'package:yalafix/screens/account_screen.dart';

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

/// The Figma profile layout is taller than the test surface, so the lazy list
/// has not built the log-out button (or built it below the fold); bring it
/// fully into view first.
Future<void> _scrollToLogOut(WidgetTester tester) async {
  final logOut = find.text('Log out');
  await tester.scrollUntilVisible(
    logOut,
    200,
    scrollable: find
        .descendant(
          of: find.byType(AccountScreen),
          matching: find.byType(Scrollable),
        )
        .first,
  );
  await tester.ensureVisible(logOut);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('account tab shows the signed-in email', (tester) async {
    final (api, _) = await _signedIn();
    await pumpApp(tester, auth: api);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    expect(find.text('c@example.com'), findsOneWidget);
    await _scrollToLogOut(tester);
    expect(find.text('Log out'), findsOneWidget);
  });

  testWidgets('log out clears the saved session', (tester) async {
    final (api, session) = await _signedIn();
    await pumpApp(tester, auth: api);
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    await _scrollToLogOut(tester);
    await tester.tap(find.text('Log out'));
    await tester.pumpAndSettle();

    expect(await session.isSignedIn, isFalse);
    expect(find.text('c@example.com'), findsNothing);
  });
}
