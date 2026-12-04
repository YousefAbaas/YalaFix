import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/l10n/locale_controller.dart';
import 'l10n/l10n.dart';
import 'screens/onboarding_screen.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The saved language is restored before the first frame (no flash).
  final prefs = await SharedPreferences.getInstance();
  runApp(
    YalaFixApp(localeController: LocaleController(PrefsLocaleStore(prefs))),
  );
}

class YalaFixApp extends StatelessWidget {
  const YalaFixApp({super.key, required this.localeController});

  final LocaleController localeController;

  @override
  Widget build(BuildContext context) {
    return LocaleScope(
      controller: localeController,
      child: ListenableBuilder(
        listenable: localeController,
        builder: (context, _) => MaterialApp(
          onGenerateTitle: (c) => c.l10n.appTitle,
          debugShowCheckedModeBanner: false,
          // null = follow the device; direction (RTL/LTR) follows the locale.
          locale: localeController.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          localeListResolutionCallback: resolveLocale,
          theme: buildTheme(),
          home: const OnboardingScreen(),
        ),
      ),
    );
  }
}
