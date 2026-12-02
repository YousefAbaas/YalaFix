import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const primary = Color(0xFF234A9C);
  static const navy = Color(0xFF1B2F6B);
  static const field = Color(0xFFF1F2F8);
  static const teal = Color(0xFF14B8A6);
  static const orange = Color(0xFFF39C12);
  static const error = Color(0xFFD32F2F);
  static const errorBg = Color(0xFFFFF0F0);
  static const hint = Color(0xFF6B7280);
  static const dotOff = Color(0xFFC5CEE0);
  static const successBg = Color(0xFFC9F5DC);
  static const success = Color(0xFF1B7F4B);
  // Chat / report palette (sampled from the Figma frames)
  static const chatTeal = Color(0xFF0E7C86);
  static const chatBlue = Color(0xFF254A9B);
  static const danger = Color(0xFFDC2626);
  static const dangerBg = Color(0xFFFFE9EC);
  static const warn = Color(0xFFB45309);
  static const warnBg = Color(0xFFFFF1D6);
  static const okGreen = Color(0xFF16A34A);
  static const okBg = Color(0xFFD7F5E3);
  static const line = Color(0xFFE5E7EB);
  static const navBg = Color(0xFFE3E8F4);
}

ThemeData buildTheme() {
  final base = ThemeData(
    useMaterial3: true,
    colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary, primary: AppColors.primary),
    scaffoldBackgroundColor: Colors.white,
  );
  return base.copyWith(textTheme: GoogleFonts.tajawalTextTheme(base.textTheme));
}
