import 'package:flutter/material.dart';

import 'motion.dart';

/// Success mark: a soft circle pops in, then a dark disc, then the tick is
/// drawn stroke-by-stroke. Falls back to the finished mark under reduce-motion.
class AnimatedCheck extends StatefulWidget {
  final double size;
  final Color halo;
  final Color disc;
  final Color tick;
  final Duration delay;

  const AnimatedCheck({
    super.key,
    this.size = 68,
    required this.halo,
    required this.disc,
    this.tick = Colors.white,
    this.delay = const Duration(milliseconds: 150),
  });

  @override
  State<AnimatedCheck> createState() => _AnimatedCheckState();
}

class _AnimatedCheckState extends State<AnimatedCheck>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _started = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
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
      Future<void>.delayed(widget.delay, () {
        if (mounted) _controller.forward();
      });
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'تم بنجاح',
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => CustomPaint(
            size: Size.square(widget.size),
            painter: _CheckPainter(
              t: _controller.value,
              halo: widget.halo,
              disc: widget.disc,
              tick: widget.tick,
            ),
          ),
        ),
      ),
    );
  }
}

class _CheckPainter extends CustomPainter {
  final double t;
  final Color halo, disc, tick;
  const _CheckPainter({
    required this.t,
    required this.halo,
    required this.disc,
    required this.tick,
  });

  double _phase(double from, double to, [Curve curve = Curves.linear]) {
    final v = ((t - from) / (to - from)).clamp(0.0, 1.0);
    return curve.transform(v);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.width / 2;

    final haloScale = _phase(0.0, 0.45, Curves.easeOutBack);
    canvas.drawCircle(c, r * haloScale, Paint()..color = halo);

    final discScale = _phase(0.2, 0.6, Curves.easeOutBack);
    canvas.drawCircle(c, r * 0.44 * discScale, Paint()..color = disc);

    final draw = _phase(0.5, 1.0, Curves.easeOutCubic);
    if (draw <= 0) return;
    final d = size.width;
    final path = Path()
      ..moveTo(c.dx - d * 0.11, c.dy + d * 0.005)
      ..lineTo(c.dx - d * 0.03, c.dy + d * 0.085)
      ..lineTo(c.dx + d * 0.12, c.dy - d * 0.07);
    final metric = path.computeMetrics().first;
    canvas.drawPath(
      metric.extractPath(0, metric.length * draw),
      Paint()
        ..color = tick
        ..style = PaintingStyle.stroke
        ..strokeWidth = d * 0.058
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(_CheckPainter old) =>
      old.t != t || old.halo != halo || old.disc != disc || old.tick != tick;
}
