import 'package:flutter/material.dart';

import '../../../theme.dart';
import '../assistant_models.dart';

/// White card announcing the generated technical report.
/// Figma: 20pt radius, #ECEEEE border, 17pt padding, 16pt gap.
class ReportCard extends StatelessWidget {
  final ReportItem report;
  final VoidCallback onOpen;
  const ReportCard({super.key, required this.report, required this.onOpen});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFECEEEE)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D000000),
            blurRadius: 1,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFFDBE4E5),
                    borderRadius: BorderRadius.all(Radius.circular(12)),
                  ),
                  child: SizedBox(
                    width: 48,
                    height: 48,
                    child: Icon(
                      Icons.picture_as_pdf_outlined,
                      size: 20,
                      color: Color(0xFF0B4F57),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              report.title,
                              style: const TextStyle(
                                fontSize: 16,
                                height: 24 / 16,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF191C1C),
                              ),
                            ),
                          ),
                          const _ReadyBadge(),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${report.fileName} • ${report.fileSize}',
                        textDirection: TextDirection.ltr,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 16 / 12,
                          color: Color(0xFF3F4849),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 44,
              child: FilledButton(
                onPressed: onOpen,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'عرض التفاصيل',
                  style: TextStyle(fontSize: 14, height: 20 / 14),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReadyBadge extends StatelessWidget {
  const _ReadyBadge();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xFFDCFCE7),
          borderRadius: BorderRadius.all(Radius.circular(9999)),
        ),
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          child: Text(
            'جاهز',
            style: TextStyle(fontSize: 11, height: 16 / 11, color: Color(0xFF14532D)),
          ),
        ),
      );
}
