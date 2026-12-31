import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/auth/auth_api.dart';
import 'core/auth/auth_scope.dart';
import 'core/l10n/locale_controller.dart';
import 'core/security/secure_store.dart';
import 'l10n/l10n.dart';
import 'screens/session_gate.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // The saved language is restored before the first frame (no flash).
  final prefs = await SharedPreferences.getInstance();
  runApp(
    YalaFixApp(
      localeController: LocaleController(PrefsLocaleStore(prefs)),
      auth: AuthApi(session: SessionStore(PlatformSecureStore())),
    ),
  );
}

class YalaFixApp extends StatelessWidget {
  const YalaFixApp({super.key, required this.localeController, this.auth});

  final LocaleController localeController;

  /// Backend session. Tests omit it and get an in-memory, signed-out one.
  final AuthApi? auth;

  static final AuthApi _signedOut = AuthApi(
    session: SessionStore(MemorySecureStore()),
  );

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      api: auth ?? _signedOut,
      child: LocaleScope(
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
            home: const SessionGate(),
          ),
        ),
      ),
    );
  }
}
