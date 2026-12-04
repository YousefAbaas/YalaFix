import 'package:flutter/material.dart';

import '../animations.dart';
import '../core/security/validators.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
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
      _emailErr = isValidEmail(_email.text) ? null : context.l10n.errEmailCheck;
      _passErr = _pass.text.isEmpty ? context.l10n.errPasswordCheck : null;
    });
    if (_emailErr != null || _passErr != null) return;
    // TODO: call your auth API / Firebase Auth here
    Navigator.of(context)
        .pushAndRemoveUntil(appRoute(MainShell()), (_) => false);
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
      title: context.l10n.login,
      body: Column(
        children: [
          AppField(
            label: context.l10n.email,
            hint: 'me@mail.com',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            error: _emailErr,
          ),
          AppField(
            label: context.l10n.password,
            hint: context.l10n.password,
            controller: _pass,
            obscure: true,
            error: _passErr,
          ),
          SizedBox(height: 16),
          TextButton(
            onPressed: () => Navigator.of(context).push(appRoute(ForgotFlow())),
            child: Text(
              context.l10n.forgotPassword,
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
          PrimaryButton(context.l10n.login, onPressed: _submit),
          SizedBox(height: 8),
          SecondaryButton(
            context.l10n.noAccount,
            onPressed: () =>
                Navigator.of(context).pushReplacement(appRoute(SignupFlow())),
          ),
        ],
      ),
    );
  }
}
