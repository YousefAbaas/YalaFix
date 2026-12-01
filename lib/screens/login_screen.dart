import 'package:flutter/material.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home_screen.dart';
import 'signup_flow.dart';
import 'forgot_password_screen.dart';
import 'welcome_screen.dart';
import '../services/auth_api.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();
  String? _emailErr, _passErr;
  bool _isSubmitting = false;

  Future<void> _submit() async {
    setState(() {
      _emailErr = isValidEmail(_email.text) ? null : 'تأكدمن بريدك الإلكتروني';
      _passErr = _pass.text.isEmpty ? 'تأكدمن كلمة المرور' : null;
    });
    if (_emailErr != null || _passErr != null) return;

    setState(() => _isSubmitting = true);
    try {
      final session = await AuthApi.instance.login(
        email: _email.text,
        password: _pass.text,
      );
      if (!mounted) return;

      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => HomeScreen(
            userName: 'بك',
            userEmail: session.user.email,
            onLogout: () {
              AuthApi.instance.logout().then((_) {
                if (!mounted) return;
                Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (_) => const WelcomeScreen()),
                  (_) => false,
                );
              }).catchError((_) {
                if (mounted) showMsg(context, 'تعذّر إنهاء الجلسة محلياً');
              });
            },
          ),
        ),
        (_) => false,
      );
    } on ApiException catch (error) {
      if (!mounted) return;
      if (error.code == 'email_not_verified') {
        setState(() => _emailErr = 'يرجى التحقق من بريدك الإلكتروني قبل تسجيل الدخول');
      } else {
        final message = switch (error.code) {
          'unsupported_role' => 'هذا التطبيق مخصص لحسابات العملاء، وليس حسابات الفنيين.',
          'account_locked' || 'user_inactive' => 'الحساب موقوف أو غير نشط. يرجى التواصل مع الدعم.',
          'request_timeout' => 'انتهت مهلة الاتصال بالخادم. حاول مجدداً.',
          'network_error' => 'تعذر الاتصال بالخادم. تحقق من اتصال الإنترنت.',
          'invalid_credentials' || 'authentication_failed' =>
            'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
          _ when error.statusCode == 401 =>
            'تعذر تسجيل الدخول. تحقق من البريد الإلكتروني وكلمة المرور.',
          _ when error.statusCode == 423 =>
            'الحساب مقفل أو غير نشط. يرجى التواصل مع الدعم.',
          _ => 'تعذّر تسجيل الدخول حالياً. حاول مجدداً.',
        };
        showMsg(context, message);
      }
    } catch (_) {
      if (mounted) showMsg(context, 'حدث خطأ غير متوقع أثناء الاتصال بالخادم.');
    } finally {
      if (mounted) setState(() => _isSubmitting = false);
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
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => const ForgotPasswordScreen())),
          child: const Text('نسيت كلمة المرور',
              style: TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w700,
                  fontSize: 15)),
        ),
      ]),
      bottom: Column(children: [
        PrimaryButton(
          _isSubmitting ? 'جارٍ تسجيل الدخول...' : 'تسجيل الدخول',
          onPressed: _isSubmitting ? null : _submit,
        ),
        const SizedBox(height: 8),
        SecondaryButton('ليس لدي حساب',
            onPressed: () => Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (_) => const SignupFlow()))),
      ]),
    );
  }
}
