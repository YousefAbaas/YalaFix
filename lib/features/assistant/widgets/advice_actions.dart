import 'package:flutter/material.dart';

import '../../../theme.dart';
import '../assistant_models.dart';

/// "الخطوة الموصى بها" label with the two buttons that depend on severity.
class AdviceActions extends StatelessWidget {
  final Advice advice;
  final VoidCallback onResolved;
  final VoidCallback onRequestReport;
  final VoidCallback onRequestTechnician;
  final VoidCallback onCivilDefense;

  const AdviceActions({
    super.key,
    required this.advice,
    required this.onResolved,
    required this.onRequestReport,
    required this.onRequestTechnician,
    required this.onCivilDefense,
  });

  @override
  Widget build(BuildContext context) {
    final (primary, secondary) = switch (advice.severity) {
      Severity.safe => (
        _ActionButton(
          label: 'انحلّت المشكلة',
          icon: Icons.check,
          fill: AppColors.safeCta,
          onTap: onResolved,
        ),
        _ActionButton(
          label: 'جهّز تقريراً فنياً',
          icon: Icons.insert_chart_outlined_rounded,
          outline: AppColors.primary,
          onTap: onRequestReport,
        ),
      ),
      Severity.moderate => (
        _ActionButton(
          label: 'طلب فنّي الآن',
          icon: Icons.phone_outlined,
          fill: AppColors.indigo,
          onTap: onRequestTechnician,
        ),
        _ActionButton(
          label: 'تجهيز تقرير شامل',
          icon: Icons.insert_chart_outlined_rounded,
          outline: AppColors.primary,
          onTap: onRequestReport,
        ),
      ),
      Severity.danger => (
        _ActionButton(
          label: 'طلب فني طوارئ الآن',
          icon: Icons.phone_outlined,
          fill: AppColors.danger,
          onTap: onRequestTechnician,
        ),
        _ActionButton(
          label: 'طوارئ الدفاع المدني',
          icon: Icons.monitor_heart_outlined,
          outline: AppColors.danger,
          onTap: onCivilDefense,
        ),
      ),
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          advice.ctaLabel,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 13.5,
            fontWeight: FontWeight.w600,
            color: AppColors.slate400,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: primary),
            const SizedBox(width: 10),
            Expanded(child: secondary),
          ],
        ),
      ],
    );
  }
}

/// Filled when [fill] is given, otherwise white with a [outline] border.
class _ActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color? fill;
  final Color? outline;
  final VoidCallback onTap;

  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
    this.fill,
    this.outline,
  });

  @override
  Widget build(BuildContext context) {
    final filled = fill != null;
    final fg = filled ? Colors.white : (outline ?? AppColors.primary);
    return SizedBox(
      height: 44,
      child: Material(
        color: filled ? fill : Colors.white,
        elevation: filled ? 2 : 0,
        shadowColor: const Color(0x33000000),
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Ink(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: filled ? null : Border.all(color: outline ?? fg),
            ),
            child: Center(
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(icon, size: 18, color: fg),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: fg,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
