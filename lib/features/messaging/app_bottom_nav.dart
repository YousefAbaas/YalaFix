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
  NavDestination('حسابي', Icons.person_outline_rounded),
];

/// Pill bar: the selected destination grows into a blue pill showing only its
/// icon, the others are white pills with a label. Widths and colours animate.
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

  static const _gap = 8.0;
  static const _pad = 8.0;
  static const _selectedFactor = 1.35;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFE1E7F3),
            borderRadius: BorderRadius.circular(26),
          ),
          child: Padding(
            padding: const EdgeInsets.all(_pad),
            child: LayoutBuilder(
              builder: (context, box) {
                final n = destinations.length;
                final free = box.maxWidth - _gap * (n - 1);
                final unit = free / (n - 1 + _selectedFactor);
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    for (var i = 0; i < n; i++)
                      _NavPill(
                        destination: destinations[i],
                        selected: i == current,
                        width: i == current ? unit * _selectedFactor : unit,
                        onTap: () => onSelect(i),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _NavPill extends StatelessWidget {
  final NavDestination destination;
  final bool selected;
  final double width;
  final VoidCallback onTap;
  const _NavPill({
    required this.destination,
    required this.selected,
    required this.width,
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
            width: width,
            height: 46,
            decoration: BoxDecoration(
              color: selected ? AppColors.primary : Colors.white,
              borderRadius: BorderRadius.circular(23),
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
                        size: 22,
                        color: Colors.white)
                    : Text(destination.label,
                        key: const ValueKey('label'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.ink)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
