import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/data/data.dart';
import 'package:yalafix/l10n/generated/app_localizations_ar.dart';
import 'package:yalafix/l10n/generated/app_localizations_en.dart';

void main() {
  group('OrderFilter', () {
    test('all matches every status', () {
      for (final s in OrderStatus.values) {
        expect(OrderFilter.all.matches(s), isTrue);
      }
    });

    test('in progress includes diagnosing', () {
      expect(OrderFilter.inProgress.matches(OrderStatus.inProgress), isTrue);
      expect(OrderFilter.inProgress.matches(OrderStatus.diagnosing), isTrue);
      expect(OrderFilter.inProgress.matches(OrderStatus.done), isFalse);
    });

    test('each remaining filter matches exactly its status', () {
      expect(OrderFilter.awaiting.matches(OrderStatus.awaitingApproval), isTrue);
      expect(OrderFilter.awaiting.matches(OrderStatus.cancelled), isFalse);
      expect(OrderFilter.done.matches(OrderStatus.done), isTrue);
      expect(OrderFilter.done.matches(OrderStatus.dispute), isFalse);
      expect(OrderFilter.cancelled.matches(OrderStatus.cancelled), isTrue);
      expect(OrderFilter.cancelled.matches(OrderStatus.done), isFalse);
    });
  });

  group('sample orders', () {
    test('cover every status in both languages', () {
      for (final l in [AppLocalizationsEn(), AppLocalizationsAr()]) {
        final orders = SampleData(l).orders;
        expect(orders.map((o) => o.status).toSet(), OrderStatus.values.toSet());
        expect(orders.every((o) => o.device.trim().isNotEmpty), isTrue);
      }
    });

    test('order titles are localised', () {
      expect(
        AppLocalizationsEn().orderTitle('1239', 'Microwave fault'),
        'Order #1239 - Microwave fault',
      );
      expect(AppLocalizationsAr().orderTitle('1239', 'x'), startsWith('طلب #1239'));
    });
  });
}
