import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../motion/fade_slide_in.dart';
import '../../../theme.dart';
import '../assistant_models.dart';
import 'severity_style.dart';

const _arabicIndic = ['١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];

/// Teal card with the assistant's title, numbered steps and a warning/footnote.
/// Figma: 17pt padding, 14pt gaps, 16pt radius with a 2pt top-end corner.
class AdviceCard extends StatelessWidget {
  final Advice advice;
  const AdviceCard(this.advice, {super.key});

  @override
  Widget build(BuildContext context) {
    final st = SeverityStyle.of(advice.severity);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.assistantTeal,
        borderRadius: const BorderRadiusDirectional.only(
          topStart: Radius.circular(16),
          topEnd: Radius.circular(2),
          bottomStart: Radius.circular(16),
          bottomEnd: Radius.circular(16),
        ),
        border: Border.all(color: const Color(0xCCE2E8F0)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 30,
            spreadRadius: -4,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Header(title: advice.title, style: st),
            const SizedBox(height: 14),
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
              const SizedBox(height: 14),
              const _Rule(),
              const SizedBox(height: 11),
              Row(
                children: [
                  const Icon(Icons.info_rounded,
                      size: 16, color: AppColors.amber),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      advice.footnote!,
                      style: const TextStyle(
                          color: Colors.white, fontSize: 12, height: 19.5 / 12),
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

class _Header extends StatelessWidget {
  final String title;
  final SeverityStyle style;
  const _Header({required this.title, required this.style});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: style.cardIconBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: SizedBox(
                width: 28,
                height: 28,
                child: Icon(style.cardIcon, size: 16, color: style.cardIconFg),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 20 / 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 11),
        const _Rule(),
      ],
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) =>
      Container(height: 1, color: AppColors.slate100);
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
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: DecoratedBox(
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
                  style: GoogleFonts.cairo(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w700,
                    color: style.badgeText,
                  ),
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
                fontSize: 12,
                height: 19.5 / 12,
              ),
              children: [
                TextSpan(
                  text: step.lead,
                  style: const TextStyle(fontWeight: FontWeight.w700),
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
        padding: const EdgeInsets.all(11),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(Icons.warning_rounded, size: 16, color: style.warnIcon),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                text,
                style: TextStyle(
                  fontSize: 11,
                  height: 17.88 / 11,
                  fontWeight: FontWeight.w700,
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
