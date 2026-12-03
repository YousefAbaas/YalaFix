import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import '../motion/fade_slide_in.dart';
import 'main_shell.dart';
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
            const FadeSlideIn(dy: 0.15, child: AppLogo(height: 150)),
            const SizedBox(height: 90),
            Staggered(
              index: 2,
              child: PrimaryButton('تسجيل الدخول بالبريد الإلكتروني',
                  onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const LoginScreen()))),
            ),
            const SizedBox(height: 14),
            Staggered(
              index: 3,
              child: SecondaryButton(
              'المتابعة باستخدام Google',
              icon: const GoogleGlyph(),
              // TODO: Google Sign-In (google_sign_in package + Firebase)
              onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const MainShell()),
                  (_) => false),
            )),
            const SizedBox(height: 18),
            TextButton(
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const SignupFlow())),
              child: const Text('إنشاء حساب جديد',
                  style: TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                      fontSize: 15)),
            ),
            const Spacer(),
            const Text('بالمتابعة فأنت توافق على الشروط وسياسة الخصوصية',
                style: TextStyle(fontSize: 13)),
            const SizedBox(height: 24),
          ]),
        ),
      ),
    );
  }
}
