import 'dart:async';

import 'package:flutter/material.dart';

import '../animations.dart';
import '../core/auth/auth_api.dart';
import '../core/auth/auth_scope.dart';
import '../core/l10n/locale_controller.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'language_sheet.dart';
import 'welcome_screen.dart';

/// Account tab: signed-in email, language setting and sign-out; profile and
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
          const _SignedInCard(),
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
          const SizedBox(height: 12),
          FadeSlideIn(
            index: 2,
            child: Pressable(
              onTap: () => _signOut(context),
              child: InfoCard(
                child: Row(
                  children: [
                    const Icon(Icons.logout_rounded, color: AppColors.error),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        l.logout,
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                          color: AppColors.error,
                        ),
                      ),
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

/// Clears the saved session and returns to the welcome screen.
Future<void> _signOut(BuildContext context) async {
  final auth = AuthScope.of(context);
  final navigator = Navigator.of(context);
  await auth.logout();
  unawaited(
    navigator.pushAndRemoveUntil(appRoute(const WelcomeScreen()), (_) => false),
  );
}

/// Shows who is signed in, read from the saved session; hidden without one.
class _SignedInCard extends StatefulWidget {
  const _SignedInCard();

  @override
  State<_SignedInCard> createState() => _SignedInCardState();
}

class _SignedInCardState extends State<_SignedInCard> {
  Future<AuthUser?>? _user;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _user ??= AuthScope.of(context).restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthUser?>(
      future: _user,
      builder: (context, snapshot) {
        final email = snapshot.data?.email;
        if (email == null || email.isEmpty) return const SizedBox.shrink();
        final l = context.l10n;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: FadeSlideIn(
            index: 1,
            child: InfoCard(
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: AppColors.navBg,
                    child: Text(
                      email.substring(0, 1).toUpperCase(),
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.accountSignedInAs,
                          style: const TextStyle(
                            color: AppColors.hint,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 2),
                        // Emails are always left-to-right, even in Arabic.
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: Text(
                            email,
                            textAlign: TextAlign.start,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
