import 'package:material_ui/material_ui.dart';
import 'package:geolocator/geolocator.dart';

import '../animations.dart';
import '../core/security/text_sanitizer.dart';
import '../core/security/validators.dart';
import '../core/auth/auth_api.dart';
import '../core/auth/auth_error_text.dart';
import '../core/auth/auth_scope.dart';
import 'verify_email_screen.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'login_screen.dart';
import 'permissions_screen.dart';
import 'package:latlong2/latlong.dart';
import '../location_picker.dart';

/// Sign-up stages: 0 = account info (creates the account and sends the
/// e-mail code), then the code screen, 1 = map location, 2 = address details.
/// From stage 1 on the account exists and the user is signed in, so going
/// back to the account form is not offered.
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
  String? _nameErr, _emailErr, _passErr, _confirmErr;
  String? _govErr, _cityErr, _areaErr;
  double? _lat, _lng;
  bool _busy = false;
  String? _formErr, _registeredEmail, _registeredPassword;

  bool _validateAccount() {
    setState(() {
      _nameErr = _name.text.trim().length < 2
          ? context.l10n.errNameRequired
          : null;
      _emailErr = isValidEmail(_email.text) ? null : context.l10n.errEmailCheck;
      _passErr = PasswordPolicy.isAcceptable(_pass.text, email: _email.text)
          ? null
          : context.l10n.errPasswordWeak;
      _confirmErr = _confirm.text == _pass.text
          ? null
          : context.l10n.errPasswordMismatch;
      _termsErr = !_agreed;
    });
    return [
          _nameErr,
          _emailErr,
          _passErr,
          _confirmErr,
        ].every((e) => e == null) &&
        _agreed;
  }

  bool _validateAddress() {
    setState(() {
      _govErr = _gov.text.trim().isEmpty
          ? context.l10n.errGovernorateRequired
          : null;
      _cityErr = _city.text.trim().isEmpty
          ? context.l10n.errCityRequired
          : null;
      _areaErr = _area.text.trim().isEmpty
          ? context.l10n.errDistrictRequired
          : null;
    });
    return [_govErr, _cityErr, _areaErr].every((e) => e == null);
  }

  Future<void> _registerAndVerify() async {
    final l = context.l10n;
    final auth = AuthScope.of(context);
    final navigator = Navigator.of(context);
    final email = normalizeEmail(_email.text);
    final password = _pass.text;
    if (_registeredEmail == email && _registeredPassword != password) {
      // The account already exists with the first password; signing in after
      // verification would fail with the new one.
      setState(() => _passErr = l.errPasswordChangedAfterSignup);
      return;
    }
    setState(() {
      _busy = true;
      _formErr = null;
    });
    try {
      if (_registeredEmail != email) {
        await auth.registerCustomer(
          fullName: sanitizeChatText(_name.text, maxLength: 150),
          email: email,
          password: password,
        );
        _registeredEmail = email;
        _registeredPassword = password;
      }
      if (!mounted) return;
      final verified = await navigator.push<bool>(
        appRoute<bool>(VerifyEmailScreen(email: email, password: password)),
      );
      if (verified == true && mounted) setState(() => _step = 1);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() {
        final text = authErrorText(l, e);
        if (e.code == 'email_already_registered') {
          _emailErr = text;
        } else {
          _formErr = text;
        }
      });
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _next() async {
    if (_busy) return;
    if (_step == 0) {
      if (!_validateAccount()) return;
      await _registerAndVerify();
      return;
    }
    if (_step == 1 && _lat == null) {
      showMsg(context, context.l10n.errUseLocationFirst);
      return;
    }
    if (_step == 2) {
      if (!_validateAddress()) return;
      Navigator.of(context).pushReplacement(
        appRoute(
          PermissionsScreen(
            userName: sanitizeChatText(_name.text, maxLength: 150),
          ),
        ),
      );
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
        if (mounted) showMsg(context, context.l10n.errLocationPermission);
        return;
      }
      final pos = await Geolocator.getCurrentPosition();
      if (!mounted) return;
      setState(() {
        _lat = pos.latitude;
        _lng = pos.longitude;
      });
    } catch (_) {
      if (mounted) showMsg(context, context.l10n.errLocationFailed);
    }
  }

  @override
  void dispose() {
    for (final c in [
      _name,
      _email,
      _pass,
      _confirm,
      _gov,
      _city,
      _area,
      _extra,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  Widget _accountStep() => Column(
    children: [
      AppField(
        label: context.l10n.fullName,
        hint: context.l10n.fullNameHint,
        controller: _name,
        error: _nameErr,
      ),
      AppField(
        label: context.l10n.email,
        hint: 'me@mail.com',
        controller: _email,
        keyboardType: TextInputType.emailAddress,
        error: _emailErr,
      ),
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
      Row(
        children: [
          Checkbox(
            value: _agreed,
            side: BorderSide(
              color: _termsErr ? AppColors.error : AppColors.primary,
              width: 1.5,
            ),
            onChanged: (v) => setState(() {
              _agreed = v ?? false;
              _termsErr = false;
            }),
          ),
          Expanded(
            child: Text(
              context.l10n.agreeTerms,
              style: const TextStyle(fontSize: 13),
            ),
          ),
        ],
      ),
      if (_formErr != null) AuthAlert(_formErr!),
    ],
  );

  Widget _mapStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        context.l10n.location,
        style: const TextStyle(fontWeight: FontWeight.w700),
      ),
      const SizedBox(height: 10),
      LocationPicker(
        value: _lat == null ? null : LatLng(_lat!, _lng!),
        onChanged: (p) => setState(() {
          _lat = p.latitude;
          _lng = p.longitude;
        }),
        onLocate: _useCurrentLocation,
      ),
      if (_lat != null)
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            '${_lat!.toStringAsFixed(4)} , ${_lng!.toStringAsFixed(4)}',
            textDirection: TextDirection.ltr,
            style: const TextStyle(color: AppColors.hint),
          ),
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
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            context.l10n.useCurrentLocation,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ),
      ),
      const SizedBox(height: 10),
      Text(
        context.l10n.locationPrivacyNote,
        style: const TextStyle(fontSize: 13, height: 1.5),
      ),
    ],
  );

  Widget _addressStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      AppField(
        label: context.l10n.governorate,
        hint: context.l10n.governorateHint,
        controller: _gov,
        error: _govErr,
      ),
      AppField(
        label: context.l10n.city,
        hint: context.l10n.cityHint,
        controller: _city,
        error: _cityErr,
      ),
      AppField(
        label: context.l10n.district,
        hint: context.l10n.districtHint,
        controller: _area,
        error: _areaErr,
      ),
      AppField(
        label: context.l10n.extraDetails,
        hint: context.l10n.extraDetailsHint,
        controller: _extra,
      ),
      Text(
        context.l10n.addressSavedNote,
        style: const TextStyle(fontSize: 13, height: 1.5),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    final steps = [_accountStep(), _mapStep(), _addressStep()];
    return PopScope(
      canPop: _step == 0,
      onPopInvokedWithResult: (didPop, _) {
        // Stage 1 is the first one after the account exists: no way back.
        if (!didPop && _step > 1) setState(() => _step--);
      },
      child: AuthScaffold(
        title: context.l10n.createAccount,
        body: StepSwitcher(step: _step, child: steps[_step]),
        bottom: Column(
          children: [
            StepDots(_step),
            const SizedBox(height: 20),
            PrimaryButton(
              _step == 1 ? context.l10n.confirmLocation : context.l10n.next,
              loading: _busy,
              onPressed: _next,
            ),
            if (_step == 0) ...[
              const SizedBox(height: 8),
              SecondaryButton(
                context.l10n.haveAccount,
                onPressed: () =>
                    Navigator.of(context)
                        .pushReplacement(appRoute(const LoginScreen())),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
