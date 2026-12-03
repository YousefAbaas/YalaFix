import 'package:flutter/material.dart';
import 'package:permission_handler/permission_handler.dart';

import '../widgets.dart';
import '../animations.dart';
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
      title: 'إنشاء حساب',
      body: const Text(
        'لضمان تجربة أفضل، يحتاج التطبيق إلى بعض الأذونات',
        style: TextStyle(fontSize: 14),
      ),
      bottom: PrimaryButton('إنشاء حسابي', onPressed: () => _finish(context)),
    );
  }
}
