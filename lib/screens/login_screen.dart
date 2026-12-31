import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../core/auth/auth_api.dart';
import '../core/auth/auth_scope.dart';
import '../core/security/validators.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import '../core/auth/auth_error_text.dart';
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
  final _emailFocus = FocusNode(debugLabel: 'login-email');
  final _passwordFocus = FocusNode(debugLabel: 'login-password');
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

    // Dismiss the keyboard only after client-side validation succeeds.
    FocusScope.of(context).unfocus();

    final auth = AuthScope.of(context);
    final navigator = Navigator.of(context);
    setState(() => _loading = true);
    try {
      await auth.login(email: _email.text, password: _pass.text);
      if (!mounted) return;
      unawaited(
        navigator.pushAndRemoveUntil(appRoute(const MainShell()), (_) => false),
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
        navigator.pushAndRemoveUntil(appRoute(const MainShell()), (_) => false),
      );
    }
  }

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: context.l10n.login,
      compact: true,
      showWatermark: false,
      body: Column(
        children: [
          // Keep the fields slightly inset while the actions share one edge.
          AutofillGroup(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Column(
                children: [
                  AppField(
                    key: const ValueKey('login-email-field'),
                    label: context.l10n.email,
                    hint: 'me@mail.com',
                    controller: _email,
                    focusNode: _emailFocus,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    onSubmitted: (_) =>
                        FocusScope.of(context).requestFocus(_passwordFocus),
                    autofillHints: const [AutofillHints.email],
                    autocorrect: false,
                    fillColor: AppColors.blue100,
                    error: _emailErr,
                  ),
                  AppField(
                    key: const ValueKey('login-password-field'),
                    label: context.l10n.password,
                    hint: context.l10n.password,
                    controller: _pass,
                    focusNode: _passwordFocus,
                    obscure: true,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(),
                    autofillHints: const [AutofillHints.password],
                    enableSuggestions: false,
                    autocorrect: false,
                    fillColor: AppColors.blue100,
                    error: _passErr,
                  ),
                ],
              ),
            ),
          ),
          if (_formErr != null) ...[
            AuthAlert(_formErr!),
            if (_needsVerify)
              TextButton(
                onPressed: _verifyNow,
                child: Text(
                  context.l10n.verifyNow,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
          ],
          const SizedBox(height: 16),
          TextButton(
            onPressed: () {
              FocusScope.of(context).unfocus();
              Navigator.of(context).push(appRoute(const ForgotFlow()));
            },
            child: Text(
              context.l10n.forgotPassword,
              style: const TextStyle(
                color: Color(0xC41E3C7E),
                fontWeight: FontWeight.w700,
                fontSize: 16,
                height: 26 / 16,
                decoration: TextDecoration.underline,
                decorationColor: Color(0xC41E3C7E),
              ),
            ),
          ),
          const SizedBox(height: 4),
          PrimaryButton(
            context.l10n.login,
            onPressed: _submit,
            loading: _loading,
          ),
        ],
      ),
      bottom: Column(
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 4),
            child: Divider(color: AppColors.slate200, height: 1),
          ),
          SecondaryButton(
            context.l10n.continueWithGoogle,
            icon: const GoogleGlyph(),
            // TODO: Google Sign-In (google_sign_in package + Firebase)
            onPressed: () {
              FocusScope.of(context).unfocus();
              showMsg(
                context,
                context.l10n.comingSoonTab(context.l10n.continueWithGoogle),
              );
            },
          ),
          const SizedBox(height: 8),
          SecondaryButton(
            context.l10n.createAccount,
            onPressed: () {
              FocusScope.of(context).unfocus();
              Navigator.of(context).pushReplacement(appRoute(const SignupFlow()));
            },
          ),
        ],
      ),
    );
  }
}
