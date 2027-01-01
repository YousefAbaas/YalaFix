import 'package:material_ui/material_ui.dart';

import '../core/auth/auth_api.dart';
import '../core/auth/auth_error_text.dart';
import '../core/auth/auth_scope.dart';
import '../core/security/validators.dart';
import '../l10n/l10n.dart';
import '../widgets.dart';

/// Changes the password of the signed-in customer (`POST password/change`).
class ChangePasswordScreen extends StatefulWidget {
  final String email;
  const ChangePasswordScreen({super.key, required this.email});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  static const _sessionCodes = {
    'not_authenticated',
    'missing_refresh_token',
    'refresh_token_reused',
    'token_invalid',
  };

  final _current = TextEditingController();
  final _next = TextEditingController();
  final _confirm = TextEditingController();
  String? _currentErr, _nextErr, _confirmErr, _formErr;
  bool _busy = false;

  Future<void> _submit() async {
    if (_busy) return;
    final l = context.l10n;
    final auth = AuthScope.of(context);
    final navigator = Navigator.of(context);
    setState(() {
      _formErr = null;
      _currentErr = _current.text.isEmpty ? l.errCurrentRequired : null;
      _nextErr = PasswordPolicy.isAcceptable(_next.text, email: widget.email)
          ? null
          : l.errPasswordWeak;
      _confirmErr = _confirm.text == _next.text ? null : l.errPasswordMismatch;
    });
    if (_currentErr != null || _nextErr != null || _confirmErr != null) return;
    setState(() => _busy = true);
    try {
      await auth.changePassword(
        currentPassword: _current.text,
        newPassword: _next.text,
      );
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      navigator.pop();
      messenger.showSnackBar(SnackBar(content: Text(l.passwordUpdated)));
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        if (e.statusCode == 401 && !_sessionCodes.contains(e.code)) {
          _currentErr = l.errCurrentPassword;
        } else {
          _formErr = authErrorText(l, e);
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    _confirm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AuthScaffold(
      title: l.changePasswordTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          AppField(
            label: l.currentPassword,
            hint: l.currentPassword,
            controller: _current,
            obscure: true,
            error: _currentErr,
          ),
          AppField(
            label: l.newPasswordLabel,
            hint: l.newPasswordLabel,
            controller: _next,
            obscure: true,
            error: _nextErr,
          ),
          AppField(
            label: l.confirmPassword,
            hint: l.confirmPasswordHint,
            controller: _confirm,
            obscure: true,
            error: _confirmErr,
          ),
          if (_formErr != null) AuthAlert(_formErr!),
          const SizedBox(height: 16),
          PrimaryButton(
            l.changePasswordAction,
            loading: _busy,
            onPressed: _submit,
          ),
        ],
      ),
      bottom: const SizedBox.shrink(),
    );
  }
}
