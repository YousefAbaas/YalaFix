import 'package:flutter/material.dart';

import 'motion.dart';

/// Fades a child in while sliding it a short distance. Plays once, when the
/// widget is first inserted. Respects the reduce-motion setting.
///
/// [dx] is a fraction of the child's width measured from the *start* side
/// (right in RTL, left in LTR); [dy] is a fraction of its height (positive =
/// starts lower and rises into place).
class FadeSlideIn extends StatefulWidget {
  final Widget child;
  final Duration delay;
  final Duration duration;
  final double dx;
  final double dy;
  final Curve curve;

  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = Motion.medium,
    this.dx = 0,
    this.dy = 0.08,
    this.curve = Motion.enter,
  });

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _progress;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    final total = widget.delay + widget.duration;
    _controller = AnimationController(vsync: this, duration: total);
    final begin = total.inMicroseconds == 0
        ? 0.0
        : widget.delay.inMicroseconds / total.inMicroseconds;
    _progress = CurvedAnimation(
      parent: _controller,
      curve: Interval(begin, 1.0, curve: widget.curve),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (Motion.reduced(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final begin = Offset(rtl ? widget.dx : -widget.dx, widget.dy);
    return FadeTransition(
      opacity: _progress,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: begin,
          end: Offset.zero,
        ).animate(_progress),
        child: widget.child,
      ),
    );
  }
}

/// [FadeSlideIn] whose delay grows with [index], for lists and forms.
class Staggered extends StatelessWidget {
  final int index;
  final Widget child;
  final Duration step;
  final int maxSteps;
  final Duration baseDelay;

  const Staggered({
    super.key,
    required this.index,
    required this.child,
    this.step = const Duration(milliseconds: 60),
    this.maxSteps = 8,
    this.baseDelay = Duration.zero,
  });

  @override
  Widget build(BuildContext context) {
    final i = index < maxSteps ? index : maxSteps;
    return FadeSlideIn(delay: baseDelay + step * i, child: child);
  }
}
