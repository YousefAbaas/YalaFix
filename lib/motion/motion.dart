import 'package:flutter/material.dart';

/// Shared timing + easing so every screen moves the same way.
class Motion {
  Motion._();

  static const fast = Duration(milliseconds: 150);
  static const base = Duration(milliseconds: 250);
  static const medium = Duration(milliseconds: 350);
  static const slow = Duration(milliseconds: 500);

  /// Entrances: decelerate into place.
  static const enter = Curves.easeOutCubic;

  /// Exits: accelerate away.
  static const exit = Curves.easeInCubic;

  /// State changes that stay on screen.
  static const standard = Curves.easeInOutCubic;

  /// Gentle overshoot for pop-in elements (dialogs, badges).
  static const pop = Curves.easeOutBack;

  /// True when the OS asks to reduce motion; animations should then jump to
  /// their end state (or be skipped).
  static bool reduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}
