import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'welcome_screen.dart';

class _Page {
  final String image, title, body;
  const _Page(this.image, this.title, this.body);
}

const _images = [
  'assets/images/onboarding1.png',
  'assets/images/onboarding2.png',
  'assets/images/onboarding3.png',
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  void _finish() =>
      Navigator.of(context).pushReplacement(appRoute(const WelcomeScreen()));

  void _next() {
    if (_index == _images.length - 1) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final pages = [
      _Page(_images[0], l.onb1Title, l.onb1Body),
      _Page(_images[1], l.onb2Title, l.onb2Body),
      _Page(_images[2], l.onb3Title, l.onb3Body),
    ];
    final last = _index == _images.length - 1;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.topStart,
              child: TextButton(
                onPressed: _finish,
                child: Text(
                  context.l10n.skip,
                  style: const TextStyle(
                    color: AppColors.navy,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _images.length,
                onPageChanged: (i) => setState(() => _index = i),
                itemBuilder: (_, i) {
                  final p = pages[i];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Column(
                      children: [
                        Expanded(
                          child: Image.asset(
                            p.image,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.image_outlined,
                              size: 120,
                              color: AppColors.dotOff,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          p.title,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          p.body,
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 15,
                            color: AppColors.hint,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),
            StepDots(_index),
            const SizedBox(height: 32),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: PrimaryButton(
                last ? context.l10n.startNow : context.l10n.next,
                onPressed: _next,
              ),
            ),
            const SizedBox(height: 56),
          ],
        ),
      ),
    );
  }
}
