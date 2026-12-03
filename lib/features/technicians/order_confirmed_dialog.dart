import 'package:flutter/material.dart';

import '../../motion/animated_check.dart';
import '../../motion/dialog_transition.dart';
import '../../motion/fade_slide_in.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';
import 'technician_models.dart';

/// Resolves to `true` for "حسناً", `false` for "تتبع حالة الطلب" and `null`
/// when dismissed.
Future<bool?> showOrderConfirmedDialog(
  BuildContext context, {
  required TechnicianProfile technician,
  String orderId = '4568',
  int etaMinutes = 25,
}) {
  return showAppDialog<bool>(
    context: context,
    builder: (_) => _OrderConfirmedDialog(
        technician: technician, orderId: orderId, etaMinutes: etaMinutes),
  );
}

class _OrderConfirmedDialog extends StatelessWidget {
  final TechnicianProfile technician;
  final String orderId;
  final int etaMinutes;
  const _OrderConfirmedDialog(
      {required this.technician,
      required this.orderId,
      required this.etaMinutes});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(
              child: AnimatedCheck(
                  size: 72,
                  halo: Color(0xFFBBF7D0),
                  disc: Color(0xFF166534)),
            ),
            const SizedBox(height: 14),
            const FadeSlideIn(
              delay: Duration(milliseconds: 200),
              child: Text('تم تأكيد طلبك بنجاح',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink)),
            ),
            const SizedBox(height: 6),
            const FadeSlideIn(
              delay: Duration(milliseconds: 260),
              child: Text('سيصلك الفني خلال الوقت المتوقع، وسنخبرك عند تحرّكه.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 14, height: 1.5, color: AppColors.slate600)),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 320),
              child: _Summary(
                  name: technician.name,
                  orderId: orderId,
                  etaMinutes: etaMinutes),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 380),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Pressable(
                    child: SizedBox(
                      height: 46,
                      child: FilledButton(
                        onPressed: () => Navigator.of(context).pop(true),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('حسناً',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Pressable(
                    child: SizedBox(
                      height: 46,
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(false),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.navy,
                          side: const BorderSide(color: Color(0xFFD9DDE8)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
                        ),
                        child: const Text('تتبع حالة الطلب',
                            style: TextStyle(
                                fontSize: 16, fontWeight: FontWeight.w700)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final String name, orderId;
  final int etaMinutes;
  const _Summary(
      {required this.name, required this.orderId, required this.etaMinutes});

  @override
  Widget build(BuildContext context) {
    Widget row(String label, Widget value) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            children: [
              Text(label,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.slate600)),
              const Spacer(),
              value,
            ],
          ),
        );
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF3F3FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFD9DDE8)),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        child: Column(
          children: [
            row(
                'الفني المعيّن',
                Text(name,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink))),
            row(
                'رقم الطلب',
                Text('#$orderId',
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: AppColors.navy))),
            row(
                'الوصول المتوقع',
                Text('خلال $etaMinutes دقيقة',
                    style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFF15803D)))),
          ],
        ),
      ),
    );
  }
}
