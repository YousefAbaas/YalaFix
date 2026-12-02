import 'package:flutter/material.dart';

import '../../theme.dart';
import 'tech_avatar.dart';
import 'technician.dart';

/// Success dialog after sending the report. Resolves to `true` when the
/// user taps "انتقل للمحادثة".
Future<bool?> showReportSentDialog(
  BuildContext context, {
  required Technician technician,
  String reportId = 'TR-2048',
}) {
  return showDialog<bool>(
    context: context,
    barrierColor: AppColors.sheetScrim,
    builder: (_) =>
        _ReportSentDialog(technician: technician, reportId: reportId),
  );
}

class _ReportSentDialog extends StatelessWidget {
  final Technician technician;
  final String reportId;
  const _ReportSentDialog({required this.technician, required this.reportId});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      insetPadding: const EdgeInsets.symmetric(horizontal: 24),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Center(child: _SuccessMark()),
            const SizedBox(height: 14),
            const Text(
              'تم إرسال التقرير بنجاح',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'وصل التقرير إلى الفني المختص، ويمكنك الآن المتابعة معه مباشرة في المحادثة.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                height: 1.5,
                color: AppColors.slate600,
              ),
            ),
            const SizedBox(height: 16),
            _TechnicianSummary(technician: technician, reportId: reportId),
            const SizedBox(height: 16),
            SizedBox(
              height: 46,
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).pop(true),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.chat_outlined, size: 18),
                label: const Text(
                  'انتقل للمحادثة',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SuccessMark extends StatelessWidget {
  const _SuccessMark();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.successBg,
      shape: BoxShape.circle,
    ),
    child: SizedBox(
      width: 68,
      height: 68,
      child: Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0xFF166534),
            shape: BoxShape.circle,
          ),
          child: SizedBox(
            width: 30,
            height: 30,
            child: Icon(Icons.check, size: 18, color: Colors.white),
          ),
        ),
      ),
    ),
  );
}

class _TechnicianSummary extends StatelessWidget {
  final Technician technician;
  final String reportId;
  const _TechnicianSummary({required this.technician, required this.reportId});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFF4F6F8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE5E7EB)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const TechAvatar(size: 48),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          technician.name,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                      ),
                      const _SentBadge(),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'التقرير #$reportId • الوصول خلال ${technician.etaMinutes} دقيقة',
                    style: const TextStyle(
                      fontSize: 12.5,
                      color: AppColors.slate600,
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

class _SentBadge extends StatelessWidget {
  const _SentBadge();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.safePill,
      borderRadius: BorderRadius.all(Radius.circular(10)),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Text(
        'تم الإرسال',
        style: TextStyle(fontSize: 12.5, color: Color(0xFF166534)),
      ),
    ),
  );
}
