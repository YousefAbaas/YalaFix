import 'package:flutter/material.dart';
import '../motion/fade_slide_in.dart';
import '../motion/motion.dart';
import '../theme.dart';
import '../widgets.dart';
import 'welcome_screen.dart';

class _Page {
  final String image, title, body;
  const _Page(this.image, this.title, this.body);
}

const _pages = [
  _Page('assets/images/onboarding1.png', 'شخّص العطل بالذكاء الاصطناعي',
      'صف مشكلتك بنص أو صورة، وقد تُحل خلال دقائق دون زيارة فني'),
  _Page('assets/images/onboarding2.png', 'فنيون موثّقون، وتكلفة واضحة مسبقاً',
      'يصل تقريرك للفني المناسب مع السعر التقريبي للخدمة'),
  _Page('assets/images/onboarding3.png', 'ضمان 30 يوماً بعد الإصلاح',
      'الدفع نقداً بعد الإنجاز مع ضمان إلكتروني داخل التطبيق'),
];

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});
  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _index = 0;

  void _finish() => Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const WelcomeScreen()));

  void _next() {
    if (_index == _pages.length - 1) {
      _finish();
    } else {
      _controller.nextPage(duration: Motion.medium, curve: Motion.standard);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  /// Fractional page position, safe to read before the controller attaches.
  double get _page {
    if (_controller.hasClients && _controller.position.haveDimensions) {
      return _controller.page ?? _index.toDouble();
    }
    return _index.toDouble();
  }

  @override
  Widget build(BuildContext context) {
    final last = _index == _pages.length - 1;
    final reduced = Motion.reduced(context);
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Align(
            alignment: AlignmentDirectional.topStart,
            child: AnimatedOpacity(
              duration: Motion.base,
              opacity: last ? 0 : 1,
              child: IgnorePointer(
                ignoring: last,
                child: TextButton(
                  onPressed: _finish,
                  child: const Text('تخطي',
                      style: TextStyle(
                          color: AppColors.navy, fontWeight: FontWeight.w600)),
                ),
              ),
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: _pages.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) {
                final p = _pages[i];
                // Parallax: image and text drift at different speeds while
                // the page fades/scales as it leaves or arrives.
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final delta = reduced ? 0.0 : (_page - i).clamp(-1.0, 1.0);
                    final near = 1 - delta.abs();
                    return Opacity(
                      opacity: near.clamp(0.0, 1.0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 24),
                        child: Column(children: [
                          Expanded(
                            child: Transform.translate(
                              offset: Offset(delta * 48, 0),
                              child: Transform.scale(
                                scale: 0.9 + 0.1 * near,
                                child: Image.asset(p.image,
                                    fit: BoxFit.contain,
                                    errorBuilder: (_, __, ___) => const Icon(
                                        Icons.image_outlined,
                                        size: 120,
                                        color: AppColors.dotOff)),
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Transform.translate(
                            offset: Offset(delta * 96, 0),
                            child: Column(children: [
                              Text(p.title,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.black87)),
                              const SizedBox(height: 8),
                              Text(p.body,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(
                                      fontSize: 15,
                                      color: AppColors.hint,
                                      height: 1.5)),
                            ]),
                          ),
                        ]),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          const SizedBox(height: 24),
          StepDots(_index),
          const SizedBox(height: 32),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: FadeSlideIn(
              delay: const Duration(milliseconds: 300),
              child: PrimaryButton(last ? 'ابدأ الآن' : 'التالي', onPressed: _next),
            ),
          ),
          const SizedBox(height: 56),
        ]),
      ),
    );
  }
}
