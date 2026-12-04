import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';

class NavDestination {
  final String label;
  final IconData icon;
  const NavDestination(this.label, this.icon);
}

const kMainDestinations = [
  NavDestination('الرئيسية', Icons.home_outlined),
  NavDestination('طلباتي', Icons.receipt_long_outlined),
  NavDestination('الرسائل', Icons.mail_outline_rounded),
  NavDestination('حسابي', Icons.account_circle_outlined),
];

/// Bottom bar from the Figma "bar" component: #DFE5F1 sheet with 16pt top
/// corners holding four 84x40 pills. The selected pill is solid primary and
/// shows only its icon; the others are pale with a bold label. Colours and
/// content cross-fade when the selection changes.
class AppBottomNav extends StatelessWidget {
  final int current;
  final ValueChanged<int> onSelect;
  final List<NavDestination> destinations;

  const AppBottomNav({
    super.key,
    required this.current,
    required this.onSelect,
    this.destinations = kMainDestinations,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: AppColors.blue100,
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      child: Padding(
        // 77pt total in the design (pills are 40pt tall).
        padding: EdgeInsets.fromLTRB(16, 18, 16, math.max(18, bottomInset)),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < destinations.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              _NavPill(
                destination: destinations[i],
                selected: i == current,
                onTap: () => onSelect(i),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  final NavDestination destination;
  final bool selected;
  final VoidCallback onTap;
  const _NavPill({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: Pressable(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: Motion.medium,
            curve: Motion.standard,
            width: 84,
            height: 40,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : AppColors.actionSubtle,
              borderRadius: BorderRadius.circular(999),
            ),
            child: Center(
              child: AnimatedSwitcher(
                duration: Motion.base,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: ScaleTransition(scale: animation, child: child),
                ),
                child: selected
                    ? Icon(destination.icon,
                        key: const ValueKey('icon'),
                        size: 20,
                        color: Colors.white)
                    : Text(destination.label,
                        key: const ValueKey('label'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14,
                            height: 24 / 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
