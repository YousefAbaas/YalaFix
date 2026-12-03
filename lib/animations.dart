import 'dart:async';
import 'package:flutter/material.dart';

/// True when the OS asks to reduce motion – every animation below honours it.
bool reduceMotion(BuildContext c) => MediaQuery.disableAnimationsOf(c);

/// Fade + slide-up entrance. [index] staggers siblings (70 ms apart).
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final int index;
  final double dy;
  final Duration duration;
  const FadeSlideIn({
    super.key,
    required this.child,
    this.index = 0,
    this.dy = 16,
    this.duration = const Duration(milliseconds: 420),
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: widget.duration);
  late final Animation<double> _curve =
      CurvedAnimation(parent: _c, curve: Curves.easeOutCubic);
  Timer? _timer;
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (reduceMotion(context)) {
      _c.value = 1;
      return;
    }
    final steps = widget.index < 0 ? 0 : (widget.index > 10 ? 10 : widget.index);
    _timer = Timer(Duration(milliseconds: steps * 70), () {
      if (mounted) _c.forward();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FadeTransition(
        opacity: _curve,
        child: AnimatedBuilder(
          animation: _curve,
          child: widget.child,
          builder: (_, child) => Transform.translate(
              offset: Offset(0, (1 - _curve.value) * widget.dy), child: child),
        ),
      );
}

/// Press feedback (scale-down) without swallowing the child's own taps.
class PressScale extends StatefulWidget {
  final Widget child;
  final double scale;
  const PressScale({super.key, required this.child, this.scale = 0.97});

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _down = false;
  void _set(bool v) {
    if (_down != v && mounted) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) => Listener(
        onPointerDown: (_) => _set(true),
        onPointerUp: (_) => _set(false),
        onPointerCancel: (_) => _set(false),
        child: AnimatedScale(
          scale: _down && !reduceMotion(context) ? widget.scale : 1,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: widget.child,
        ),
      );
}

/// Tappable card/tile with press feedback.
class Pressable extends StatelessWidget {
  final Widget child;
  final VoidCallback? onTap;
  const Pressable({super.key, required this.child, this.onTap});

  @override
  Widget build(BuildContext context) => PressScale(
        scale: 0.985,
        child: GestureDetector(
            behavior: HitTestBehavior.opaque, onTap: onTap, child: child),
      );
}

/// Fade + gentle directional slide page route (RTL aware).
Route<T> appRoute<T>(Widget page) => PageRouteBuilder<T>(
      pageBuilder: (_, __, ___) => page,
      transitionDuration: const Duration(milliseconds: 320),
      reverseTransitionDuration: const Duration(milliseconds: 240),
      transitionsBuilder: (context, anim, _, child) {
        if (reduceMotion(context)) return child;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        final curved =
            anim.drive(CurveTween(curve: Curves.easeOutCubic));
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: curved.drive(
                Tween(begin: Offset(rtl ? -0.06 : 0.06, 0), end: Offset.zero)),
            child: child,
          ),
        );
      },
    );

/// Dialog with fade + scale-in.
Future<T?> showAppDialog<T>(BuildContext context, WidgetBuilder builder) =>
    showGeneralDialog<T>(
      context: context,
      barrierDismissible: true,
      barrierLabel: 'dismiss',
      barrierColor: const Color(0x8A000000),
      transitionDuration: const Duration(milliseconds: 260),
      pageBuilder: (c, _, __) => SafeArea(child: Center(child: builder(c))),
      transitionBuilder: (c, anim, _, child) {
        if (reduceMotion(c)) return child;
        return FadeTransition(
          opacity: anim.drive(CurveTween(curve: Curves.easeOut)),
          child: ScaleTransition(
            scale: anim.drive(
                Tween(begin: 0.9, end: 1.0).chain(CurveTween(curve: Curves.easeOutBack))),
            child: child,
          ),
        );
      },
    );

/// Cross-fades between steps of a multi-step form.
class StepSwitcher extends StatelessWidget {
  final int step;
  final Widget child;
  const StepSwitcher({super.key, required this.step, required this.child});

  @override
  Widget build(BuildContext context) => AnimatedSwitcher(
        duration: reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, if (current != null) current]),
        transitionBuilder: (w, a) => FadeTransition(
          opacity: a,
          child: SlideTransition(
              position: a.drive(
                  Tween(begin: const Offset(0.04, 0), end: Offset.zero)),
              child: w),
        ),
        child: KeyedSubtree(key: ValueKey(step), child: child),
      );
}

/// Animated check badge used by success dialogs.
class SuccessBadge extends StatelessWidget {
  final double size;
  const SuccessBadge({super.key, this.size = 56});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
        tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
        duration: const Duration(milliseconds: 600),
        curve: Curves.elasticOut,
        builder: (_, v, __) => Transform.scale(
          scale: v,
          child: Container(
            width: size,
            height: size,
            decoration: const BoxDecoration(
                shape: BoxShape.circle, color: Color(0xFFD7F5E3)),
            child: Icon(Icons.check_circle,
                color: const Color(0xFF16A34A), size: size * 0.6),
          ),
        ),
      );
}

/// Shimmering skeleton wrapper – children should be solid white shapes.
class Shimmer extends StatefulWidget {
  final Widget child;
  const Shimmer({super.key, required this.child});

  @override
  State<Shimmer> createState() => _ShimmerState();
}

class _ShimmerState extends State<Shimmer> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
      vsync: this, duration: const Duration(milliseconds: 1300));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _c,
        child: widget.child,
        builder: (_, child) {
          final v = _c.value;
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (r) => LinearGradient(
              colors: const [Color(0xFFE5E7EB), Color(0xFFF9FAFB), Color(0xFFE5E7EB)],
              stops: [
                (v - 0.3).clamp(0.0, 1.0).toDouble(),
                v,
                (v + 0.3).clamp(0.0, 1.0).toDouble()
              ],
            ).createShader(r),
            child: child,
          );
        },
      );
}

class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;
  const SkeletonBox({super.key, this.width, required this.height, this.radius = 8});

  @override
  Widget build(BuildContext context) => Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(radius)),
      );
}
