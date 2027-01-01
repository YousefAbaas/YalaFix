import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../animations.dart';
import '../core/security/attempt_limiter.dart';
import '../core/security/validators.dart';
import '../core/auth/auth_api.dart';
import '../core/auth/auth_error_text.dart';
import '../core/auth/auth_scope.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';

/// 3 steps: 0 = email, 1 = 6-digit code, 2 = new password.
class ForgotFlow extends StatefulWidget {
  const ForgotFlow({super.key});
  @override
  State<ForgotFlow> createState() => _ForgotFlowState();
}

class _ForgotFlowState extends State<ForgotFlow> {
  int _step = 0;
  bool _busy = false;
  final _email = TextEditingController();
  final _code = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  String? _emailErr, _codeErr, _passErr, _confirmErr;

  final _limiter = AttemptLimiter();

  Future<void> _next() async {
    final l = context.l10n;
    final auth = AuthScope.of(context);
    switch (_step) {
      case 0:
        setState(
          () => _emailErr = isValidEmail(_email.text) ? null : l.errEmailCheck,
        );
        if (_emailErr != null) return;
        await _run(() async {
          await auth.requestPasswordReset(_email.text);
          if (!mounted) return;
          showMsg(context, l.resetCodeSent);
          setState(() => _step = 1);
        }, (e) => _emailErr = authErrorText(l, e));
      case 1:
        if (_limiter.isLocked) {
          setState(
            () => _codeErr = l.errTooManyAttempts(_limiter.remaining.inSeconds),
          );
          return;
        }
        setState(
          () => _codeErr = _code.text.length == 6 ? null : l.errOtpLength,
        );
        if (_codeErr == null) setState(() => _step = 2);
      default:
        setState(() {
          _passErr = PasswordPolicy.isAcceptable(_pass.text, email: _email.text)
              ? null
              : l.errPasswordWeak;
          _confirmErr = _confirm.text == _pass.text
              ? null
              : l.errPasswordMismatch;
        });
        if (_passErr != null || _confirmErr != null) return;
        await _run(
          () async {
            await auth.resetPassword(
              email: _email.text,
              code: _code.text,
              newPassword: _pass.text,
            );
            if (!mounted) return;
            final messenger = ScaffoldMessenger.of(context);
            Navigator.of(context).pop();
            messenger.showSnackBar(SnackBar(content: Text(l.passwordChanged)));
          },
          (e) {
            if (e.code == 'token_invalid') {
              // The code is only checked when the password is reset.
              _limiter.registerFailure();
              _code.clear();
              _step = 1;
              _codeErr = authErrorText(l, e);
            } else {
              _passErr = authErrorText(l, e);
            }
          },
        );
    }
  }

  Future<void> _run(
    Future<void> Function() action,
    void Function(ApiException) onError,
  ) async {
    setState(() => _busy = true);
    try {
      await action();
    } on ApiException catch (e) {
      if (mounted) setState(() => onError(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    for (final c in [_email, _code, _pass, _confirm]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _stepBody() => switch (_step) {
    0 => AppField(
      label: context.l10n.enterEmail,
      hint: 'me@mail.com',
      controller: _email,
      keyboardType: TextInputType.emailAddress,
      error: _emailErr,
    ),
    1 => OtpField(
      controller: _code,
      error: _codeErr,
      onChanged: (_) => setState(() => _codeErr = null),
    ),
    _ => Column(
      children: [
        AppField(
          label: context.l10n.password,
          hint: context.l10n.password,
          controller: _pass,
          obscure: true,
          error: _passErr,
        ),
        AppField(
          label: context.l10n.confirmPassword,
          hint: context.l10n.confirmPasswordHint,
          controller: _confirm,
          obscure: true,
          error: _confirmErr,
        ),
      ],
    ),
  };

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: AuthScaffold(
        title: [
          context.l10n.forgotTitle,
          context.l10n.otpTitle,
          context.l10n.newPasswordTitle,
        ][_step],
        body: Column(
          children: [
            const SizedBox(height: 24),
            StepSwitcher(step: _step, child: _stepBody()),
            const SizedBox(height: 8),
            PrimaryButton(context.l10n.next, loading: _busy, onPressed: _next),
          ],
        ),
        bottom: const SizedBox.shrink(),
      ),
    );
  }
}

/// 6 boxes driven by one invisible text field (handles paste/backspace/SMS autofill).
class OtpField extends StatefulWidget {
  final TextEditingController controller;
  final String? error;
  final ValueChanged<String> onChanged;
  const OtpField({super.key, 
    required this.controller,
    required this.onChanged,
    this.error,
  });

  @override
  State<OtpField> createState() => _OtpFieldState();
}

class _OtpFieldState extends State<OtpField> {
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_rebuild);
    _focus.addListener(_rebuild);
  }

  void _rebuild() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.controller.removeListener(_rebuild);
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.controller.text;
    return Column(
      children: [
        Directionality(
          textDirection: TextDirection.ltr,
          child: Stack(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  for (var i = 0; i < 6; i++)
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 46,
                      height: 52,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: widget.error != null
                              ? AppColors.error
                              : (_focus.hasFocus && i == text.length) ||
                                    i < text.length
                              ? AppColors.orange
                              : AppColors.orange.withAlpha(110),
                          width: (_focus.hasFocus && i == text.length)
                              ? 2
                              : 1.2,
                        ),
                      ),
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 140),
                        transitionBuilder: (w, a) =>
                            ScaleTransition(scale: a, child: w),
                        child: Text(
                          i < text.length ? text[i] : '',
                          key: ValueKey('$i${i < text.length ? text[i] : ''}'),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              Positioned.fill(
                child: Opacity(
                  opacity: 0,
                  child: TextField(
                    controller: widget.controller,
                    focusNode: _focus,
                    autofocus: true,
                    keyboardType: TextInputType.number,
                    autofillHints: const [AutofillHints.oneTimeCode],
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    onChanged: widget.onChanged,
                    showCursor: false,
                    enableInteractiveSelection: false,
                  ),
                ),
              ),
            ],
          ),
        ),
        AnimatedSize(
          duration: const Duration(milliseconds: 200),
          child: widget.error == null
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(
                    widget.error!,
                    style: const TextStyle(color: AppColors.error, fontSize: 12),
                  ),
                ),
        ),
      ],
    );
  }
}
