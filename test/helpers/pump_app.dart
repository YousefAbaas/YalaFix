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

  // App-flow tests use pumpAndSettle. Keep decorative infinite animations
  // static here; dedicated motion tests cover the animated behaviour.
  tester.platformDispatcher.accessibilityFeaturesTestValue =
      const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

  final controller = LocaleController(MemoryLocaleStore(savedLanguage));
  await tester.pumpWidget(YalaFixApp(localeController: controller, auth: auth));
  await tester.pumpAndSettle();
  return controller;
}

TextDirection directionOf(WidgetTester tester) =>
    Directionality.of(tester.element(find.byType(Scaffold).first));
