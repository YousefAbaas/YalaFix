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

class YalaFixApp extends StatefulWidget {
  const YalaFixApp({super.key, required this.localeController, this.auth});

  final LocaleController localeController;

  /// Backend session. Tests omit it and get an in-memory, signed-out one.
  final AuthApi? auth;

  static final AuthApi _signedOut = AuthApi(
    session: SessionStore(MemorySecureStore()),
  );

  @override
  State<YalaFixApp> createState() => _YalaFixAppState();
}

class _YalaFixAppState extends State<YalaFixApp> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  AuthApi? _boundAuth;

  AuthApi get _effectiveAuth => widget.auth ?? YalaFixApp._signedOut;

  @override
  void initState() {
    super.initState();
    _bindSessionClearedListener(_effectiveAuth);
  }

  @override
  void didUpdateWidget(covariant YalaFixApp oldWidget) {
    super.didUpdateWidget(oldWidget);
    final previous = oldWidget.auth ?? YalaFixApp._signedOut;
    final next = _effectiveAuth;
    if (!identical(previous, next)) {
      previous.setSessionClearedListener(null);
      _bindSessionClearedListener(next);
    }
  }

  void _bindSessionClearedListener(AuthApi api) {
    _boundAuth = api;
    api.setSessionClearedListener(_handleSessionCleared);
  }

  void _handleSessionCleared() {
    final navigator = _navigatorKey.currentState;
    if (navigator == null) return;

    navigator.pushAndRemoveUntil<void>(
      MaterialPageRoute<void>(builder: (_) => const SessionGate()),
      (_) => false,
    );
  }

  @override
  void dispose() {
    _boundAuth?.setSessionClearedListener(null);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScope(
      api: _effectiveAuth,
      child: LocaleScope(
        controller: widget.localeController,
        child: ListenableBuilder(
          listenable: widget.localeController,
          builder: (context, _) => MaterialApp(
            navigatorKey: _navigatorKey,
            onGenerateTitle: (c) => c.l10n.appTitle,
            debugShowCheckedModeBanner: false,
            // null = follow the device; direction (RTL/LTR) follows the locale.
            locale: widget.localeController.locale,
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
