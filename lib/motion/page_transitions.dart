import 'package:flutter/cupertino.dart' show CupertinoPageTransitionsBuilder;
import 'package:flutter/material.dart';

import 'motion.dart';

/// Direction-aware fade + short slide for route changes. The incoming page
/// slides in from the "next" side (left in RTL) while the outgoing page drifts
/// back slightly. Skipped entirely when reduce-motion is on.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (Motion.reduced(context)) return child;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final dir = rtl ? -1.0 : 1.0;

    final enter = animation.drive(CurveTween(curve: Motion.enter));
    final leave = secondaryAnimation.drive(CurveTween(curve: Motion.standard));

    return SlideTransition(
      position: leave.drive(
        Tween<Offset>(begin: Offset.zero, end: Offset(-0.04 * dir, 0)),
      ),
      child: FadeTransition(
        opacity: enter,
        child: SlideTransition(
          position: enter.drive(
            Tween<Offset>(begin: Offset(0.08 * dir, 0), end: Offset.zero),
          ),
          child: child,
        ),
      ),
    );
  }
}

/// Registered in [buildTheme]. iOS keeps the native swipe-back transition.
const appPageTransitionsTheme = PageTransitionsTheme(
  builders: <TargetPlatform, PageTransitionsBuilder>{
    TargetPlatform.android: AppPageTransitionsBuilder(),
    TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
    TargetPlatform.linux: AppPageTransitionsBuilder(),
    TargetPlatform.macOS: AppPageTransitionsBuilder(),
    TargetPlatform.windows: AppPageTransitionsBuilder(),
    TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
  },
);
