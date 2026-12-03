import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/data.dart';
import 'package:yalafix/main.dart';
import 'package:yalafix/widgets.dart';

void main() {
  testWidgets('onboarding skips to the welcome screen', (tester) async {
    await tester.pumpWidget(const YalaFixApp());
    await tester.pumpAndSettle();
    expect(find.text('شخّص العطل بالذكاء الاصطناعي'), findsOneWidget);

    await tester.tap(find.text('تخطي'));
    await tester.pumpAndSettle();
    expect(find.text('إنشاء حساب جديد'), findsOneWidget);
    expect(find.text('تسجيل الدخول بالبريد الإلكتروني'), findsOneWidget);
  });

  test('mock diagnosis classifies severity by keywords', () {
    expect(mockDiagnose('الحنفية عم تنقّط').severity, Severity.simple);
    expect(mockDiagnose('في تسريب مياه من الجدار').severity, Severity.complex);
    expect(mockDiagnose('فيه شرار من القاطع').severity, Severity.danger);
  });

  test('email validation', () {
    expect(isValidEmail('me@mail.com'), isTrue);
    expect(isValidEmail('not-an-email'), isFalse);
  });
}
