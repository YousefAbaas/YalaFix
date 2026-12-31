import 'package:material_ui/material_ui.dart';

import 'loading.dart';
import 'theme.dart';

/// Empty-state illustration: tools over a faint gear, then the message.
class EmptyState extends StatelessWidget {
  final String message;
  final bool compact;
  const EmptyState(this.message, {super.key, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final art = compact ? 72.0 : 120.0;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: SizedBox.square(
            dimension: art,
            child: Stack(
              alignment: Alignment.center,
              children: [
                GearMark(
                  size: art,
                  color: AppColors.primary.withValues(alpha: 0.10),
                ),
                Icon(
                  Icons.handyman_rounded,
                  size: art * 0.42,
                  color: AppColors.primary,
                ),
              ],
            ),
          ),
        ),
        SizedBox(height: compact ? 6 : 14),
        Text(
          message,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: compact ? 14 : 15,
            color: AppColors.hint,
          ),
        ),
      ],
    );
  }
}

/// Faint workshop blueprint for welcome-style screens: a dot grid and two
/// oversized gears bleeding off the corners. Purely decorative.
class BlueprintBackground extends StatelessWidget {
  const BlueprintBackground({super.key});

  @override
  Widget build(BuildContext context) => IgnorePointer(
    child: ExcludeSemantics(
      child: Stack(
        fit: StackFit.expand,
        children: [
          CustomPaint(
            painter: _DotGridPainter(AppColors.primary.withValues(alpha: 0.07)),
          ),
          PositionedDirectional(
            top: -64,
            end: -64,
            child: GearMark(
              size: 220,
              color: AppColors.primary.withValues(alpha: 0.05),
            ),
          ),
          PositionedDirectional(
            bottom: -90,
            start: -70,
            child: GearMark(
              size: 260,
              color: AppColors.primary.withValues(alpha: 0.04),
            ),
          ),
        ],
      ),
    ),
  );
}

class _DotGridPainter extends CustomPainter {
  const _DotGridPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    const gap = 22.0;
    for (var y = gap / 2; y < size.height; y += gap) {
      for (var x = gap / 2; x < size.width; x += gap) {
        canvas.drawCircle(Offset(x, y), 1.1, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGridPainter old) => old.color != color;
}
