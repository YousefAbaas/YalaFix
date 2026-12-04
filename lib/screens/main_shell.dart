import 'package:flutter/material.dart';

import '../features/messaging/app_bottom_nav.dart';
import '../features/messaging/conversations_screen.dart';
import '../features/orders/orders_screen.dart';
import '../motion/motion.dart';
import '../theme.dart';
import 'home_screen.dart';

/// Hosts the four main tabs behind the animated bottom bar. Tab order follows
/// [kMainDestinations]: home, requests, messages, account.
class MainShell extends StatefulWidget {
  final String userName;
  const MainShell({super.key, this.userName = 'ليلى'});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  Widget _tab(int i) => switch (i) {
        0 => HomeScreen(userName: widget.userName),
        2 => ConversationsScreen(onBack: () => setState(() => _index = 0)),
        1 => const OrdersScreen(),
        _ => const _TabPlaceholder('حسابي'),
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chatBg,
      body: AnimatedSwitcher(
        duration: Motion.medium,
        switchInCurve: Motion.enter,
        switchOutCurve: Motion.exit,
        layoutBuilder: (current, previous) => Stack(
          fit: StackFit.expand,
          children: [...previous, if (current != null) current],
        ),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: animation.drive(Tween<Offset>(
                begin: const Offset(0, 0.02), end: Offset.zero)),
            child: child,
          ),
        ),
        child: KeyedSubtree(key: ValueKey(_index), child: _tab(_index)),
      ),
      bottomNavigationBar: AppBottomNav(
        current: _index,
        onSelect: (i) => setState(() => _index = i),
      ),
    );
  }
}

/// Stand-in for tabs that have no design yet.
class _TabPlaceholder extends StatelessWidget {
  final String title;
  const _TabPlaceholder(this.title);

  @override
  Widget build(BuildContext context) => SafeArea(
        child: Center(
          child: Text('$title — قريباً',
              style: const TextStyle(fontSize: 16, color: AppColors.hint)),
        ),
      );
}
