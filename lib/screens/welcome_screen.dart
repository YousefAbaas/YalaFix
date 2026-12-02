import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart';
import 'signup_flow.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: Column(children: [
            const SizedBox(height: 60),
            const AppLogo(height: 150),
            const SizedBox(height: 90),
            PrimaryButton(
              'تسجيل الدخول بالبريد الإلكتروني',
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
              ),
            ),
            const SizedBox(height: 14),
            SecondaryButton(
              'المتابعة باستخدام Google',
              icon: const Text('G',
                style: TextStyle(
                  color: Color(0xFF4285F4),
                  fontWeight: FontWeight.w900,
                  fontSize: 18,
                ),
              ),
              onPressed: () => showMsg(
                context,
                'تسجيل الدخول باستخدام Google غير مفعّل في واجهات الخادم المتاحة حالياً.',
              ),
            ),
            const SizedBox(height: 18),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const SignupFlow()),
              ),
              child: const Text(
                'إنشاء حساب جديد',
                style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
            const Spacer(),
            const Text(
              'بالمتابعة فأنت توافق على الشروط وسياسة الخصوصية',
              style: TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 24),
          ]),
        ),
      ),
    );
  }
}
