import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import '../widgets/ai_energy_visualizer.dart';
import '../art.dart';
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
            const BlueprintBackground(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  const FadeSlideIn(
                    dy: 24,
                    duration: Duration(milliseconds: 600),
                    child: PopIn(
                      child: SizedBox.square(
                        dimension: 224,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            AiEnergyVisualizer(size: 224),
                            AppLogo(height: 132),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 52),
                  FadeSlideIn(
                    index: 2,
                    child: PrimaryButton(
                      context.l10n.loginWithEmail,
                      onPressed: () =>
                          Navigator.of(context).push(appRoute(const LoginScreen())),
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    index: 3,
                    child: SecondaryButton(
                      context.l10n.continueWithGoogle,
                      icon: const GoogleGlyph(),
                      // TODO: Google Sign-In (google_sign_in package + Firebase).
                      // Until it exists this must NOT enter the app: signing in
                      // without credentials would bypass authentication.
                      onPressed: () => showMsg(
                        context,
                        context.l10n.comingSoonTab(
                          context.l10n.continueWithGoogle,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context).push(appRoute(const SignupFlow())),
                    child: Text(
                      context.l10n.createNewAccount,
                      style: const TextStyle(
                        color: AppColors.navy,
                        fontWeight: FontWeight.w700,
                        fontSize: 15,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    context.l10n.termsNotice,
                    style: const TextStyle(fontSize: 13),
                  ),
                  const SizedBox(height: 24),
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
