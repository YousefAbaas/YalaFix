import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';

/// Used when the device language is not one we ship.
const fallbackLocale = Locale('en');

bool isSupportedLanguageCode(String code) =>
    AppLocalizations.supportedLocales.any((l) => l.languageCode == code);

/// First device-preferred language we support, otherwise English.
Locale resolveLocale(List<Locale>? preferred, Iterable<Locale> supported) {
  for (final p in preferred ?? const <Locale>[]) {
    for (final s in supported) {
      if (s.languageCode == p.languageCode) return s;
    }
  }
  return fallbackLocale;
}

abstract interface class LocaleStore {
  String? read();
  Future<void> write(String? languageCode);
}

class PrefsLocaleStore implements LocaleStore {
  PrefsLocaleStore(this._prefs);
  final SharedPreferences _prefs;
  static const _key = 'locale_code';

  @override
  String? read() => _prefs.getString(_key);

  @override
  Future<void> write(String? languageCode) async {
    if (languageCode == null) {
      await _prefs.remove(_key);
    } else {
      await _prefs.setString(_key, languageCode);
    }
  }
}

class MemoryLocaleStore implements LocaleStore {
  MemoryLocaleStore([this._code]);
  String? _code;

  @override
  String? read() => _code;

  @override
  Future<void> write(String? languageCode) async => _code = languageCode;
}

/// The user's language choice. `locale == null` means "follow the device".
/// A stored value that is no longer supported is ignored (never trusted).
class LocaleController extends ChangeNotifier {
  LocaleController(this._store) {
    final code = _store.read();
    if (code != null && isSupportedLanguageCode(code)) _locale = Locale(code);
  }

  final LocaleStore _store;
  Locale? _locale;

  Locale? get locale => _locale;

  Future<void> setLocale(Locale? locale) async {
    if (locale != null && !isSupportedLanguageCode(locale.languageCode)) return;
    if (_locale == locale) return;
    _locale = locale;
    notifyListeners();
    await _store.write(locale?.languageCode);
  }
}

class LocaleScope extends InheritedNotifier<LocaleController> {
  const LocaleScope({
    super.key,
    required LocaleController controller,
    required super.child,
  }) : super(notifier: controller);

  static LocaleController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<LocaleScope>();
    assert(scope != null, 'No LocaleScope above this context');
    return scope!.notifier!;
  }
}
