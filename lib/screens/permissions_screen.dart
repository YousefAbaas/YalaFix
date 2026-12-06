import 'package:material_ui/material_ui.dart';
import 'package:permission_handler/permission_handler.dart';

import '../animations.dart';
import '../l10n/l10n.dart';
import '../widgets.dart';
import 'main_shell.dart';

class PermissionsScreen extends StatelessWidget {
  final String userName;
  const PermissionsScreen({super.key, required this.userName});

  Future<void> _finish(BuildContext context) async {
    await [
      Permission.location,
      Permission.notification,
      Permission.camera,
    ].request();
    // TODO: send the collected signup data to your backend here
    if (!context.mounted) return;
    Navigator.of(
      context,
    ).pushAndRemoveUntil(appRoute(MainShell(userName: userName)), (_) => false);
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: context.l10n.createAccount,
      body: Text(context.l10n.permissionsIntro, style: const TextStyle(fontSize: 14)),
      bottom: PrimaryButton(
        context.l10n.createMyAccount,
        onPressed: () => _finish(context),
      ),
    );
  }
}
