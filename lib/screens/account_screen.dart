import 'package:flutter/material.dart';

import '../animations.dart';
import '../core/l10n/locale_controller.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'language_sheet.dart';

/// Account tab. Today it only hosts the language setting; profile and
/// security settings arrive with the backend.
class AccountScreen extends StatelessWidget {
  const AccountScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = LocaleScope.of(context).locale;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FadeSlideIn(
            child: Text(
              l.navAccount,
              style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
            ),
          ),
          const SizedBox(height: 16),
          FadeSlideIn(
            index: 1,
            child: Pressable(
              onTap: () => showLanguageSheet(context),
              child: InfoCard(
                child: Row(
                  children: [
                    const Icon(
                      Icons.language_rounded,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l.languageTitle,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                    ),
                    Text(
                      languageLabel(context, locale),
                      style: const TextStyle(color: AppColors.hint),
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.hint,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
