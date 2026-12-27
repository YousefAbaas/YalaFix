import 'dart:async';
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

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
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _c,
    curve: Curves.easeOutExpo,
  );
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
    final steps = widget.index < 0
        ? 0
        : (widget.index > 10 ? 10 : widget.index);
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
  Widget build(BuildContext context) => RepaintBoundary(
    child: FadeTransition(
      opacity: _curve,
      child: AnimatedBuilder(
        animation: _curve,
        child: widget.child,
        builder: (_, child) => Transform.translate(
          offset: Offset(0, (1 - _curve.value) * widget.dy),
          child: child,
        ),
      ),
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
  Widget build(BuildContext context) => RepaintBoundary(
    child: Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _down && !reduceMotion(context) ? widget.scale : 1,
        duration: const Duration(milliseconds: 90),
        curve: Curves.easeOutExpo,
        child: widget.child,
      ),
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
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: child,
    ),
  );
}

/// Page route with depth: the new page fades and slides in from the reading
/// direction while the page underneath drifts the other way (RTL aware).
Route<T> appRoute<T>(Widget page) => PageRouteBuilder<T>(
  pageBuilder: (_, __, ___) => page,
  transitionDuration: const Duration(milliseconds: 380),
  reverseTransitionDuration: const Duration(milliseconds: 300),
  transitionsBuilder: (context, anim, secondary, child) {
    if (reduceMotion(context)) return child;
    final dir = Directionality.of(context) == TextDirection.rtl ? -1.0 : 1.0;
    final incoming = CurvedAnimation(
      parent: anim,
      curve: Curves.easeOutQuart,
      reverseCurve: Curves.easeInCubic,
    );
    final outgoing = CurvedAnimation(
      parent: secondary,
      curve: Curves.easeOutQuart,
      reverseCurve: Curves.easeInCubic,
    );
    return SlideTransition(
      position: outgoing.drive(
        Tween(begin: Offset.zero, end: Offset(-0.07 * dir, 0)),
      ),
      child: FadeTransition(
        opacity: incoming,
        child: SlideTransition(
          position: incoming.drive(
            Tween(begin: Offset(0.12 * dir, 0), end: Offset.zero),
          ),
          child: child,
        ),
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
              Tween(
                begin: 0.9,
                end: 1.0,
              ).chain(CurveTween(curve: Curves.easeOutBack)),
            ),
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
      children: [...previous, if (current != null) current],
    ),
    transitionBuilder: (w, a) => FadeTransition(
      opacity: a,
      child: SlideTransition(
        position: a.drive(
          Tween(begin: const Offset(0.04, 0), end: Offset.zero),
        ),
        child: w,
      ),
    ),
    child: KeyedSubtree(key: ValueKey(step), child: child),
  );
}

/// Animated check badge used by success dialogs.
class SuccessBadge extends StatefulWidget {
  final double size;
  const SuccessBadge({super.key, this.size = 56});

  @override
  State<SuccessBadge> createState() => _SuccessBadgeState();
}

class _SuccessBadgeState extends State<SuccessBadge>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    HapticFeedback.mediumImpact();
    if (reduceMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RepaintBoundary(
    child: SizedBox.square(
      dimension: widget.size,
      child: CustomPaint(painter: _SuccessPainter(_c)),
    ),
  );
}

/// Draws the confirmation: the disc grows, the ring closes, the check is
/// stroked, then a ring of sparks bursts outwards and fades.
class _SuccessPainter extends CustomPainter {
  _SuccessPainter(this.progress) : super(repaint: progress);
  final Animation<double> progress;

  static const _green = Color(0xFF16A34A);
  static double _seg(double t, double a, double b) =>
      ((t - a) / (b - a)).clamp(0.0, 1.0);

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value;
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final disc = r * 0.72;

    final grow = Curves.easeOutBack.transform(_seg(t, 0, 0.35));
    canvas.drawCircle(
      c,
      disc * grow,
      Paint()..color = const Color(0xFFD7F5E3),
    );

    final ring = Curves.easeOut.transform(_seg(t, 0, 0.5));
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: disc),
      -math.pi / 2,
      2 * math.pi * ring,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.09
        ..strokeCap = StrokeCap.round
        ..color = _green,
    );

    final check = Path()
      ..moveTo(c.dx - disc * 0.38, c.dy + disc * 0.02)
      ..lineTo(c.dx - disc * 0.10, c.dy + disc * 0.30)
      ..lineTo(c.dx + disc * 0.40, c.dy - disc * 0.26);
    final metric = check.computeMetrics().first;
    final drawn = Curves.easeInOut.transform(_seg(t, 0.4, 0.8));
    canvas.drawPath(
      metric.extractPath(0, metric.length * drawn),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.11
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = _green,
    );

    final spark = _seg(t, 0.7, 1);
    if (spark > 0 && spark < 1) {
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = r * 0.06
        ..color = _green.withValues(alpha: 1 - spark);
      for (var i = 0; i < 8; i++) {
        final a = i * math.pi / 4;
        final dir = Offset(math.cos(a), math.sin(a));
        canvas.drawLine(
          c + dir * (r * (0.80 + 0.10 * spark)),
          c + dir * (r * (0.88 + 0.12 * spark)),
          paint,
        );
      }
    }
  }

  @override
  bool shouldRepaint(_SuccessPainter old) => old.progress != progress;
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
    vsync: this,
    duration: const Duration(milliseconds: 1300),
  );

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
          colors: const [
            Color(0xFFE5E7EB),
            Color(0xFFF9FAFB),
            Color(0xFFE5E7EB),
          ],
          stops: [
            (v - 0.3).clamp(0.0, 1.0).toDouble(),
            v,
            (v + 0.3).clamp(0.0, 1.0).toDouble(),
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
  const SkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.radius = 8,
  });

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(radius),
    ),
  );
}

/// A number that counts up to [value] (and between values when it changes).
class CountUp extends StatelessWidget {
  final int value;
  final TextStyle? style;
  const CountUp(this.value, {super.key, this.style});

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return Text('$value', style: style);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: value.toDouble()),
      duration: const Duration(milliseconds: 800),
      curve: Curves.easeOutCubic,
      builder: (_, v, __) => Text('${v.round()}', style: style),
    );
  }
}

/// Scales a hero element in with a soft overshoot (logos, badges).
class PopIn extends StatelessWidget {
  final Widget child;
  final Duration duration;
  const PopIn({
    super.key,
    required this.child,
    this.duration = const Duration(milliseconds: 750),
  });

  @override
  Widget build(BuildContext context) {
    if (reduceMotion(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0.88, end: 1),
      duration: duration,
      curve: Curves.easeOutBack,
      builder: (_, v, c) => Transform.scale(scale: v, child: c),
      child: child,
    );
  }
}
