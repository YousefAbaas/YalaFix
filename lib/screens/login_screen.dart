import 'package:flutter/material.dart';
import '../features/auth/forgot_password_flow.dart';
import '../theme.dart';
import '../widgets.dart';
import 'main_shell.dart';
import 'signup_flow.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String? _emailErr, _passErr;

  void _submit() {
    setState(() {
      _emailErr = isValidEmail(_email.text) ? null : 'تأكدمن بريدك الإلكتروني';
      _passErr = _pass.text.isEmpty ? 'تأكدمن كلمة المرور' : null;
    });
    if (_emailErr != null || _passErr != null) return;
    // TODO: call your auth API / Firebase Auth here
    Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const MainShell()), (_) => false);
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'تسجيل الدخول',
      body: Column(children: [
        AppField(
            label: 'البريد الإلكتروني',
            hint: 'me@mail.com',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            error: _emailErr),
        AppField(
            label: 'كلمة المرور',
            hint: 'كلمة المرور',
            controller: _pass,
            obscure: true,
            error: _passErr),
        const SizedBox(height: 10),
        PrimaryButton('تسجيل الدخول', onPressed: _submit),
        const SizedBox(height: 14),
        TextButton(
          onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                  builder: (_) => const ForgotPasswordFlow())),
          child: const Text('هل نسيت كلمة المرور؟',
              style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                  decoration: TextDecoration.underline,
                  decorationColor: AppColors.navy)),
        ),
      ]),
      bottom: Column(children: [
        SecondaryButton(
          'المتابعة باستخدام Google',
          icon: const GoogleGlyph(),
          // TODO: Google Sign-In (google_sign_in package + Firebase)
          onPressed: () => showMsg(context, 'قريباً: تسجيل الدخول عبر Google'),
        ),
        const SizedBox(height: 8),
        SecondaryButton('انشاء حساب',
            onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const SignupFlow()))),
      ]),
    );
  }
}
