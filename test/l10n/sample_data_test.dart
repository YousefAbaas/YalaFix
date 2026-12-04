import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/data/data.dart';
import 'package:yalafix/l10n/generated/app_localizations_ar.dart';
import 'package:yalafix/l10n/generated/app_localizations_en.dart';

void main() {
  group('diagnosis severity by keyword', () {
    final en = SampleData(AppLocalizationsEn());
    final ar = SampleData(AppLocalizationsAr());

    test('English', () {
      expect(en.diagnose('the faucet is dripping').severity, Severity.simple);
      expect(
        en.diagnose('There is a LEAK in the wall').severity,
        Severity.complex,
      );
      expect(en.diagnose('sparks from the breaker').severity, Severity.danger);
    });

    test('Arabic', () {
      expect(ar.diagnose('الحنفية عم تنقّط').severity, Severity.simple);
      expect(ar.diagnose('في تسريب مياه من الجدار').severity, Severity.complex);
      expect(ar.diagnose('فيه شرار من القاطع').severity, Severity.danger);
    });

    test('danger wins when both kinds of keyword appear', () {
      expect(en.diagnose('gas leak').severity, Severity.danger);
    });
  });

  group('plural forms', () {
    test('Arabic uses all CLDR categories', () {
      final l = AppLocalizationsAr();
      expect(l.etaWithinMinutes(0), 'الآن');
      expect(l.etaWithinMinutes(1), 'خلال دقيقة واحدة');
      expect(l.etaWithinMinutes(2), 'خلال دقيقتين');
      expect(l.etaWithinMinutes(5), 'خلال 5 دقائق');
      expect(l.etaWithinMinutes(15), 'خلال 15 دقيقة');
      expect(l.reviewsParen(2), '(تقييمان)');
    });

    test('English singular and plural', () {
      final l = AppLocalizationsEn();
      expect(l.etaWithinMinutes(1), 'Within 1 minute');
      expect(l.etaWithinMinutes(25), 'Within 25 minutes');
      expect(l.reviewsParen(128), '(128 reviews)');
    });
  });

  test('sample technicians are fully localised in both languages', () {
    for (final l in [AppLocalizationsEn(), AppLocalizationsAr()]) {
      final techs = SampleData(l).technicians;
      expect(techs, hasLength(3));
      for (final t in techs) {
        expect(t.name, isNotEmpty);
        expect(t.bio, isNotEmpty);
        expect(t.services.every((s) => s.title.isNotEmpty), isTrue);
      }
    }
  });
}
