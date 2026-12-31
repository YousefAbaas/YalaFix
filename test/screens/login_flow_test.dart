import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yalafix/core/auth/auth_api.dart';
import 'package:yalafix/core/security/secure_store.dart';
import 'package:yalafix/widgets.dart';

import '../helpers/pump_app.dart';

http.Response _json(Object body, [int status = 200]) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json'},
);

AuthApi _api(MockClientHandler handler) => AuthApi(
  session: SessionStore(MemorySecureStore()),
  client: MockClient(handler),
);

Future<void> _openWelcome(WidgetTester tester, AuthApi api) async {
  await pumpApp(tester, auth: api);
  await tester.tap(find.text('Skip'));
  await tester.pumpAndSettle();
}

Future<void> _openLogin(WidgetTester tester, AuthApi api) async {
  await _openWelcome(tester, api);
  await tester.tap(find.text('Log in with email'));
  await tester.pumpAndSettle();
}

Future<void> _submit(WidgetTester tester, String email, String password) async {
  await tester.enterText(find.byType(TextField).at(0), email);
  await tester.enterText(find.byType(TextField).at(1), password);
  final button = find.descendant(
    of: find.byType(PrimaryButton),
    matching: find.text('Log in'),
  );
  await tester.ensureVisible(button);
  await tester.tap(button);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('Google button never opens the app without signing in', (
    tester,
  ) async {
    await _openWelcome(tester, _api((_) async => _json({})));

    await tester.tap(find.text('Continue with Google'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Continue with Google - coming soon'), findsOneWidget);
    expect(find.text('My requests'), findsNothing);
  });

  testWidgets('login actions are grouped and the watermark is hidden', (
    tester,
  ) async {
    await _openLogin(tester, _api((_) async => _json({})));

    expect(find.byType(BrandWatermark), findsNothing);
    expect(find.byType(SecondaryButton), findsNWidgets(2));
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Create account'), findsOneWidget);
  });

  void usePhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    addTearDown(tester.view.resetViewInsets);
  }

  testWidgets('email field stays visible when the keyboard opens', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await _openLogin(tester, _api((_) async => _json({})));

    final email = find.byType(TextField).at(0);
    await tester.tap(email);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(email).focusNode!.hasFocus, isTrue);
    expect(tester.getRect(email).bottom, lessThanOrEqualTo(544));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Next moves focus to password while the keyboard stays open', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await _openLogin(tester, _api((_) async => _json({})));

    final email = find.byType(TextField).at(0);
    final password = find.byType(TextField).at(1);
    await tester.tap(email);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    expect(
      tester.widget<TextField>(email).textInputAction,
      TextInputAction.next,
    );
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(password).focusNode!.hasFocus, isTrue);
    expect(tester.widget<TextField>(password).textInputAction, TextInputAction.done);
    expect(tester.getRect(password).bottom, lessThanOrEqualTo(544));
    expect(tester.takeException(), isNull);
  });

  testWidgets('drag dismisses the keyboard and keeps alternate actions reachable', (
    tester,
  ) async {
    usePhoneViewport(tester);
    await _openLogin(tester, _api((_) async => _json({})));

    final password = find.byType(TextField).at(1);
    await tester.tap(password);
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    await tester.pumpAndSettle();

    await tester.drag(
      find.byType(SingleChildScrollView).first,
      const Offset(0, -240),
    );
    await tester.pumpAndSettle();

    expect(tester.widget<TextField>(password).focusNode!.hasFocus, isFalse);
    tester.view.viewInsets = const FakeViewPadding();
    await tester.pumpAndSettle();

    final google = find.text('Continue with Google');
    await tester.ensureVisible(google);
    await tester.tap(google);
    await tester.pumpAndSettle();

    expect(find.text('Continue with Google - coming soon'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('valid customer login opens the app', (tester) async {
    final api = _api(
      (_) async => _json({
        'success': true,
        'data': {
          'access_token': 'a',
          'refresh_token': 'r',
          'user': {
            'id': 'u1',
            'email': 'c@example.com',
            'full_name': 'Test Customer',
            'account_type': 'CUSTOMER',
            'status': 'ACTIVE',
            'is_email_verified': true,
          },
        },
      }),
    );
    await _openLogin(tester, api);

    await _submit(tester, 'c@example.com', 'secret');

    expect(find.text('My requests'), findsWidgets);
    expect(await api.restoreSession(), isNotNull);
  });

  testWidgets('wrong password shows the localized error and stays on login', (
    tester,
  ) async {
    final api = _api(
      (_) async => _json({
        'error': {'code': 'invalid_credentials', 'message': 'no'},
      }, 401),
    );
    await _openLogin(tester, api);

    await _submit(tester, 'c@example.com', 'wrong');

    expect(find.text('Incorrect email or password'), findsOneWidget);
    expect(find.text('My requests'), findsNothing);
  });

  testWidgets('unverified email explains what to do', (tester) async {
    final api = _api(
      (_) async => _json({
        'error': {'code': 'email_not_verified', 'message': 'verify'},
      }, 403),
    );
    await _openLogin(tester, api);

    await _submit(tester, 'c@example.com', 'secret');

    expect(
      find.text('Please verify your email address before logging in'),
      findsOneWidget,
    );
  });

  testWidgets('a malformed email is rejected without calling the server', (
    tester,
  ) async {
    var calls = 0;
    final api = _api((_) async {
      calls++;
      return _json({});
    });
    await _openLogin(tester, api);

    await _submit(tester, 'not-an-email', 'secret');

    expect(find.text('Check your email address'), findsOneWidget);
    expect(calls, 0);
  });
}
