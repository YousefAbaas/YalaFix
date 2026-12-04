import 'package:flutter/material.dart';
import 'motion/fade_slide_in.dart';
import 'motion/motion.dart';
import 'motion/pressable.dart';
import 'motion/shake.dart';
import 'theme.dart';

/// Put your logo at assets/images/logo.png - falls back to an icon until then.
class AppLogo extends StatelessWidget {
  final double height;
  const AppLogo({super.key, this.height = 90});

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/images/logo.png',
        height: height,
        errorBuilder: (_, __, ___) => Icon(Icons.home_repair_service_rounded,
            size: height, color: AppColors.primary),
      );
}

/// Faint full-logo watermark drawn behind auth screens.
class BrandWatermark extends StatelessWidget {
  const BrandWatermark({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width * 0.985;
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Align(
          alignment: const Alignment(0, 0.06),
          child: TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: 0, end: 0.08),
            duration: Motion.reduced(context) ? Duration.zero : Motion.slow * 2,
            curve: Curves.easeOut,
            builder: (context, opacity, child) =>
                Opacity(opacity: opacity, child: child),
            child: Image.asset(
              'assets/images/logo_watermark.png',
              width: width,
              fit: BoxFit.contain,
              errorBuilder: (_, __, ___) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

/// Multicolour Google "G" (falls back to a blue letter if the asset is absent).
class GoogleGlyph extends StatelessWidget {
  final double size;
  const GoogleGlyph({super.key, this.size = 22});

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/images/google_g.png',
        width: size,
        height: size,
        errorBuilder: (_, __, ___) => Text('G',
            style: TextStyle(
                color: const Color(0xFF4285F4),
                fontWeight: FontWeight.w900,
                fontSize: size - 4)),
      );
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const PrimaryButton(this.label, {super.key, this.onPressed});

  @override
  Widget build(BuildContext context) => Pressable(
        enabled: onPressed != null,
        child: SizedBox(
          width: double.infinity,
          height: 48,
          child: FilledButton(
            onPressed: onPressed,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            // Cross-fades when the label changes (e.g. "التالي" -> "ابدأ الآن").
            child: AnimatedSwitcher(
              duration: Motion.base,
              child: Text(label,
                  key: ValueKey(label),
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, height: 26 / 16)),
            ),
          ),
        ),
      );
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  const SecondaryButton(this.label, {super.key, this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) => Pressable(
        enabled: onPressed != null,
        child: SizedBox(
          width: double.infinity,
          height: 50,
          child: OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              backgroundColor: AppColors.actionSubtle,
              foregroundColor: AppColors.primaryHover,
              side: const BorderSide(color: AppColors.primary),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              if (icon != null) ...[icon!, const SizedBox(width: 10)],
              Text(label,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w700, height: 26 / 16)),
            ]),
          ),
        ),
      );
}

