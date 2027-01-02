import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'l10n/l10n.dart';
import 'theme.dart';
import 'widgets/ai_energy_visualizer.dart';

/// The app's loading indicator: a gear that turns one tooth at a time, instead
/// of the generic circular spinner. YalaFix is about home repairs, so the wait
/// itself looks like part of the workshop.
///
/// With "reduce motion" switched on the gear stays still.
class AppLoader extends StatefulWidget {
  final double size;
  final Color color;
  const AppLoader({super.key, this.size = 28, this.color = AppColors.primary});

  @override
  State<AppLoader> createState() => _AppLoaderState();
}

class _AppLoaderState extends State<AppLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _turns = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _turns.stop();
    } else if (!_turns.isAnimating) {
      _turns.repeat();
    }
  }

  @override
  void dispose() {
    _turns.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: context.l10n.loading,
    liveRegion: true,
    child: ExcludeSemantics(
      child: RepaintBoundary(
        child: SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(painter: _GearPainter(_turns, widget.color)),
        ),
      ),
    ),
  );
}

/// A centred, branded indicator for whole-screen waits. It fades in after a
/// short delay so loads that finish quickly do not flash the animation.
class AppLoadingView extends StatelessWidget {
  final double size;
  final String? label;
  const AppLoadingView({super.key, this.size = 44, this.label});

  @override
  Widget build(BuildContext context) => Center(
    child: TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 450),
      curve: const Interval(0.55, 1),
      builder: (context, opacity, child) =>
          Opacity(opacity: opacity, child: child),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            label: label ?? context.l10n.loading,
            liveRegion: true,
            child: AiEnergyVisualizer(size: size * 2.1),
          ),
          if (label != null) ...[
            const SizedBox(height: 12),
            Text(
              label!,
              style: const TextStyle(fontSize: 13, color: AppColors.hint),
            ),
          ],
        ],
      ),
    ),
  );
}

/// A still gear, used as a decorative mark (empty states, backgrounds).
class GearMark extends StatelessWidget {
  final double size;
  final Color color;
  const GearMark({super.key, required this.size, required this.color});

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _GearPainter(const AlwaysStoppedAnimation<double>(0), color),
    ),
  );
}

class _GearPainter extends CustomPainter {
  _GearPainter(this.turns, this.color) : super(repaint: turns);

  final Animation<double> turns;
  final Color color;

  static const _teeth = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = size.shortestSide / 2;
    const pitch = 2 * math.pi / _teeth;

    // The gear advances one tooth at a time and eases between teeth.
    final steps = turns.value * _teeth;
    final whole = steps.floor();
    final rotation =
        (whole + Curves.easeInOutCubic.transform(steps - whole)) * pitch;

    final path = Path();
    var first = true;
    void point(double angle, double r) {
      final p = center + Offset(math.cos(angle), math.sin(angle)) * r;
      if (first) {
        path.moveTo(p.dx, p.dy);
        first = false;
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }

    for (var i = 0; i < _teeth; i++) {
      final a = rotation + i * pitch;
      point(a - 0.30 * pitch, radius * 0.70);
      point(a - 0.17 * pitch, radius);
      point(a + 0.17 * pitch, radius);
      point(a + 0.30 * pitch, radius * 0.70);
      point(a + 0.50 * pitch, radius * 0.70);
    }
    path
      ..close()
      ..addOval(Rect.fromCircle(center: center, radius: radius * 0.28))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(_GearPainter old) =>
      old.color != color || old.turns != turns;
}
