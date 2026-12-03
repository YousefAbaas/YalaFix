import 'package:flutter/material.dart';

import '../../../motion/motion.dart';
import '../assistant_models.dart';
import 'severity_style.dart';

/// "تقييم الخطورة: <pill>" row shown above the advice card.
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
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: st.chipBorder),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(10, 6, 14, 6),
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
                    width: 22,
                    height: 22,
                    child: Icon(st.chipIcon, size: 13, color: Colors.white),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'تقييم الخطورة:',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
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
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    child: Text(
                      advice.assessment,
                      style: TextStyle(
                        fontSize: 13,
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
