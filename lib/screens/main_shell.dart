import 'package:flutter/material.dart';

import '../animations.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'messages_screen.dart';

/// Bottom-navigation host: home / my requests / messages / account.
class MainShell extends StatefulWidget {
  final String userName;
  const MainShell({super.key, this.userName = 'ليلى'});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;

  static const _items = [
    (Icons.home_rounded, 'الرئيسية'),
    (Icons.assignment_outlined, 'طلباتي'),
    (Icons.mail_outline_rounded, 'الرسائل'),
    (Icons.person_outline_rounded, 'حسابي'),
  ];

  Widget _tab() => switch (_i) {
    0 => HomeScreen(userName: widget.userName),
    2 => const MessagesScreen(showBack: false),
    // TODO: "My requests" and "Account" are not in the Figma file yet.
    1 => const _ComingSoon('طلباتي'),
    _ => const _ComingSoon('حسابي'),
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedSwitcher(
        duration: reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 260),
        switchInCurve: Curves.easeOut,
        child: KeyedSubtree(key: ValueKey(_i), child: _tab()),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: const EdgeInsets.fromLTRB(10, 0, 10, 8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.navBg,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 3),
                    child: Pressable(
                      onTap: () => setState(() => _i = i),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _i == i ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: AnimatedSwitcher(
                          duration: const Duration(milliseconds: 200),
                          transitionBuilder: (w, a) => FadeTransition(
                            opacity: a,
                            child: ScaleTransition(scale: a, child: w),
                          ),
                          child: _i == i
                              ? Icon(
                                  _items[i].$1,
                                  key: ValueKey('i$i'),
                                  color: Colors.white,
                                  size: 22,
                                )
                              : Text(
                                  _items[i].$2,
                                  key: ValueKey('t$i'),
                                  maxLines: 1,
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.navy,
                                  ),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ComingSoon extends StatelessWidget {
  final String title;
  const _ComingSoon(this.title);

  @override
  Widget build(BuildContext context) => SafeArea(
    child: Center(
      child: Text(
        '$title - قريباً',
        style: const TextStyle(color: AppColors.hint, fontSize: 16),
      ),
    ),
  );
}
