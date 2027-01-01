import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../animations.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import 'account_screen.dart';
import 'home_screen.dart';
import 'messages_screen.dart';
import 'orders_screen.dart';

/// Bottom-navigation host: home / my requests / messages / account.
class MainShell extends StatefulWidget {
  final String? userName;
  const MainShell({super.key, this.userName});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _i = 0;

  static const _icons = [
    Icons.home_rounded,
    Icons.assignment_outlined,
    Icons.mail_outline_rounded,
    Icons.account_circle_outlined,
  ];

  List<String> _labels(AppLocalizations l) => [
    l.navHome,
    l.navRequests,
    l.navMessages,
    l.navAccount,
  ];

  Widget _tab() => switch (_i) {
    0 => HomeScreen(userName: widget.userName),
    2 => const MessagesScreen(showBack: false),
    1 => const OrdersScreen(),
    _ => const AccountScreen(),
  };

  @override
  Widget build(BuildContext context) {
    // System back returns to the first tab before leaving the app.
    return PopScope(
      canPop: _i == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _i = 0);
      },
      child: _scaffold(context),
    );
  }

  Widget _scaffold(BuildContext context) {
    final labels = _labels(context.l10n);
    return Scaffold(
      body: RepaintBoundary(
        child: AnimatedSwitcher(
          duration: reduceMotion(context)
              ? Duration.zero
              : const Duration(milliseconds: 260),
          switchInCurve: Curves.easeOutExpo,
          switchOutCurve: Curves.easeIn,
          transitionBuilder: (child, anim) => FadeTransition(
            opacity: anim,
            child: SlideTransition(
              position: Tween(
                begin: const Offset(0, 0.02),
                end: Offset.zero,
              ).animate(anim),
              child: child,
            ),
          ),
          child: KeyedSubtree(key: ValueKey(_i), child: _tab()),
        ),
      ),
      // Figma "bar": #DFE5F1 sheet with 16pt top corners holding four
      // responsive pills (up to 84x40, 77pt tall) so narrow screens never
      // overflow. The selected pill is solid and shows its icon.
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.blue100,
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
          boxShadow: [
            BoxShadow(
              color: Color(0x140F172A),
              blurRadius: 18,
              offset: Offset(0, -4),
            ),
          ],
        ),
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(
            14,
            18,
            14,
            math.max(18, MediaQuery.paddingOf(context).bottom),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var i = 0; i < _icons.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.center,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 84),
                      child: Semantics(
                        button: true,
                        selected: _i == i,
                        label: labels[i],
                        child: Pressable(
                          onTap: () {
                            HapticFeedback.selectionClick();
                            setState(() => _i = i);
                          },
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 260),
                            curve: Curves.easeOutExpo,
                            width: double.infinity,
                            height: 40,
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: _i == i
                                  ? AppColors.primary
                                  : AppColors.actionSubtle,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: _i == i
                                  ? const [
                                      BoxShadow(
                                        color: Color(0x40254A9B),
                                        blurRadius: 12,
                                        offset: Offset(0, 4),
                                      ),
                                    ]
                                  : null,
                            ),
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              transitionBuilder: (w, a) => FadeTransition(
                                opacity: a,
                                child: ScaleTransition(scale: a, child: w),
                              ),
                              child: _i == i
                                  ? Icon(
                                      _icons[i],
                                      key: ValueKey('i$i'),
                                      color: Colors.white,
                                      size: 20,
                                    )
                                  : Text(
                                      labels[i],
                                      key: ValueKey('t$i'),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        height: 24 / 14,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.navy,
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
