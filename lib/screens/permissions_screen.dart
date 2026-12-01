import 'package:flutter/material.dart';
import '../widgets.dart';

class PermissionsScreen extends StatelessWidget {
  final String userName;
  const PermissionsScreen({super.key, required this.userName});

  void _finish(BuildContext context) {
    showMsg(
      context,
      'لا يمكن إكمال إنشاء الحساب بعد: توثيق الخادم المتاح لا يحتوي حتى الآن على واجهة تسجيل العملاء والتحقق من البريد.',
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      title: 'إنشاء حساب',
      body: const Text(
        'تم تجهيز بيانات الحساب والعنوان. بقي ربط واجهة إنشاء الحساب والتحقق من البريد الإلكتروني في الخادم قبل تفعيل الحساب.',
        textAlign: TextAlign.right,
        style: TextStyle(fontSize: 14, height: 1.6),
      ),
      bottom: PrimaryButton('إنشاء حسابي', onPressed: () => _finish(context)),
    );
  }
}
