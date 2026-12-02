import 'package:flutter/material.dart';

import '../../../theme.dart';

class AssistantHeader extends StatelessWidget {
  final VoidCallback onBack;
  final VoidCallback onMenu;
  const AssistantHeader({
    super.key,
    required this.onBack,
    required this.onMenu,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border.fromBorderSide(BorderSide(color: AppColors.tealBorder)),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(24)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(17, 14, 20, 14),
          child: Row(
            children: [
              const BotAvatar(),
              const SizedBox(width: 10),
              const Expanded(child: _Titles()),
              _SquareButton(
                icon: Icons.menu,
                label: 'سجل المحادثات',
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
  const _Titles();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'المساعد الذكي',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
        SizedBox(height: 3),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.online,
                shape: BoxShape.circle,
              ),
              child: SizedBox(width: 9, height: 9),
            ),
            SizedBox(width: 8),
            Text(
              'جاهز لتشخيص العطل',
              style: TextStyle(fontSize: 14, color: AppColors.ink),
            ),
          ],
        ),
      ],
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
  const _SquareButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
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
            child: Icon(
              icon,
              size: 20,
              color: AppColors.primary,
              textDirection: TextDirection.ltr,
            ),
          ),
        ),
      ),
    );
  }
}
