import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// A lightweight, procedurally painted YalaFix energy ring.
///
/// [active] switches between the calm brand halo and the denser AI-processing
/// core. The animation respects the operating system's reduced-motion setting.
class AiEnergyVisualizer extends StatefulWidget {
  final double size;
  final bool active;

  const AiEnergyVisualizer({
    super.key,
    this.size = 120,
    this.active = false,
  }) : assert(size > 0);

  @override
  State<AiEnergyVisualizer> createState() => _AiEnergyVisualizerState();
}

class _AiEnergyVisualizerState extends State<AiEnergyVisualizer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );

  Duration get _duration => Duration(
    milliseconds: widget.active ? 4200 : 9000,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncMotion();
  }

  @override
  void didUpdateWidget(covariant AiEnergyVisualizer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.active != widget.active) {
      _controller.stop();
      _controller.duration = _duration;
      _syncMotion();
    }
  }

  void _syncMotion() {
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = widget.active ? 0.42 : 0.18;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: ClipOval(
          child: CustomPaint(
            painter: _EnergyPainter(
              progress: _controller,
              active: widget.active,
            ),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

class _EnergyPainter extends CustomPainter {
  _EnergyPainter({required this.progress, required this.active})
    : super(repaint: progress);

  final Animation<double> progress;
  final bool active;

  static const _blue = Color(0xFF1E4D9B);
  static const _teal = Color(0xFF12B59D);
  static const _amber = Color(0xFFF5A623);
  static const _cyan = Color(0xFF68D9F5);
  static const _palette = <Color>[_blue, _teal, _amber, _cyan];

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    if (side <= 0) return;

    final center = size.center(Offset.zero);
    final phase = progress.value;
    final pulse = 0.96 + 0.035 * math.sin(phase * math.pi * 2);
    final radius = side * 0.345 * pulse;

    canvas.drawRect(
      Offset.zero & size,
      Paint()..color = const Color(0xFF02040A),
    );

    final backdrop = RadialGradient(
      colors: [
        _blue.withValues(alpha: active ? 0.19 : 0.12),
        const Color(0xFF02040A),
      ],
    ).createShader(Rect.fromCircle(center: center, radius: side * 0.52));
    canvas.drawCircle(
      center,
      side * 0.52,
      Paint()..shader = backdrop,
    );

    final ringRect = Rect.fromCircle(center: center, radius: radius);
    final ringShader = const SweepGradient(
      colors: [
        _blue,
        Color(0xFF327DCD),
        _teal,
        Color(0xFF4BD5BB),
        _amber,
        _blue,
      ],
      stops: [0.0, 0.22, 0.43, 0.62, 0.82, 1.0],
    ).createShader(ringRect);

    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * 0.078
        ..shader = ringShader
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.035),
    );
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * 0.014
        ..shader = ringShader,
    );

    final rotation = phase * math.pi * 2 * (active ? 0.34 : 0.08);
    for (var i = 0; i < 3; i++) {
      final color = _palette[i];
      final start = -math.pi / 2 + rotation + i * (math.pi * 2 / 3);
      canvas.drawArc(
        Rect.fromCircle(
          center: center,
          radius: radius + side * (0.025 + i * 0.012),
        ),
        start,
        i == 1 ? math.pi * 0.68 : math.pi * 0.43,
        false,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeWidth = side * (i == 1 ? 0.012 : 0.008)
          ..color = color.withValues(alpha: active ? 0.58 : 0.38)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.008),
      );
    }

    _paintOrbitingDust(canvas, center, side, radius, phase);
    if (active) {
      _paintCoreParticles(canvas, center, side, radius, phase);
      _paintCoreGlow(canvas, center, side, phase);
    }
  }

  void _paintOrbitingDust(
    Canvas canvas,
    Offset center,
    double side,
    double radius,
    double phase,
  ) {
    for (var i = 0; i < 68; i++) {
      final seed = (i * 0.61803398875) % 1.0;
      final angle = seed * math.pi * 2 +
          phase * math.pi * 2 * (active ? 0.30 : 0.075);
      final shimmer = 0.5 + 0.5 * math.sin(i * 1.73 + phase * math.pi * 4);
      final distance = radius + side * (0.018 + 0.038 * shimmer);
      final point = center +
          Offset(math.cos(angle), math.sin(angle)) * distance;
      final color = _palette[i % _palette.length].withValues(
        alpha: (0.22 + 0.58 * shimmer).clamp(0.0, 1.0).toDouble(),
      );

      canvas.drawCircle(
        point,
        side * (0.0028 + 0.0035 * shimmer),
        Paint()..color = color,
      );
    }
  }

  void _paintCoreParticles(
    Canvas canvas,
    Offset center,
    double side,
    double radius,
    double phase,
  ) {
    for (var i = 0; i < 132; i++) {
      final seed = (i * 0.7548776662466927) % 1.0;
      final radialCycle = (seed + phase * 0.31) % 1.0;
      final distance = radius * (0.08 + 0.79 * math.sqrt(radialCycle));
      final angle = i * 2.399963229728653 +
          phase *
              math.pi *
              2 *
              (0.24 + (1.0 - radialCycle) * 0.82);
      final point = center +
          Offset(math.cos(angle), math.sin(angle)) * distance;
      final shimmer = 0.5 +
          0.5 * math.sin(i * 2.17 + phase * math.pi * 6);
      final color = _palette[i % _palette.length].withValues(
        alpha: (0.20 + 0.66 * shimmer).clamp(0.0, 1.0).toDouble(),
      );

      canvas.drawCircle(
        point,
        side * (0.0024 + 0.0032 * shimmer),
        Paint()..color = color,
      );
    }
  }

  void _paintCoreGlow(
    Canvas canvas,
    Offset center,
    double side,
    double phase,
  ) {
    final glowRadius = side * (0.19 + 0.018 * math.sin(phase * math.pi * 2));
    final glow = RadialGradient(
      colors: [
        _teal.withValues(alpha: 0.36),
        _blue.withValues(alpha: 0.16),
        const Color(0xFF02040A).withValues(alpha: 0.0),
      ],
      stops: const [0.0, 0.42, 1.0],
    ).createShader(Rect.fromCircle(center: center, radius: glowRadius));
    canvas.drawCircle(
      center,
      glowRadius,
      Paint()..shader = glow,
    );

    canvas.drawCircle(
      center,
      side * 0.052,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = side * 0.006
        ..color = _amber.withValues(alpha: 0.55),
    );
    canvas.drawCircle(
      center,
      side * 0.018,
      Paint()
        ..color = const Color(0xFFE7FFF9)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.012),
    );
  }

  @override
  bool shouldRepaint(_EnergyPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.active != active;
}