/// Labelled text field. Pass [obscure] for password fields: an eye button is
/// added to reveal/hide the text. A new [error] shakes the field and fades its
/// message in.
class AppField extends StatefulWidget {
  final String label, hint;
  final TextEditingController controller;
  final bool obscure;
  final String? error;
  final TextInputType? keyboardType;
  final Color fillColor;
  const AppField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.error,
    this.keyboardType,
    this.fillColor = AppColors.field,
  });

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final error = widget.error;
    OutlineInputBorder border(BorderSide side) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: side,
        );
    final idle = border(error == null
        ? BorderSide.none
        : const BorderSide(color: AppColors.error));
    final focused = border(BorderSide(
        color: error == null ? AppColors.primary : AppColors.error,
        width: 1.2));

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.label,
            style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 14,
                height: 24 / 14)),
        const SizedBox(height: 4),
        Shake(
          trigger: error,
          child: TextField(
            controller: widget.controller,
            obscureText: _hidden,
            keyboardType: widget.keyboardType,
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: const TextStyle(
                  color: AppColors.slate500,
                  fontSize: 12,
                  fontWeight: FontWeight.w700),
              filled: true,
              fillColor: error == null ? widget.fillColor : AppColors.errorBg,
              isDense: true,
              contentPadding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              border: idle,
              enabledBorder: idle,
              focusedBorder: focused,
              suffixIcon: widget.obscure
                  ? IconButton(
                      tooltip:
                          _hidden ? 'إظهار كلمة المرور' : 'إخفاء كلمة المرور',
                      onPressed: () => setState(() => _hidden = !_hidden),
                      icon: AnimatedSwitcher(
                        duration: Motion.fast,
                        transitionBuilder: (child, animation) => ScaleTransition(
                            scale: animation,
                            child: FadeTransition(
                                opacity: animation, child: child)),
                        child: Icon(
                          _hidden
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                          key: ValueKey(_hidden),
                          size: 20,
                          color: AppColors.ink,
                        ),
                      ),
                    )
                  : null,
            ),
          ),
        ),
        AnimatedSize(
          duration: Motion.base,
          curve: Motion.standard,
          alignment: AlignmentDirectional.topStart,
          child: AnimatedSwitcher(
            duration: Motion.base,
            child: error == null
                ? const SizedBox(key: ValueKey('no-error'), width: double.infinity)
                : Padding(
                    key: ValueKey(error),
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(error,
                        style: const TextStyle(
                            color: AppColors.error, fontSize: 12)),
                  ),
          ),
        ),
      ]),
    );
  }
}

/// Step indicator; the active dot and the connecting lines animate between steps.
class StepDots extends StatelessWidget {
  final int current, total;
  const StepDots(this.current, {super.key, this.total = 3});

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < total; i++) {
      if (i > 0) {
        items.add(AnimatedContainer(
            duration: Motion.base,
            width: 10,
            height: 1.5,
            color: i <= current ? AppColors.navy : AppColors.dotOff));
      }
      items.add(AnimatedContainer(
        duration: Motion.base,
        curve: Motion.standard,
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: i == current ? AppColors.navy : AppColors.dotOff,
        ),
      ));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: items);
  }
}

/// Auth layout: logo, big title, scrollable body and a pinned bottom area,
/// over a faint brand watermark. Content enters with a short stagger; give the
/// [body] a distinct `key` to cross-fade/slide between steps.
class AuthScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget bottom;
  const AuthScaffold(
      {super.key,
      required this.title,
      required this.body,
      required this.bottom});

  static Widget _stepTransition(Widget child, Animation<double> animation) {
    return FadeTransition(
      opacity: animation,
      child: SlideTransition(
        position: animation.drive(Tween<Offset>(
            begin: const Offset(-0.05, 0), end: Offset.zero)),
        child: child,
      ),
    );
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          const Positioned.fill(child: BrandWatermark()),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(children: [
                const SizedBox(height: 8),
                const FadeSlideIn(
                  dy: 0.2,
                  // Figma: 133pt logo slot holding a 131x109 logo.
                  child: SizedBox(
                      height: 133, child: Center(child: AppLogo(height: 109))),
                ),
                const SizedBox(height: 16),
                FadeSlideIn(
                  delay: const Duration(milliseconds: 80),
                  child: Text(title,
                      style: const TextStyle(
                          color: AppColors.navy,
                          fontWeight: FontWeight.w700,
                          fontSize: 24,
                          height: 38 / 24)),
                ),
                const SizedBox(height: 28),
                Expanded(
                  child: SingleChildScrollView(
                    child: FadeSlideIn(
                      delay: const Duration(milliseconds: 160),
                      child: AnimatedSwitcher(
                        duration: Motion.medium,
                        switchInCurve: Motion.enter,
                        switchOutCurve: Motion.exit,
                        transitionBuilder: _stepTransition,
                        child: body,
                      ),
                    ),
                  ),
                ),
                FadeSlideIn(
                    delay: const Duration(milliseconds: 240), child: bottom),
                const SizedBox(height: 16),
              ]),
            ),
          ),
        ]),
      );
}

void showMsg(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

bool isValidEmail(String v) =>
    RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(v.trim());
