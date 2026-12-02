import 'package:flutter/material.dart';

import '../../theme.dart';
import '../../widgets.dart';
import 'nearest_technicians_sheet.dart';
import 'report_sent_dialog.dart';
import 'technician.dart';

/// Opens the technician picker, then the success dialog once the report
/// has been sent. Shared by the chat and the report details screen.
Future<void> startTechnicianRequest(BuildContext context) async {
  final picked = await showModalBottomSheet<Technician>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: AppColors.sheetScrim,
    builder: (_) => const NearestTechniciansSheet(),
  );
  if (picked == null || !context.mounted) return;

  final goToChat = await showReportSentDialog(context, technician: picked);
  if (goToChat == true && context.mounted) {
    showMsg(context, 'قريباً: محادثة الفني');
  }
}
