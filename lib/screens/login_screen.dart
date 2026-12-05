import 'dart:async';

import 'package:flutter/material.dart';

import '../animations.dart';
import '../core/auth/auth_api.dart';
import '../core/auth/auth_scope.dart';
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
  String? _emailErr, _passErr, _formErr;
  bool _loading = false;

  Future<void> _submit() async {
    final l = context.l10n;
    setState(() {
      _emailErr = isValidEmail(_email.text) ? null : l.errEmailCheck;
      _passErr = _pass.text.isEmpty ? l.errPasswordCheck : null;
      _formErr = null;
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
      setState(() => _formErr = _authErrorText(l, e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  String _authErrorText(AppLocalizations l, ApiException e) => switch (e.code) {
    'network_error' => l.errNetwork,
    'request_timeout' => l.errTimeout,
    'unsupported_role' => l.errCustomerOnly,
    'email_not_verified' => l.errEmailNotVerified,
    _ => switch (e.statusCode) {
      400 || 401 => l.errLoginInvalid,
      423 => l.errAccountLocked,
      _ => l.errGeneric,
    },
  };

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
          // Figma: the fields sit 12pt further in than the buttons.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                AppField(
                  label: context.l10n.email,
                  hint: 'me@mail.com',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  fillColor: AppColors.blue100,
                  error: _emailErr,
                ),
                AppField(
                  label: context.l10n.password,
                  hint: context.l10n.password,
                  controller: _pass,
                  obscure: true,
                  fillColor: AppColors.blue100,
                  error: _passErr,
                ),
              ],
            ),
          ),
          if (_formErr != null)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text(
                  _formErr!,
                  style: TextStyle(color: AppColors.error, fontSize: 14),
                ),
              ),
            ),
          SizedBox(height: 20),
          // Figma places the link above the login button.
          TextButton(
            onPressed: () => Navigator.of(context).push(appRoute(ForgotFlow())),
            child: Text(
              context.l10n.forgotPassword,
              style: TextStyle(
                color: Color(0xC41E3C7E), // blue/700 @ 77%
                fontWeight: FontWeight.w700,
                fontSize: 16,
                height: 26 / 16,
                decoration: TextDecoration.underline,
                decorationColor: Color(0xC41E3C7E),
              ),
            ),
          ),
          PrimaryButton(
            context.l10n.login,
            onPressed: _submit,
            loading: _loading,
          ),
        ],
      ),
      bottom: Column(
        children: [
          SecondaryButton(
            context.l10n.continueWithGoogle,
            icon: GoogleGlyph(),
            // TODO: Google Sign-In (google_sign_in package + Firebase)
            onPressed: () => showMsg(
              context,
              context.l10n.comingSoonTab(context.l10n.continueWithGoogle),
            ),
          ),
          SizedBox(height: 8),
          SecondaryButton(
            context.l10n.createAccount,
            onPressed: () =>
                Navigator.of(context).pushReplacement(appRoute(SignupFlow())),
          ),
        ],
      ),
    );
  }
}
