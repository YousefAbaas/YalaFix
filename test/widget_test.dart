import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yalafix/main.dart';
import 'package:yalafix/screens/app_entry_screen.dart';
import 'package:yalafix/screens/forgot_password_screen.dart';
import 'package:yalafix/screens/home_screen.dart';
import 'package:yalafix/screens/onboarding_screen.dart';
import 'package:yalafix/services/auth_api.dart';

void main() {
  testWidgets('application starts with the Arabic onboarding screen', (tester) async {
    await tester.pumpWidget(const YalaFixApp(home: OnboardingScreen()));

    expect(find.text('شخّص العطل بالذكاء الاصطناعي'), findsOneWidget);
    expect(find.text('تخطي'), findsOneWidget);
  });

  testWidgets('startup restores a saved customer session', (tester) async {
    final session = AuthSession(
      accessToken: 'access-token',
      refreshToken: 'refresh-token',
      user: const AuthUser(
        id: 'customer-1',
        email: 'customer@example.com',
        role: 'CUSTOMER',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: AppEntryScreen(restoreSession: () async => session),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('startup shows onboarding when no session is saved', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: AppEntryScreen(restoreSession: () async => null),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('شخّص العطل بالذكاء الاصطناعي'), findsOneWidget);
  });

  testWidgets('home screen opens the orders tab and filters completed requests', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: HomeScreen()));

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
