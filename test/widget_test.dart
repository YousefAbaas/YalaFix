import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:yalafix/core/auth/auth_api.dart';
import 'package:yalafix/core/security/secure_store.dart';

import 'helpers/pump_app.dart';

void main() {
  testWidgets('English device: onboarding is English and LTR', (tester) async {
    await pumpApp(tester);
    expect(find.text('Diagnose faults with AI'), findsOneWidget);
    expect(directionOf(tester), TextDirection.ltr);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Create a new account'), findsOneWidget);
    expect(find.text('Log in with email'), findsOneWidget);
  });

  testWidgets('saved Arabic choice wins over an English device and is RTL', (
    tester,
  ) async {
    await pumpApp(tester, savedLanguage: 'ar');
    expect(find.text('شخّص العطل بالذكاء الاصطناعي'), findsOneWidget);
    expect(directionOf(tester), TextDirection.rtl);
  });

  testWidgets('unsupported device language falls back to English', (
    tester,
  ) async {
    await pumpApp(tester, device: const [Locale('de', 'DE')]);
    expect(find.text('Diagnose faults with AI'), findsOneWidget);
  });

  testWidgets('Arabic device language is followed automatically', (
    tester,
  ) async {
    await pumpApp(tester, device: const [Locale('ar', 'SY')]);
    expect(find.text('شخّص العطل بالذكاء الاصطناعي'), findsOneWidget);
    expect(directionOf(tester), TextDirection.rtl);
  });

  testWidgets('switching language at runtime updates text and direction', (
    tester,
  ) async {
    final controller = await pumpApp(tester);
    expect(directionOf(tester), TextDirection.ltr);

    await controller.setLocale(const Locale('ar'));
    await tester.pumpAndSettle();
    expect(find.text('شخّص العطل بالذكاء الاصطناعي'), findsOneWidget);
    expect(directionOf(tester), TextDirection.rtl);

    await controller.setLocale(null); // back to the device language
    await tester.pumpAndSettle();
    expect(find.text('Diagnose faults with AI'), findsOneWidget);
  });

  testWidgets('forgot-password flow validates each step', (tester) async {
    await pumpApp(
      tester,
      auth: AuthApi(
        session: SessionStore(MemorySecureStore()),
        client: MockClient((_) async => http.Response('{"success":true}', 200)),
      ),
    );
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Log in with email'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Forgot password?'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Check your email address'), findsOneWidget);

    await tester.enterText(find.byType(TextField).first, 'me@mail.com');
    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the code'), findsWidgets);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();
    expect(find.text('Enter the 6-digit code'), findsOneWidget);
  });
}
