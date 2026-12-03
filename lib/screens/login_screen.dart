import 'package:flutter/material.dart';

import '../theme.dart';
import '../widgets.dart';
import '../animations.dart';
import 'forgot_flow.dart';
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
    Navigator.of(context)
        .pushAndRemoveUntil(appRoute(const MainShell()), (_) => false);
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
      body: Column(
        children: [
          AppField(
            label: 'البريد الإلكتروني',
            hint: 'me@mail.com',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            error: _emailErr,
          ),
          AppField(
            label: 'كلمة المرور',
            hint: 'كلمة المرور',
            controller: _pass,
            obscure: true,
            error: _passErr,
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () =>
                Navigator.of(context).push(appRoute(const ForgotFlow())),
            child: const Text(
              'نسيت كلمة المرور',
              style: TextStyle(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
                fontSize: 15,
              ),
            ),
          ),
        ],
      ),
      bottom: Column(
        children: [
          PrimaryButton('تسجيل الدخول', onPressed: _submit),
          const SizedBox(height: 8),
          SecondaryButton(
            'ليس لدي حساب',
            onPressed: () =>
                Navigator.of(context)
                    .pushReplacement(appRoute(const SignupFlow())),
          ),
        ],
      ),
    );
  }
}
