import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/core/auth/auth_api.dart';
import 'package:yalafix/core/l10n/locale_controller.dart';
import 'package:yalafix/main.dart';

/// Boots the real app. [savedLanguage] simulates the user's stored choice;
/// [device] simulates the OS language list.
Future<LocaleController> pumpApp(
  WidgetTester tester, {
  String? savedLanguage,
  List<Locale> device = const [Locale('en', 'US')],
  AuthApi? auth,
}) async {
  tester.platformDispatcher.localesTestValue = device;
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
  final controller = LocaleController(MemoryLocaleStore(savedLanguage));
  await tester.pumpWidget(YalaFixApp(localeController: controller, auth: auth));
  await tester.pumpAndSettle();
  return controller;
}

TextDirection directionOf(WidgetTester tester) =>
    Directionality.of(tester.element(find.byType(Scaffold).first));
