import 'package:flutter/widgets.dart';

import 'auth_api.dart';

/// Gives every screen the app's [AuthApi] without global state.
class AuthScope extends InheritedWidget {
  const AuthScope({super.key, required this.api, required super.child});

  final AuthApi api;

  static AuthApi of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AuthScope>();
    assert(scope != null, 'AuthScope is missing above this widget');
    return scope!.api;
  }

  @override
  bool updateShouldNotify(AuthScope oldWidget) => api != oldWidget.api;
}
