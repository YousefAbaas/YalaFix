import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import '../motion/motion.dart';
import '../motion/shake.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart';
import 'permissions_screen.dart';

const _termsOrange = Color(0xFFC77D0A);

/// 3 steps: 0 = account info, 1 = map location, 2 = address details.
class SignupFlow extends StatefulWidget {
  const SignupFlow({super.key});
  @override
  State<SignupFlow> createState() => _SignupFlowState();
}

class _SignupFlowState extends State<SignupFlow> {
  int _step = 0;
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final _gov = TextEditingController();
  final _city = TextEditingController();
  final _area = TextEditingController();
  final _extra = TextEditingController();
  bool _agreed = false, _termsErr = false;
  int _termsTick = 0;
  String? _nameErr, _emailErr, _passErr, _confirmErr;
  String? _govErr, _cityErr, _areaErr;
  double? _lat, _lng;

  bool _validateAccount() {
    setState(() {
      _nameErr = _name.text.trim().isEmpty ? 'أدخل اسمك الكامل' : null;
      _emailErr = isValidEmail(_email.text) ? null : 'تأكدمن بريدك الإلكتروني';
      _passErr = _pass.text.length < 6 ? 'كلمة المرور 6 أحرف على الأقل' : null;
      _confirmErr = _confirm.text == _pass.text ? null : 'كلمتا المرور غير متطابقتين';
      _termsErr = !_agreed;
      if (!_agreed) _termsTick++;
    });
    return [_nameErr, _emailErr, _passErr, _confirmErr].every((e) => e == null) &&
        _agreed;
  }

  bool _validateAddress() {
    setState(() {
      _govErr = _gov.text.trim().isEmpty ? 'أدخل المحافظة' : null;
      _cityErr = _city.text.trim().isEmpty ? 'أدخل المدينة' : null;
      _areaErr = _area.text.trim().isEmpty ? 'أدخل الحي أو المنطقة' : null;
    });
    return [_govErr, _cityErr, _areaErr].every((e) => e == null);
  }

  void _next() {
    if (_step == 0 && !_validateAccount()) return;
    if (_step == 1 && _lat == null) {
      showMsg(context, 'اضغط "استخدم موقعي الحالي" أولاً');
      return;
    }
    if (_step == 2) {
      if (!_validateAddress()) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) => PermissionsScreen(userName: _name.text.trim())));
      return;
    }
    setState(() => _step++);
  }

  Future<void> _useCurrentLocation() async {
    try {
      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied ||
          perm == LocationPermission.deniedForever) {
        if (mounted) showMsg(context, 'يرجى السماح بالوصول إلى الموقع');
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
    } catch (_) {
      if (mounted) showMsg(context, 'تعذّر تحديد الموقع');
    }
  }

  @override
  void dispose() {
    for (final c in [_name, _email, _pass, _confirm, _gov, _city, _area, _extra]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _accountStep() => Column(children: [
        AppField(label: 'الاسم الكامل', hint: 'اسمك', controller: _name, error: _nameErr),
        AppField(
            label: 'البريد الإلكتروني',
            hint: 'me@mail.com',
            controller: _email,
            keyboardType: TextInputType.emailAddress,
            error: _emailErr),
        AppField(label: 'كلمة المرور', hint: 'كلمة المرور', controller: _pass, obscure: true, error: _passErr),
        AppField(
            label: 'تأكيد كلمة المرور',
            hint: 'ادخل كلمة المرور مجدداً',
            controller: _confirm,
            obscure: true,
            error: _confirmErr),
        Shake(
          trigger: _termsErr ? _termsTick : null,
          child: Row(children: [
            Checkbox(
              value: _agreed,
              shape:
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
              side: BorderSide(
                  color: _termsErr ? AppColors.error : AppColors.orange,
                  width: 1.5),
              onChanged: (v) => setState(() {
                _agreed = v ?? false;
                _termsErr = false;
              }),
            ),
            Expanded(
                child: AnimatedDefaultTextStyle(
              duration: Motion.base,
              style: TextStyle(
                  fontSize: 13,
                  color: _termsErr ? AppColors.error : _termsOrange),
              child: const Text('أوافق على الشروط وسياسة الخصوصية'),
            )),
          ]),
        ),
      ]);

  Widget _mapStep() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('الموقع', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        // TODO: replace with a real map (google_maps_flutter / flutter_map)
        Container(
          height: 240,
          width: double.infinity,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.primary),
          ),
          child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
            // Drops in on entry and again once a location is captured.
            TweenAnimationBuilder<double>(
              key: ValueKey(_lat),
              tween: Tween<double>(begin: -28, end: 0),
              duration: Motion.slow + Motion.base,
              curve: Curves.bounceOut,
              builder: (context, dy, child) => Opacity(
                opacity: (1 + dy / 28).clamp(0.0, 1.0),
                child: Transform.translate(offset: Offset(0, dy), child: child),
              ),
              child: const Icon(Icons.location_on,
                  color: Color(0xFFDC2626), size: 52),
            ),
            if (_lat != null)
              Text('${_lat!.toStringAsFixed(4)} , ${_lng!.toStringAsFixed(4)}',
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(color: AppColors.hint)),
          ]),
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          height: 42,
          child: OutlinedButton(
            onPressed: _useCurrentLocation,
            style: OutlinedButton.styleFrom(
              backgroundColor: const Color(0xFFEFF8F8),
              foregroundColor: AppColors.navy,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
            ),
            child: const Text('استخدم موقعي الحالي', style: TextStyle(fontWeight: FontWeight.w700)),
          ),
        ),
        const SizedBox(height: 10),
        const Text('لا يُعرض موقعك الدقيق للفني قبل قبول الطلب ولكن يرى موقع تقريبي فقط',
            style: TextStyle(fontSize: 13, height: 1.5)),
      ]);

  Widget _addressStep() => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppField(label: 'المحافظة', hint: 'محافظتك', controller: _gov, error: _govErr),
        AppField(label: 'المدينة', hint: 'مدينتك', controller: _city, error: _cityErr),
        AppField(label: 'الحي أو المنطقة', hint: 'اسم الحي / المنطقة', controller: _area, error: _areaErr),
        AppField(
            label: 'تفاصيل إضافية (اختياري)',
            hint: 'وصف إضافي: اسم الشارع / البناء / الطابق',
            controller: _extra),
        const Text('سيحفظ هذا الموقع ك "العنوان الرئيسي" و يمكنك تعديله عند تقديم طلب صيانة',
            style: TextStyle(fontSize: 13, height: 1.5, color: _termsOrange)),
      ]);

  @override
  Widget build(BuildContext context) {
    final steps = [_accountStep(), _mapStep(), _addressStep()];
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _step--);
      },
      child: AuthScaffold(
        title: 'إنشاء حساب',
        body: KeyedSubtree(key: ValueKey(_step), child: steps[_step]),
        bottom: Column(children: [
          StepDots(_step),
          const SizedBox(height: 20),
          PrimaryButton(_step == 1 ? 'تأكيد الموقع' : 'التالي', onPressed: _next),
          if (_step == 0) ...[
            const SizedBox(height: 8),
            SecondaryButton('لدي حساب مسبقاً',
                onPressed: () => Navigator.of(context).pushReplacement(
                    MaterialPageRoute(builder: (_) => const LoginScreen()))),
          ],
        ]),
      ),
    );
  }
}
