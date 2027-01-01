import 'package:material_ui/material_ui.dart';

import '../core/auth/auth_api.dart';
import '../core/auth/auth_scope.dart';
import '../loading.dart';
import 'main_shell.dart';
import 'onboarding_screen.dart';

/// First screen: the app for a saved customer session, otherwise onboarding.
class SessionGate extends StatefulWidget {
  const SessionGate({super.key});

  @override
  State<SessionGate> createState() => _SessionGateState();
}

class _SessionGateState extends State<SessionGate> {
  Future<AuthUser?>? _restore;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _restore ??= AuthScope.of(context).restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<AuthUser?>(
      future: _restore,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Colors.white,
            body: AppLoadingView(),
          );
        }
        final user = snapshot.data;
        return user == null
            ? const OnboardingScreen()
            : MainShell(userName: user.fullName);
      },
    );
  }
}
