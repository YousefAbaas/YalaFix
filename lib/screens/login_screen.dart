import 'dart:async';

import 'package:flutter/material.dart';

import '../animations.dart';
import '../core/auth/auth_api.dart';
import '../core/auth/auth_scope.dart';
import '../core/security/validators.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import '../core/auth/auth_error_text.dart';
import '../art.dart';
import 'verify_email_screen.dart';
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
  String? _emailErr, _passErr, _formErr;
  bool _loading = false;
  bool _needsVerify = false;

  Future<void> _submit() async {
    final l = context.l10n;
    setState(() {
      _emailErr = isValidEmail(_email.text) ? null : l.errEmailCheck;
      _passErr = _pass.text.isEmpty ? l.errPasswordCheck : null;
      _formErr = null;
      _needsVerify = false;
    });
    if (_emailErr != null || _passErr != null) return;

    final auth = AuthScope.of(context);
    final navigator = Navigator.of(context);
    setState(() => _loading = true);
    try {
      await auth.login(email: _email.text, password: _pass.text);
      if (!mounted) return;
      unawaited(
        navigator.pushAndRemoveUntil(appRoute(MainShell()), (_) => false),
      );
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _formErr = authErrorText(l, e);
        _needsVerify = e.code == 'email_not_verified';
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _verifyNow() async {
    final navigator = Navigator.of(context);
    final verified = await navigator.push<bool>(
      appRoute<bool>(
        VerifyEmailScreen(
          email: _email.text.trim(),
          password: _pass.text,
          sendCodeOnOpen: true,
        ),
      ),
    );
    if (verified == true && mounted) {
      unawaited(
        navigator.pushAndRemoveUntil(appRoute(MainShell()), (_) => false),
      );
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          Positioned.fill(child: BlueprintBackground()),
          SafeArea(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  FadeSlideIn(
                    index: 0,
                    child: Center(child: AppLogo(height: 84)),
                  ),
                  SizedBox(height: 28),
                  FadeSlideIn(
                    index: 1,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.login,
                          style: TextStyle(
                            fontSize: 28,
                            height: 1.2,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          l.loginSubtitle,
                          style: TextStyle(
                            fontSize: 14.5,
                            height: 1.5,
                            color: AppColors.slate500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 26),
                  FadeSlideIn(
                    index: 2,
                    child: Column(
                      children: [
                        AppField(
                          label: l.email,
                          hint: 'me@mail.com',
                          controller: _email,
                          keyboardType: TextInputType.emailAddress,
                          fillColor: AppColors.blue100,
                          error: _emailErr,
                          icon: Icons.mail_outline_rounded,
                        ),
                        AppField(
                          label: l.password,
                          hint: l.password,
                          controller: _pass,
                          obscure: true,
                          fillColor: AppColors.blue100,
                          error: _passErr,
                          icon: Icons.lock_outline_rounded,
                        ),
                      ],
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(
                      onPressed: () =>
                          Navigator.of(context).push(appRoute(ForgotFlow())),
                      child: Text(
                        l.forgotPassword,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
                  if (_formErr != null) ...[
                    AuthAlert(_formErr!),
                    if (_needsVerify)
                      TextButton(
                        onPressed: _verifyNow,
                        child: Text(
                          l.verifyNow,
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                  ],
                  SizedBox(height: 10),
                  FadeSlideIn(
                    index: 3,
                    child: PrimaryButton(
                      l.login,
                      onPressed: _submit,
                      loading: _loading,
                    ),
                  ),
                  SizedBox(height: 22),
                  _OrDivider(label: l.orDivider),
                  SizedBox(height: 22),
                  FadeSlideIn(
                    index: 4,
                    child: SecondaryButton(
                      l.continueWithGoogle,
                      icon: GoogleGlyph(),
                      // TODO: Google Sign-In (google_sign_in package + Firebase)
                      onPressed: () => showMsg(
                        context,
                        l.comingSoonTab(l.continueWithGoogle),
                      ),
                    ),
                  ),
                  SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        l.noAccountYet,
                        style: TextStyle(
                          fontSize: 14,
                          color: AppColors.slate500,
                        ),
                      ),
                      TextButton(
                        onPressed: () => Navigator.of(
                          context,
                        ).pushReplacement(appRoute(SignupFlow())),
                        child: Text(
                          l.createAccount,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrDivider extends StatelessWidget {
  final String label;
  const _OrDivider({required this.label});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: Divider(color: AppColors.slate200, height: 1)),
      Padding(
        padding: EdgeInsets.symmetric(horizontal: 14),
        child: Text(
          label,
          style: TextStyle(fontSize: 13, color: AppColors.slate500),
        ),
      ),
      Expanded(child: Divider(color: AppColors.slate200, height: 1)),
    ],
  );
}
