import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/auth/auth_api.dart';
import '../core/auth/auth_error_text.dart';
import '../core/auth/auth_scope.dart';
import '../core/security/attempt_limiter.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'forgot_flow.dart' show OtpField;

/// Confirms the e-mail address with the 6-digit code, then signs the user in.
/// Pops `true` once the account is verified and signed in.
class VerifyEmailScreen extends StatefulWidget {
  final String email;
  final String password;

  /// Request a fresh code on open (used when sign-in was refused because the
  /// e-mail is not verified); after sign-up the server has just sent one.
  final bool sendCodeOnOpen;

  const VerifyEmailScreen({
    super.key,
    required this.email,
    required this.password,
    this.sendCodeOnOpen = false,
  });

  @override
  State<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends State<VerifyEmailScreen> {
  static const _cooldownSeconds = 30;

  final _code = TextEditingController();
  final _limiter = AttemptLimiter();
  Timer? _timer;
  bool _busy = false;
  bool _verified = false;
  String? _err;
  int _cooldown = 0;

  @override
  void initState() {
    super.initState();
    if (widget.sendCodeOnOpen) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _resend(announce: false),
      );
    } else {
      _startCooldown();
    }
  }

  void _startCooldown() {
    _timer?.cancel();
    _cooldown = _cooldownSeconds;
    _timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) {
        t.cancel();
        return;
      }
      setState(() {
        _cooldown--;
        if (_cooldown <= 0) t.cancel();
      });
    });
  }

  Future<void> _verify() async {
    final l = context.l10n;
    final auth = AuthScope.of(context);
    final navigator = Navigator.of(context);
    if (_limiter.isLocked) {
      setState(
        () => _err = l.errTooManyAttempts(_limiter.remaining.inSeconds),
      );
      return;
    }
    if (_code.text.length != 6) {
      setState(() => _err = l.errOtpLength);
      return;
    }
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      if (!_verified) {
        await auth.confirmEmailVerification(
          email: widget.email,
          code: _code.text,
        );
        _limiter.reset();
        _verified = true;
      }
      await auth.login(email: widget.email, password: widget.password);
      if (!mounted) return;
      navigator.pop(true);
    } on ApiException catch (e) {
      if (!_verified && (e.code == 'token_invalid' || e.statusCode == 400 || e.statusCode == 401)) {
        _limiter.registerFailure();
      }
      if (mounted) setState(() => _err = authErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _resend({bool announce = true}) async {
    if (_cooldown > 0 || _busy) return;
    final l = context.l10n;
    final auth = AuthScope.of(context);
    setState(() {
      _busy = true;
      _err = null;
    });
    try {
      await auth.requestEmailVerification(widget.email);
      if (!mounted) return;
      setState(_startCooldown);
      if (announce) showMsg(context, l.codeResent);
    } on ApiException catch (e) {
      if (mounted) setState(() => _err = authErrorText(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AuthScaffold(
      title: l.verifyEmailTitle,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 24),
          Text(
            l.verifyEmailBody,
            style: const TextStyle(fontSize: 14, height: 1.6, color: AppColors.hint),
          ),
          const SizedBox(height: 4),
          Text(
            widget.email,
            textDirection: TextDirection.ltr,
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
          const SizedBox(height: 24),
          OtpField(
            controller: _code,
            error: _err,
            onChanged: (_) => setState(() => _err = null),
          ),
          const SizedBox(height: 16),
          PrimaryButton(l.verifyAction, loading: _busy, onPressed: _verify),
        ],
      ),
      bottom: SecondaryButton(
        _cooldown > 0 ? '${l.resendCode} ($_cooldown)' : l.resendCode,
        onPressed: _cooldown > 0 ? null : _resend,
      ),
    );
  }
}
