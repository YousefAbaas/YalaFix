import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'animations.dart';
import 'theme.dart';
import 'loading.dart';

/// Put your logo at assets/images/logo.png - falls back to an icon until then.
class AppLogo extends StatelessWidget {
  final double height;
  const AppLogo({super.key, this.height = 90});

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return Image.asset(
      'assets/images/logo.png',
      height: height,
      cacheWidth: (height * 600 / 524 * dpr).round(),
      cacheHeight: (height * dpr).round(),
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Icon(
        Icons.home_repair_service_rounded,
        size: height,
        color: AppColors.primary,
      ),
    );
  }
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool loading;
  final Color color;
  final IconData? icon;
  const PrimaryButton(
    this.label, {
    super.key,
    this.onPressed,
    this.loading = false,
    this.color = AppColors.primary,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => PressScale(
    child: SizedBox(
      width: double.infinity,
      height: 50,
      child: FilledButton(
        onPressed: loading || onPressed == null
            ? null
            : () {
                HapticFeedback.lightImpact();
                onPressed!();
              },
        style: FilledButton.styleFrom(
          backgroundColor: color,
          disabledBackgroundColor: color,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: const Color(0x40254A9B),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        ),
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: loading
              ? const AppLoader(key: ValueKey('l'), size: 24, color: Colors.white)
              : Row(
                  key: const ValueKey('t'),
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (icon != null) ...[
                      Icon(icon, size: 18, color: Colors.white),
                      const SizedBox(width: 8),
                    ],
                    Text(
                      label,
                      style: const TextStyle(
                        fontSize: 16,
                        height: 26 / 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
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
  Widget build(BuildContext context) => PressScale(
    child: SizedBox(
      width: double.infinity,
      height: 50,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: AppColors.actionSubtle,
          foregroundColor: AppColors.primaryHover,
          side: const BorderSide(color: AppColors.primary),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.max,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[icon!, const SizedBox(width: 10)],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 16,
                  height: 26 / 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class AppField extends StatefulWidget {
  final String label, hint;
  final TextEditingController controller;
  final bool obscure;
  final String? error;
  final TextInputType? keyboardType;
  final Color fillColor;
  final FocusNode? focusNode;
  final TextInputAction? textInputAction;
  final ValueChanged<String>? onSubmitted;
  final Iterable<String>? autofillHints;
  final bool enableSuggestions;
  final bool autocorrect;
  final EdgeInsets scrollPadding;

  const AppField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.error,
    this.keyboardType,
    this.fillColor = AppColors.field,
    this.focusNode,
    this.textInputAction,
    this.onSubmitted,
    this.autofillHints,
    this.enableSuggestions = true,
    this.autocorrect = true,
    this.scrollPadding = const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
  });

  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  late bool _hidden = widget.obscure;

  @override
  Widget build(BuildContext context) {
    final error = widget.error;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: error == null
          ? BorderSide.none
          : const BorderSide(color: AppColors.error),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.label,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
              fontSize: 14,
              height: 24 / 14,
            ),
          ),
          const SizedBox(height: 4),
          TextField(
            controller: widget.controller,
            focusNode: widget.focusNode,
            obscureText: _hidden,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            onSubmitted: widget.onSubmitted,
            autofillHints: widget.autofillHints,
            enableSuggestions: widget.enableSuggestions,
            autocorrect: widget.autocorrect,
            scrollPadding: widget.scrollPadding,
            onTapOutside: (_) => FocusScope.of(context).unfocus(),
            style: const TextStyle(fontSize: 14),
            decoration: InputDecoration(
              hintText: widget.hint,
              hintStyle: const TextStyle(
                color: AppColors.slate500,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
              filled: true,
              fillColor: error == null ? widget.fillColor : AppColors.errorBg,
              isDense: true,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 10,
              ),
              border: border,
              enabledBorder: border,
              focusedBorder: border,
              suffixIcon: widget.obscure
                  ? IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        _hidden
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                        color: AppColors.ink,
                      ),
                      onPressed: () => setState(() => _hidden = !_hidden),
                    )
                  : null,
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
            alignment: Alignment.topCenter,
            child: error == null
                ? const SizedBox(width: double.infinity)
                : Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      error,
                      style: const TextStyle(
                        color: AppColors.error,
                        fontSize: 12,
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class StepDots extends StatelessWidget {
  final int current, total;
  const StepDots(this.current, {super.key, this.total = 3});

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < total; i++) {
      if (i > 0) {
        items.add(Container(width: 10, height: 1.5, color: AppColors.dotOff));
      }
      items.add(
        AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: i == current ? AppColors.navy : AppColors.dotOff,
          ),
        ),
      );
    }
    return Row(mainAxisSize: MainAxisSize.min, children: items);
  }
}

class AuthScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget bottom;
  final bool compact;
  final bool showWatermark;

  const AuthScaffold({
    super.key,
    required this.title,
    required this.body,
    required this.bottom,
    this.compact = false,
    this.showWatermark = true,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
    resizeToAvoidBottomInset: true,
    body: Stack(
      children: [
        if (showWatermark) const Positioned.fill(child: BrandWatermark()),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                const SizedBox(height: 8),
                // Figma: a 133pt slot holding the 109pt-high logo.
                const SizedBox(
                  height: 133,
                  child: Center(child: AppLogo(height: 109)),
                ),
                const SizedBox(height: 16),
                Text(
                  title,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w700,
                    fontSize: 24,
                    height: 38 / 24,
                  ),
                ),
                const SizedBox(height: 28),
                if (compact)
                  Expanded(
                    child: SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          body,
                          const SizedBox(height: 24),
                          bottom,
                        ],
                      ),
                    ),
                  )
                else ...[
                  Expanded(child: SingleChildScrollView(child: body)),
                  bottom,
                  const SizedBox(height: 16),
                ],
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Faint full-logo watermark behind auth screens (Figma: 384x339, 8% opacity).
class BrandWatermark extends StatelessWidget {
  const BrandWatermark({super.key});

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width * 0.985;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return IgnorePointer(
      child: ExcludeSemantics(
        child: Align(
          alignment: const Alignment(0, 0.06),
          child: Opacity(
            opacity: 0.08,
            child: Image.asset(
              'assets/images/logo_watermark.png',
              width: width,
              cacheWidth: (width * dpr).round(),
              cacheHeight: (width * 636 / 720 * dpr).round(),
              filterQuality: FilterQuality.high,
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
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheSize = (size * dpr).round();
    return Image.asset(
      'assets/images/google_g.png',
      width: size,
      height: size,
      cacheWidth: cacheSize,
      cacheHeight: cacheSize,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Text(
        'G',
        style: TextStyle(
          color: const Color(0xFF4285F4),
          fontWeight: FontWeight.w900,
          fontSize: size - 4,
        ),
      ),
    );
  }
}

void showMsg(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

/// Technician photo. Drop assets/images/technician.png to use a real picture.
class TechAvatar extends StatelessWidget {
  final double size;
  final bool? online;
  const TechAvatar({super.key, this.size = 48, this.online});

  @override
  Widget build(BuildContext context) {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final cacheSize = (size * dpr).round();
    final avatar = ClipOval(
      child: Container(
        width: size,
        height: size,
        color: AppColors.field,
        child: Image.asset(
          'assets/images/technician.png',
          fit: BoxFit.cover,
          cacheWidth: cacheSize,
          cacheHeight: cacheSize,
          filterQuality: FilterQuality.high,
          errorBuilder: (_, __, ___) => Icon(
            Icons.engineering_rounded,
            size: size * 0.55,
            color: AppColors.primary,
          ),
        ),
      ),
    );
    if (online == null) return avatar;
    return Stack(
      clipBehavior: Clip.none,
      children: [
        avatar,
        PositionedDirectional(
          end: 0,
          bottom: 0,
          child: Container(
            width: size * 0.26,
            height: size * 0.26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: online! ? AppColors.okGreen : AppColors.dotOff,
              border: Border.all(color: Colors.white, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

/// Small rounded label (status / badge).
class Pill extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color fg, bg;
  final double fontSize;
  const Pill(
    this.text, {
    super.key,
    this.icon,
    required this.fg,
    required this.bg,
    this.fontSize = 12,
  });

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(20),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (icon != null) ...[
          Icon(icon, size: fontSize + 3, color: fg),
          const SizedBox(width: 4),
        ],
        Text(
          text,
          style: TextStyle(
            color: fg,
            fontSize: fontSize,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

/// White bordered card used across the new screens.
class InfoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? border;
  const InfoCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.border,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: padding,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: border ?? AppColors.line),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0F000000),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: child,
  );
}

/// Simple top bar: back arrow, centred title, optional trailing badge.
class AppTopBar extends StatelessWidget {
  final String title;
  final int badge;
  final bool showBack;
  const AppTopBar(
    this.title, {
    super.key,
    this.badge = 0,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(8, 8, 8, 4),
    child: Row(
      children: [
        if (showBack)
          IconButton(
            icon: Icon(Icons.adaptive.arrow_back, color: AppColors.navy),
            onPressed: () => Navigator.of(context).maybePop(),
          )
        else
          const SizedBox(width: 12),
        const SizedBox(width: 4),
        Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: Colors.black87,
          ),
        ),
        const SizedBox(width: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 220),
          transitionBuilder: (w, a) => ScaleTransition(scale: a, child: w),
          child: badge > 0
              ? Container(
                  key: ValueKey(badge),
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Color(0xFF4F46E5),
                  ),
                  child: Text(
                    '$badge',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                )
              : const SizedBox.shrink(key: ValueKey(0)),
        ),
      ],
    ),
  );
}

/// Inline error banner for authentication forms.
class AuthAlert extends StatelessWidget {
  final String message;
  const AuthAlert(this.message, {super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey(message),
    tween: Tween(begin: 0, end: 1),
    duration: MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 320),
    curve: Curves.easeOutCubic,
    builder: (context, t, child) => Opacity(
      opacity: t,
      child: Transform.translate(offset: Offset(0, (1 - t) * -10), child: child),
    ),
    child: _AuthAlertBody(message),
  );
}

class _AuthAlertBody extends StatelessWidget {
  final String message;
  const _AuthAlertBody(this.message);

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFECACA)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, size: 20, color: Color(0xFFB91C1C)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: Color(0xFF7F1D1D),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
