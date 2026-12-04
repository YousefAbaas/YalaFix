import 'package:flutter/material.dart';

import '../../../motion/pressable.dart';
import '../../../theme.dart';

/// Chat header: avatar + title/status on the start side, two square buttons on
/// the end side. Defaults describe the AI assistant; the technician chat passes
/// its own [title], [status], [avatar] and [actionIcon].
class AssistantHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onMenu;
  final String title;
  final String status;
  final Widget avatar;
  final IconData actionIcon;
  final String actionLabel;

  const AssistantHeader({
    super.key,
    required this.onBack,
    required this.onMenu,
    this.title = 'المساعد الذكي',
    this.status = 'جاهز لتشخيص العطل',
    this.avatar = const BotAvatar(),
    this.actionIcon = Icons.menu,
    this.actionLabel = 'سجل المحادثات',
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border.fromBorderSide(BorderSide(color: Color(0x750E7C86))),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(5),
          bottom: Radius.circular(17),
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(17, 14, 20, 14),
          child: Row(
            children: [
              avatar,
              const SizedBox(width: 10),
              Expanded(child: _Titles(title: title, status: status)),
              _SquareButton(
                icon: actionIcon,
                label: actionLabel,
                onTap: onMenu,
              ),
              const SizedBox(width: 13),
              _SquareButton(
                icon: Icons.chevron_left,
                label: 'رجوع',
                onTap: onBack,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Titles extends StatelessWidget {
  final String title;
  final String status;
  const _Titles({required this.title, required this.status});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          title,
          style: const TextStyle(
              fontSize: 16, height: 1.5, fontWeight: FontWeight.w700, color: Colors.black),
        ),
        const SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const _PresenceDot(),
            const SizedBox(width: 8),
            Text(status,
                style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black)),
          ],
        ),
      ],
    );
  }
}

/// Green "online" dot with a slow, soft pulse (static under reduce-motion).
class _PresenceDot extends StatefulWidget {
  const _PresenceDot();

  @override
  State<_PresenceDot> createState() => _PresenceDotState();
}

class _PresenceDotState extends State<_PresenceDot>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _pulse.stop();
    } else if (!_pulse.isAnimating) {
      _pulse.repeat();
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 14,
      height: 14,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: _pulse,
            builder: (context, _) {
              final t = _pulse.value;
              return Container(
                width: 9 + 5 * t,
                height: 9 + 5 * t,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  // AppColors.online (22,163,74) fading out; avoids newer-Flutter-only APIs.
                  color: Color.fromRGBO(22, 163, 74, 0.35 * (1 - t)),
                ),
              );
            },
          ),
          const DecoratedBox(
            decoration:
                BoxDecoration(color: AppColors.online, shape: BoxShape.circle),
            child: SizedBox(width: 9, height: 9),
          ),
        ],
      ),
    );
  }
}

class BotAvatar extends StatelessWidget {
  final double size;
  const BotAvatar({super.key, this.size = 46});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: AppColors.ink, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/assistant_bot.png',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            const Icon(Icons.smart_toy_outlined, color: AppColors.primary),
      ),
    );
  }
}

class _SquareButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _SquareButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: Pressable(
        child: Material(
          color: AppColors.slate100,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(
              width: 36,
              height: 36,
              // Force the arrow to point left like the design (even in RTL).
              child: Icon(icon,
                  size: 20,
                  color: AppColors.primary,
                  textDirection: TextDirection.ltr),
            ),
          ),
        ),
      ),
    );
  }
}
