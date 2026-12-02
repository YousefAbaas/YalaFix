import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../theme.dart';
import '../widgets.dart';

/// Local UI flow for the password-recovery screens in the Figma file.
/// Connect email delivery and OTP verification to the authentication API
/// before treating a code as genuinely sent or verified.
class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _code = TextEditingController();
  bool _codeStage = false;
  bool _verified = false;
  String? _emailError;
  String? _codeError;

  void _sendCode() {
    setState(() {
      _emailError = isValidEmail(_email.text)
          ? null
          : 'يرجى إدخال بريد إلكتروني صحيح';
    });
    if (_emailError != null) return;

    setState(() {
      _codeStage = true;
      _verified = false;
      _codeError = null;
    });
    showMsg(context,
        'معاينة واجهة فقط: إرسال رمز فعلي يتطلب ربط خدمة البريد الإلكتروني');
  }

  void _verifyCode() {
    setState(() {
      _codeError = _code.text.trim().length == 6
          ? null
          : 'أدخل رمز التحقق المكوّن من 6 أرقام';
    });
    if (_codeError != null) return;

    setState(() => _verified = true);
    showMsg(context,
        'معاينة واجهة فقط: التحقق الفعلي يتطلب ربط خدمة المصادقة');
  }

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final body = _verified
        ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: const [
              Icon(Icons.check_circle_rounded, color: AppColors.success, size: 62),
              SizedBox(height: 18),
              Text('تم التحقق',
                  style: TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w800,
                      fontSize: 20)),
              SizedBox(height: 8),
              Text(
                'اكتملت خطوة التحقق في معاينة الواجهة. يلزم ربط خدمة المصادقة لإكمال إعادة تعيين كلمة المرور.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.hint, height: 1.6),
              ),
            ],
          )
        : _codeStage
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(
                    'أدخل رمز التحقق المكوّن من 6 أرقام',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppColors.navy,
                        fontSize: 15,
                        fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 18),
                  TextField(
                    controller: _code,
                    textAlign: TextAlign.center,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(
                        fontSize: 22,
                        letterSpacing: 12,
                        fontWeight: FontWeight.w700),
                    decoration: InputDecoration(
                      hintText: '------',
                      errorText: _codeError,
                      filled: true,
                      fillColor: AppColors.field,
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(9),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: _sendCode,
                    child: const Text('إعادة إرسال الرمز'),
                  ),
                  const Text(
                    'هذه معاينة للشاشة؛ لن يتم إرسال رمز فعلي قبل ربط خدمة البريد.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.hint, fontSize: 12),
                  ),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppField(
                    label: 'البريد الإلكتروني',
                    hint: 'me@mail.com',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    error: _emailError,
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'أدخل بريدك الإلكتروني للمتابعة إلى خطوة التحقق.',
                    textAlign: TextAlign.right,
                    style: TextStyle(color: AppColors.hint, fontSize: 13),
                  ),
                ],
              );

    final bottom = _verified
        ? PrimaryButton(
            'العودة لتسجيل الدخول',
            onPressed: () => Navigator.of(context).pop(),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              PrimaryButton(
                _codeStage ? 'تأكيد الرمز' : 'إرسال رمز التحقق',
                onPressed: _codeStage ? _verifyCode : _sendCode,
              ),
              if (_codeStage) ...[
                const SizedBox(height: 8),
                SecondaryButton(
                  'تعديل البريد الإلكتروني',
                  onPressed: () => setState(() {
                    _codeStage = false;
                    _code.clear();
                    _codeError = null;
                  }),
                ),
              ],
            ],
          );

    return AuthScaffold(
      title: 'نسيت كلمة المرور',
      body: body,
      bottom: bottom,
    );
  }
}
