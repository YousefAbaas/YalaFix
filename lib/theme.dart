import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'motion/page_transitions.dart';

class AppColors {
  // Design tokens read from Figma variables (action/primary, blue/*).
  static const primary = Color(0xFF254A9B); // action/primary (blue/600)
  static const primaryHover = Color(0xFF1E3C7E); // action/primary-hover (blue/700)
  static const navy = Color(0xFF183065); // blue/800 (titles)
  static const blue100 = Color(0xFFDFE5F1); // input fill on login
  static const actionSubtle = Color(0xFFF1F3F8); // action/primary-subtle
  static const field = Color(0xFFF1F2F8);
  static const teal = Color(0xFF14B8A6);
  static const orange = Color(0xFFF39C12);
  static const error = Color(0xFFD32F2F);
  static const errorBg = Color(0xFFFFF0F0);
  static const hint = Color(0xFF6B7280);
  static const dotOff = Color(0xFFC5CEE0);
  static const successBg = Color(0xFFC9F5DC);
  static const success = Color(0xFF1B7F4B);

  // Assistant / chat tokens (sampled from the exported design frames).
  static const chatBg = Color(0xFFF2F2F7);
  static const assistantTeal = Color(0xFF0E7C86);
  static const tealBorder = Color(0xFF90C3C8);
  static const ink = Color(0xFF0F172A);
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B);
  static const slate600 = Color(0xFF475569);
  static const chipGray = Color(0xFFE9ECF3);
  static const online = Color(0xFF16A34A);
  static const indigo = Color(0xFF4F46E5);
  static const amber = Color(0xFFF59E0B);
  static const amberBg = Color(0xFFFFFBEB);
  static const amberPill = Color(0xFFFEF4CE);
  static const sand = Color(0xFFF6E9D4);
  static const sandText = Color(0xFF92400E);
  static const safe = Color(0xFF10B981);
  static const safeBg = Color(0xFFECFDF5);
  static const safePill = Color(0xFFBBF7D0);
  static const safeCta = Color(0xFF059669);
  static const danger = Color(0xFFE11D48);
  static const dangerBg = Color(0xFFFFF1F2);
  static const dangerPill = Color(0xFFFFE4E6);
  static const sheetScrim = Color(0x69D7D7D7);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary, primary: AppColors.primary),
    scaffoldBackgroundColor: Colors.white,
  );
  return base.copyWith(
    textTheme: GoogleFonts.almaraiTextTheme(base.textTheme),
    pageTransitionsTheme: appPageTransitionsTheme,
  );
}
