import 'package:flutter/material.dart';
import '../services/auth_api.dart';
import '../widgets.dart';
import 'home_screen.dart';
import 'onboarding_screen.dart';
import 'welcome_screen.dart';

/// Decides the first screen: Home for a saved customer session, otherwise onboarding.
class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  late final Future<AuthUser?> _session = AuthApi.instance.restoreSession();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthUser?>(
      future: _session,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(body: Center(child: AppLogo(height: 120)));
        }
        final user = snapshot.data;
        if (user == null) return const OnboardingScreen();
        return HomeScreen(
          userEmail: user.email,
          onLogout: () => signOut(context),
        );
      },
    );
  }
}

/// Opens Home for a freshly authenticated customer, replacing the auth stack.
void openHome(BuildContext context, AuthUser user) {
  Navigator.of(context).pushAndRemoveUntil(
    MaterialPageRoute(
      builder: (routeContext) => HomeScreen(
        userEmail: user.email,
        onLogout: () => signOut(routeContext),
      ),
    ),
    (_) => false,
  );
}

/// Clears the local session and returns to the welcome screen.
Future<void> signOut(BuildContext context) async {
  final navigator = Navigator.of(context);
  try {
    await AuthApi.instance.logout();
  } catch (_) {
    // Local cleanup failure must not trap the user in the app.
  }
  navigator.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const WelcomeScreen()),
    (_) => false,
  );
}
