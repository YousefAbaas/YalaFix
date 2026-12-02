import 'package:flutter/material.dart';

import '../../../theme.dart';
import '../assistant_models.dart';

/// Colour/icon set for each [Severity] (values sampled from the design).
class SeverityStyle {
  final Color chipBg, chipBorder, pillBg, pillText, chipIconBg, chipLabel;
  final IconData chipIcon;
  final Color cardIconBg, cardIconFg;
  final IconData cardIcon;
  final Color badgeBg, badgeBorder, badgeText;
  final Color warnBg, warnBorder, warnText, warnIcon;

  const SeverityStyle({
    required this.chipBg,
    required this.chipBorder,
    required this.pillBg,
    required this.pillText,
    required this.chipIconBg,
    required this.chipLabel,
    required this.chipIcon,
    required this.cardIconBg,
    required this.cardIconFg,
    required this.cardIcon,
    required this.badgeBg,
    required this.badgeBorder,
    required this.badgeText,
    required this.warnBg,
    required this.warnBorder,
    required this.warnText,
    required this.warnIcon,
  });

  static const _safe = SeverityStyle(
    chipBg: AppColors.safeBg,
    chipBorder: Color(0xFFA7F3D0),
    pillBg: AppColors.safePill,
    pillText: Color(0xFF15803D),
    chipIconBg: AppColors.safe,
    chipLabel: Color(0xFF064E3B),
    chipIcon: Icons.verified_user_outlined,
    cardIconBg: Color(0xFFEEF2FF),
    cardIconFg: AppColors.indigo,
    cardIcon: Icons.handyman_outlined,
    badgeBg: Color(0xFFEEF2FF),
    badgeBorder: Color(0xFFC7D2FE),
    badgeText: AppColors.indigo,
    warnBg: Color(0xFFCFE2D7),
    warnBorder: Color(0xFFEAF1F2),
    warnText: AppColors.sandText,
    warnIcon: Color(0xFFD97706),
  );

  static const _moderate = SeverityStyle(
    chipBg: AppColors.amberBg,
    chipBorder: Color(0xFFFDE68A),
    pillBg: AppColors.amberPill,
    pillText: AppColors.sandText,
    chipIconBg: AppColors.amber,
    chipLabel: Color(0xFF78350F),
    chipIcon: Icons.warning_amber_rounded,
    cardIconBg: AppColors.amberBg,
    cardIconFg: Color(0xFFD97706),
    cardIcon: Icons.warning_amber_rounded,
    badgeBg: AppColors.amberBg,
    badgeBorder: Color(0xFFFDE68A),
    badgeText: Color(0xFFB45309),
    warnBg: Color(0xFFCFE2D7),
    warnBorder: Color(0xFFEAF1F2),
    warnText: AppColors.sandText,
    warnIcon: Color(0xFFD97706),
  );

  static const _danger = SeverityStyle(
    chipBg: AppColors.dangerBg,
    chipBorder: Color(0xFFFECDD3),
    pillBg: AppColors.dangerPill,
    pillText: Color(0xFF9F1239),
    chipIconBg: AppColors.danger,
    chipLabel: Color(0xFF881337),
    chipIcon: Icons.warning_amber_rounded,
    cardIconBg: AppColors.dangerBg,
    cardIconFg: AppColors.danger,
    cardIcon: Icons.warning_amber_rounded,
    badgeBg: AppColors.dangerBg,
    badgeBorder: Color(0xFFFECDD3),
    badgeText: Color(0xFF9F1239),
    warnBg: Color(0xFFE8E5E7),
    warnBorder: Color(0xFFF1EEF0),
    warnText: Color(0xFF9F1239),
    warnIcon: AppColors.danger,
  );

  static SeverityStyle of(Severity s) => switch (s) {
    Severity.safe => _safe,
    Severity.moderate => _moderate,
    Severity.danger => _danger,
  };
}
