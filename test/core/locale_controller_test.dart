import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/core/l10n/locale_controller.dart';
import 'package:yalafix/l10n/l10n.dart';

void main() {
  const supported = [Locale('ar'), Locale('en')];

  group('resolveLocale', () {
    test('picks the first supported device language', () {
      expect(
        resolveLocale(const [Locale('fr'), Locale('ar', 'SY')], supported),
        const Locale('ar'),
      );
    });

    test('falls back to English when nothing matches or the list is empty', () {
      expect(resolveLocale(const [Locale('de')], supported), fallbackLocale);
      expect(resolveLocale(null, supported), fallbackLocale);
      expect(resolveLocale(const [], supported), fallbackLocale);
    });
  });

  group('LocaleController', () {
    test('restores a saved supported language', () {
      expect(
        LocaleController(MemoryLocaleStore('ar')).locale,
        const Locale('ar'),
      );
    });

    test('ignores a stored value that is not supported', () {
      expect(LocaleController(MemoryLocaleStore('xx')).locale, isNull);
      expect(LocaleController(MemoryLocaleStore('<script>')).locale, isNull);
    });

    test('persists changes and notifies listeners', () async {
      final store = MemoryLocaleStore();
      final c = LocaleController(store);
      var notified = 0;
      c.addListener(() => notified++);

      await c.setLocale(const Locale('en'));
      expect(store.read(), 'en');
      expect(notified, 1);

      await c.setLocale(null);
      expect(store.read(), isNull);
      expect(notified, 2);
    });

    test('refuses an unsupported locale', () async {
      final c = LocaleController(MemoryLocaleStore());
      await c.setLocale(const Locale('xx'));
      expect(c.locale, isNull);
    });

    test('every shipped locale is a language code the app accepts', () {
      for (final l in AppLocalizations.supportedLocales) {
        expect(isSupportedLanguageCode(l.languageCode), isTrue);
      }
    });
  });
}
