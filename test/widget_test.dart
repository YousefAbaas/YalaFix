import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/main.dart';
import 'package:yalafix/screens/forgot_password_screen.dart';
import 'package:yalafix/screens/home_screen.dart';

void main() {
  testWidgets('application starts with the Arabic onboarding screen', (tester) async {
    await tester.pumpWidget(const YalaFixApp());
    // The session gate resolves (no saved session in tests) before onboarding shows.
    await tester.pumpAndSettle();

    expect(find.text('شخّص العطل بالذكاء الاصطناعي'), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);
  });

  testWidgets('home screen opens the orders tab and filters completed requests', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen(userName: 'ليلى')));

    expect(find.text('أهلاً ليلى'), findsOneWidget);

    await tester.tap(find.text('طلباتي'));
    await tester.pumpAndSettle();

    expect(find.text('طلبات جارية'), findsOneWidget);
    expect(find.textContaining('طلب #1239'), findsOneWidget);
    expect(find.textContaining('طلب #4567'), findsOneWidget);

    await tester.tap(find.text('تم الإنجاز').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('طلب #1239'), findsOneWidget);
    expect(find.textContaining('طلب #4567'), findsNothing);
  });

  testWidgets('password recovery advances from email to verification code UI', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: ForgotPasswordScreen()));

    expect(find.text('نسيت كلمة المرور'), findsOneWidget);
    await tester.enterText(find.byType(TextField).first, 'test@example.com');
    await tester.tap(find.text('إرسال رمز التحقق'));
    await tester.pumpAndSettle();

    expect(find.text('أدخل رمز التحقق المكوّن من 6 أرقام'), findsOneWidget);
    expect(find.text('تأكيد الرمز'), findsOneWidget);
  });
}
