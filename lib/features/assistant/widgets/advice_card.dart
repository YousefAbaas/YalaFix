import 'package:flutter/material.dart';

import '../../../motion/fade_slide_in.dart';
import '../../../theme.dart';
import '../assistant_models.dart';
import 'severity_style.dart';

const _arabicIndic = ['١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// Teal card with the assistant's title, numbered steps and a warning/footnote.
class AdviceCard extends StatelessWidget {
  final Advice advice;
  const AdviceCard(this.advice, {super.key});

  @override
  Widget build(BuildContext context) {
    final st = SeverityStyle.of(advice.severity);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.assistantTeal,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.tealBorder),
        boxShadow: const [
          BoxShadow(
            color: Color(0x14000000),
            blurRadius: 12,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _IconBox(
                  bg: st.cardIconBg,
                  fg: st.cardIconFg,
                  icon: st.cardIcon,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    advice.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const _Rule(),
            for (var i = 0; i < advice.steps.length; i++) ...[
              FadeSlideIn(
                delay: Duration(milliseconds: 280 + 110 * i),
                dx: 0.05,
                dy: 0.04,
                child: _StepRow(index: i, step: advice.steps[i], style: st),
              ),
              if (i != advice.steps.length - 1) const SizedBox(height: 12),
            ],
            if (advice.warning != null) ...[
              const SizedBox(height: 14),
              _WarningBox(text: advice.warning!, style: st),
            ],
            if (advice.footnote != null) ...[
              const SizedBox(height: 12),
              const _Rule(vertical: 0),
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(
                    Icons.info_rounded,
                    size: 16,
                    color: AppColors.amber,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      advice.footnote!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13.5,
                        height: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  final Color bg, fg;
  final IconData icon;
  const _IconBox({required this.bg, required this.fg, required this.icon});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: bg,
      borderRadius: BorderRadius.circular(10),
    ),
    child: SizedBox(
      width: 28,
      height: 28,
      child: Icon(icon, size: 18, color: fg),
    ),
  );
}

class _Rule extends StatelessWidget {
  final double vertical;
  const _Rule({this.vertical = 12});

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(vertical: vertical),
    child: Container(height: 1, color: AppColors.slate100),
  );
}

class _StepRow extends StatelessWidget {
  final int index;
  final AdviceStep step;
  final SeverityStyle style;
  const _StepRow({
    required this.index,
    required this.step,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: style.badgeBg,
            shape: BoxShape.circle,
            border: Border.all(color: style.badgeBorder),
          ),
          child: SizedBox(
            width: 24,
            height: 24,
            child: Center(
              child: Text(
                _arabicIndic[index % _arabicIndic.length],
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: style.badgeText,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text.rich(
            TextSpan(
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                height: 1.6,
              ),
              children: [
                TextSpan(
                  text: step.lead,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                TextSpan(text: ' ${step.body}'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _WarningBox extends StatelessWidget {
  final String text;
  final SeverityStyle style;
  const _WarningBox({required this.text, required this.style});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: style.warnBg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: style.warnBorder),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 3),
              child: Icon(
                Icons.warning_rounded,
                size: 15,
                color: style.warnIcon,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 13,
                  height: 1.55,
                  fontWeight: FontWeight.w600,
                  color: style.warnText,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
