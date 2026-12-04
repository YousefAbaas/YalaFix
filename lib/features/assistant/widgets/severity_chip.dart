import 'package:flutter/material.dart';

import '../../../motion/motion.dart';
import '../assistant_models.dart';
import 'severity_style.dart';

/// "تقييم الخطورة: <pill>" row above the advice card.
/// Figma: 13x7 padding, 8pt gaps, 12pt bold text, 20pt icon disc.
class SeverityChip extends StatelessWidget {
  final Advice advice;
  const SeverityChip(this.advice, {super.key});

  @override
  Widget build(BuildContext context) {
    final st = SeverityStyle.of(advice.severity);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: st.chipBg,
          borderRadius: BorderRadius.circular(9999),
          border: Border.all(color: st.chipBorder),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Icon pops in with a small overshoot (instant under reduce-motion).
              TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: 0, end: 1),
                duration: Motion.reduced(context) ? Duration.zero : Motion.slow,
                curve: Motion.pop,
                builder: (context, scale, child) =>
                    Transform.scale(scale: scale, child: child),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: st.chipIconBg,
                    shape: BoxShape.circle,
                  ),
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: Icon(st.chipIcon, size: 14, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'تقييم الخطورة:',
                style: TextStyle(
                  fontSize: 12,
                  height: 16 / 12,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.3,
                  color: st.chipLabel,
                ),
              ),
              const SizedBox(width: 8),
              Flexible(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: st.pillBg,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: Text(
                      advice.assessment,
                      style: TextStyle(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w700,
                        color: st.pillText,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
