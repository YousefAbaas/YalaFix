import 'package:flutter/material.dart';

import '../animations.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'language_sheet.dart';
import 'login_screen.dart';
import 'signup_flow.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  SizedBox(height: 60),
                  FadeSlideIn(
                    dy: 24,
                    duration: Duration(milliseconds: 600),
                    child: AppLogo(height: 150),
                  ),
                  SizedBox(height: 90),
                  FadeSlideIn(
                    index: 2,
                    child: PrimaryButton(
                      context.l10n.loginWithEmail,
                      onPressed: () =>
                          Navigator.of(context).push(appRoute(LoginScreen())),
                    ),
                  ),
                  SizedBox(height: 14),
                  FadeSlideIn(
                    index: 3,
                    child: SecondaryButton(
                      context.l10n.continueWithGoogle,
                      icon: Text(
                        'G',
                        style: TextStyle(
                          color: Color(0xFF4285F4),
                          fontWeight: FontWeight.w900,
                          fontSize: 18,
                        ),
                      ),
                      // TODO: Google Sign-In (needs a backend token-exchange endpoint).
                      // It must never open the app without a signed-in session.
                      onPressed: () => showMsg(
                        context,
                        context.l10n.comingSoonTab(
                          context.l10n.continueWithGoogle,
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: 18),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).push(appRoute(SignupFlow())),
                    child: Text(
                      context.l10n.createNewAccount,
                      style: TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  Spacer(),
                  Text(
                    context.l10n.termsNotice,
                    style: TextStyle(fontSize: 13),
                  ),
                  SizedBox(height: 24),
                ],
              ),
            ),
            PositionedDirectional(
              top: 4,
              end: 8,
              child: IconButton(
                tooltip: context.l10n.languageTitle,
                icon: const Icon(Icons.language_rounded, color: AppColors.navy),
                onPressed: () => showLanguageSheet(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
