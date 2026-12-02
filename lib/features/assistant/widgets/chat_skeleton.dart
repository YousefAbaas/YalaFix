import 'package:flutter/material.dart';

import '../../../theme.dart';

/// Pulsing placeholder shown while the assistant is "thinking".
/// Falls back to a static placeholder when the OS asks to reduce motion.
class ChatSkeleton extends StatefulWidget {
  const ChatSkeleton({super.key});

  @override
  State<ChatSkeleton> createState() => _ChatSkeletonState();
}

class _ChatSkeletonState extends State<ChatSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
    lowerBound: 0.45,
    upperBound: 1,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
      _pulse.value = 0.8;
    } else if (!_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'جاري التحليل',
      child: FadeTransition(
        opacity: _pulse,
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _Block(width: 230, height: 44, radius: 22),
            SizedBox(height: 12),
            _Block(width: 260, height: 120, radius: 20),
          ],
        ),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  final double width, height, radius;
  const _Block({
    required this.width,
    required this.height,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.slate300,
      borderRadius: BorderRadius.circular(radius),
    ),
    child: SizedBox(width: width, height: height),
  );
}
