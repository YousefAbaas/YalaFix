import 'package:material_ui/material_ui.dart';

class AppColors {
  // Core brand tokens, read from the Figma variables.
  static const primary = Color(0xFF254A9B); // action/primary (blue/600)
  static const primaryHover = Color(0xFF1E3C7E); // action/primary-hover (blue/700)
  static const navy = Color(0xFF183065); // blue/800 (titles)
  static const blue100 = Color(0xFFDFE5F1); // login input fill, tab bar
  static const actionSubtle = Color(0xFFF1F3F8); // action/primary-subtle
  static const backgroundSecondary = Color(0xFFF2F2F7); // Backgrounds/Secondary
  static const ink = Color(0xFF0F172A); // slate/900
  static const slate100 = Color(0xFFF1F5F9);
  static const slate200 = Color(0xFFE2E8F0);
  static const slate300 = Color(0xFFCBD5E1);
  static const slate400 = Color(0xFF94A3B8);
  static const slate500 = Color(0xFF64748B); // text/placeholder
  static const slate600 = Color(0xFF475569);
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

ThemeData buildTheme() => ThemeData(
  useMaterial3: true,
  fontFamily: 'Almarai', // bundled in assets/fonts (no runtime download)
  colorScheme: ColorScheme.fromSeed(
    seedColor: AppColors.primary,
    primary: AppColors.primary,
  ),
  scaffoldBackgroundColor: Colors.white,
);
