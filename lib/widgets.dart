import 'package:flutter/material.dart';
import 'theme.dart';

/// Put your logo at assets/images/logo.png - falls back to an icon until then.
class AppLogo extends StatelessWidget {
  final double height;
  const AppLogo({super.key, this.height = 90});

  @override
  Widget build(BuildContext context) => Image.asset(
        'assets/images/logo.png',
        height: height,
        errorBuilder: (_, __, ___) => Icon(Icons.home_repair_service_rounded,
            size: height, color: AppColors.primary),
      );
}

class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  const PrimaryButton(this.label, {super.key, this.onPressed});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          onPressed: onPressed,
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: Text(label,
              style:
                  const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
        ),
      );
}

class SecondaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final Widget? icon;
  const SecondaryButton(this.label, {super.key, this.onPressed, this.icon});

  @override
  Widget build(BuildContext context) => SizedBox(
        width: double.infinity,
        height: 46,
        child: OutlinedButton(
          onPressed: onPressed,
          style: OutlinedButton.styleFrom(
            backgroundColor: AppColors.field,
            foregroundColor: AppColors.navy,
            side: const BorderSide(color: AppColors.primary),
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[icon!, const SizedBox(width: 8)],
            Text(label,
                style:
                    const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
          ]),
        ),
      );
}

class AppField extends StatelessWidget {
  final String label, hint;
  final TextEditingController controller;
  final bool obscure;
  final String? error;
  final TextInputType? keyboardType;
  const AppField({
    super.key,
    required this.label,
    required this.hint,
    required this.controller,
    this.obscure = false,
    this.error,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: error == null
          ? BorderSide.none
          : const BorderSide(color: AppColors.error),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label,
            style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
                fontSize: 15)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscure,
          keyboardType: keyboardType,
          style: const TextStyle(fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: AppColors.hint, fontSize: 13),
            filled: true,
            fillColor: error == null ? AppColors.field : AppColors.errorBg,
            isDense: true,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            border: border,
            enabledBorder: border,
            focusedBorder: border,
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(error!,
                style: const TextStyle(color: AppColors.error, fontSize: 12)),
          ),
      ]),
    );
  }
}

class StepDots extends StatelessWidget {
  final int current, total;
  const StepDots(this.current, {super.key, this.total = 3});

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < total; i++) {
      if (i > 0) {
        items.add(Container(width: 10, height: 1.5, color: AppColors.dotOff));
      }
      items.add(Container(
        width: 14,
        height: 14,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: i == current ? AppColors.navy : AppColors.dotOff,
        ),
      ));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: items);
  }
}

class AuthScaffold extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget bottom;
  const AuthScaffold(
      {super.key,
      required this.title,
      required this.body,
      required this.bottom});

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(children: [
              const SizedBox(height: 24),
              const AppLogo(),
              const SizedBox(height: 10),
              Text(title,
                  style: const TextStyle(
                      color: AppColors.navy,
                      fontWeight: FontWeight.w700,
                      fontSize: 16)),
              const SizedBox(height: 28),
              Expanded(child: SingleChildScrollView(child: body)),
              bottom,
              const SizedBox(height: 16),
            ]),
          ),
        ),
      );
}

void showMsg(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

bool isValidEmail(String v) =>
    RegExp(r'^[\w.+-]+@[\w-]+(\.[\w-]+)+$').hasMatch(v.trim());
