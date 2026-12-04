import 'package:flutter/material.dart';

import '../animations.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import 'account_screen.dart';
import 'home_screen.dart';
import 'messages_screen.dart';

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
    Icons.person_outline_rounded,
  ];

  List<String> _labels(AppLocalizations l) => [
    l.navHome,
    l.navRequests,
    l.navMessages,
    l.navAccount,
  ];

  Widget _tab() => switch (_i) {
    0 => HomeScreen(userName: widget.userName),
    2 => MessagesScreen(showBack: false),
    // TODO: "My requests" and "Account" are not in the Figma file yet.
    1 => _ComingSoon(context.l10n.navRequests),
    _ => AccountScreen(),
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
      body: AnimatedSwitcher(
        duration: reduceMotion(context)
            ? Duration.zero
            : Duration(milliseconds: 260),
        switchInCurve: Curves.easeOut,
        child: KeyedSubtree(key: ValueKey(_i), child: _tab()),
      ),
      bottomNavigationBar: SafeArea(
        child: Container(
          margin: EdgeInsetsDirectional.fromSTEB(10, 0, 10, 8),
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.navBg,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Row(
            children: [
              for (var i = 0; i < _icons.length; i++)
                Expanded(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 3),
                    child: Pressable(
                      onTap: () => setState(() => _i = i),
                      child: AnimatedContainer(
                        duration: Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        height: 42,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _i == i ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: AnimatedSwitcher(
                          duration: Duration(milliseconds: 200),
                          transitionBuilder: (w, a) => FadeTransition(
                            opacity: a,
                            child: ScaleTransition(scale: a, child: w),
                          ),
                          child: _i == i
                              ? Icon(
                                  _icons[i],
                                  key: ValueKey('i$i'),
                                  color: Colors.white,
                                  size: 22,
                                )
                              : Text(
                                  labels[i],
                                  key: ValueKey('t$i'),
                                  maxLines: 1,
                                  style: TextStyle(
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
        context.l10n.comingSoonTab(title),
        style: TextStyle(color: AppColors.hint, fontSize: 16),
      ),
    ),
  );
}
