import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import '../animations.dart';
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
          child: Column(
            children: [
              const SizedBox(height: 60),
              const FadeSlideIn(
                dy: 24,
                duration: Duration(milliseconds: 600),
                child: AppLogo(height: 150),
              ),
              const SizedBox(height: 90),
              FadeSlideIn(
                index: 2,
                child: PrimaryButton(
                  'تسجيل الدخول بالبريد الإلكتروني',
                  onPressed: () =>
                      Navigator.of(context).push(appRoute(const LoginScreen())),
                ),
              ),
              const SizedBox(height: 14),
              FadeSlideIn(
                index: 3,
                child: SecondaryButton(
                  'المتابعة باستخدام Google',
                  icon: const Text(
                    'G',
                    style: TextStyle(
                      color: Color(0xFF4285F4),
                      fontWeight: FontWeight.w900,
                      fontSize: 18,
                    ),
                  ),
                  // TODO: Google Sign-In (google_sign_in package + Firebase)
                  onPressed: () => Navigator.of(context).pushAndRemoveUntil(
                    appRoute(const MainShell()),
                    (_) => false,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              TextButton(
                onPressed: () =>
                    Navigator.of(context).push(appRoute(const SignupFlow())),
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
            ],
          ),
        ),
      ),
    );
  }
}
