import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../core/l10n/locale_controller.dart';
import '../l10n/l10n.dart';
import '../theme.dart';

/// Human-readable name of the current choice (for the settings row).
String languageLabel(BuildContext context, Locale? locale) {
  final l = context.l10n;
  return switch (locale?.languageCode) {
    'ar' => l.languageArabic,
    'en' => l.languageEnglish,
    _ => l.languageSystem,
  };
}

/// Bottom sheet to pick the app language (or follow the device).
Future<void> showLanguageSheet(BuildContext context) {
  final controller = LocaleScope.of(context);
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (sheetContext) => ListenableBuilder(
      listenable: controller,
      builder: (_, __) {
        final l = sheetContext.l10n;
        Widget option(String label, Locale? value) => _LanguageOption(
          label: label,
          selected: controller.locale == value,
          onTap: () {
            unawaited(controller.setLocale(value));
            Navigator.of(sheetContext).pop();
          },
        );
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 0, 20, 8),
                child: Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l.languageTitle,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              option(l.languageSystem, null),
              option(l.languageArabic, const Locale('ar')),
              option(l.languageEnglish, const Locale('en')),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    ),
  );
}

class _LanguageOption extends StatelessWidget {
  const _LanguageOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 180),
            child: selected
                ? const Icon(
                    Icons.check_rounded,
                    key: ValueKey('on'),
                    color: AppColors.primary,
                  )
                : const SizedBox(key: ValueKey('off'), width: 24),
          ),
        ],
      ),
    ),
  );
}
