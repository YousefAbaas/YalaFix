import 'package:flutter/material.dart';

import '../../theme.dart';
import '../../widgets.dart';
import 'otp_field.dart';

/// Route name shared by the three steps so the flow can be closed at once.
const _flowRoute = 'forgot-flow';

Route<void> _route(Widget page) => MaterialPageRoute<void>(
    settings: const RouteSettings(name: _flowRoute), builder: (_) => page);

/// Step 1/3 — ask for the account e-mail. (Entry point of the flow.)
class ForgotPasswordFlow extends StatefulWidget {
  const ForgotPasswordFlow({super.key});

  @override
  State<ForgotPasswordFlow> createState() => _ForgotPasswordFlowState();
}

class _ForgotPasswordFlowState extends State<ForgotPasswordFlow> {
  final _email = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  void _next() {
    setState(() => _error =
        isValidEmail(_email.text) ? null : 'تأكدمن بريدك الإلكتروني');
    if (_error != null) return;
    // TODO: request a reset code from your backend for _email.text
    Navigator.of(context).push(_route(const _OtpStep()));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'هل نسيت كلمة المرور',
      body: Column(children: [
        const SizedBox(height: 28),
        AppField(
          label: 'أدخل بريدك الإلكتروني',
          hint: 'me@mail.com',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          error: _error,
        ),
        const SizedBox(height: 28),
        PrimaryButton('التالي', onPressed: _next),
      ]),
      bottom: const SizedBox.shrink(),
    );
  }
}

/// Step 2/3 — six-digit code.
class _OtpStep extends StatefulWidget {
  const _OtpStep();

  @override
  State<_OtpStep> createState() => _OtpStepState();
}

class _OtpStepState extends State<_OtpStep> {
  String _code = '';
  String? _error;

  void _next() {
    if (_code.length < 6) {
      setState(() => _error = 'أدخل الرمز المكوّن من 6 أرقام');
      return;
    }
    // TODO: verify _code with your backend
    setState(() => _error = null);
    Navigator.of(context).push(_route(const _NewPasswordStep()));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'أدخل الرمز',
      body: Column(children: [
        const SizedBox(height: 60),
        OtpField(
          error: _error,
          onChanged: (v) => setState(() {
            _code = v;
            if (_error != null && v.length == 6) _error = null;
          }),
        ),
        const SizedBox(height: 36),
        PrimaryButton('التالي', onPressed: _next),
      ]),
      bottom: const SizedBox.shrink(),
    );
  }
}

/// Step 3/3 — choose the new password.
class _NewPasswordStep extends StatefulWidget {
  const _NewPasswordStep();

  @override
  State<_NewPasswordStep> createState() => _NewPasswordStepState();
}

class _NewPasswordStepState extends State<_NewPasswordStep> {
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  String? _passErr, _confirmErr;

  @override
  void dispose() {
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() {
      _passErr = _pass.text.length < 6 ? 'كلمة المرور 6 أحرف على الأقل' : null;
      _confirmErr =
          _confirm.text == _pass.text ? null : 'كلمتا المرور غير متطابقتين';
    });
    if (_passErr != null || _confirmErr != null) return;
    // TODO: send the new password to your backend
    final messenger = ScaffoldMessenger.of(context);
    Navigator.of(context).popUntil((r) => r.settings.name != _flowRoute);
    messenger.showSnackBar(
        const SnackBar(content: Text('تم تغيير كلمة المرور بنجاح')));
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'كلمة مرور جديدة',
      body: Column(children: [
        const SizedBox(height: 40),
        AppField(
            label: 'كلمة المرور',
            hint: 'كلمة المرور',
            controller: _pass,
            obscure: true,
            error: _passErr),
        AppField(
            label: 'تأكيد كلمة المرور',
            hint: 'ادخل كلمة المرور مجدداً',
            controller: _confirm,
            obscure: true,
            error: _confirmErr),
        const SizedBox(height: 28),
        PrimaryButton('التالي', onPressed: _submit),
      ]),
      bottom: const SizedBox.shrink(),
    );
  }
}
