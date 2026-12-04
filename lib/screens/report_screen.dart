import 'dart:async';

import 'package:flutter/material.dart';

import '../animations.dart';
import '../data/data.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'tech_chat_screen.dart';

/// Technical report (loads with a skeleton, then reveals the cards).
class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});
  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const reportId = 'TR-2048';
  bool _loading = true;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    // TODO: replace with the real report-generation request.
    _timer = Timer(Duration(milliseconds: 1600), () {
      if (mounted) setState(() => _loading = false);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _requestTech() async {
    final tech = await showModalBottomSheet<Technician>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _SuggestedSheet(),
    );
    if (tech == null || !mounted) return;
    final go = await showAppDialog<bool>(
      context,
      (c) => ResultDialog(
        title: context.l10n.reportSentTitle,
        subtitle: context.l10n.reportSentBody,
        body: _SentCard(tech: tech),
        primaryLabel: context.l10n.goToChat,
        primaryIcon: Icons.chat_bubble_outline_rounded,
        onPrimary: () => Navigator.of(c).pop(true),
      ),
    );
    if (go == true && mounted) {
      Navigator.of(context)
          .push(appRoute(TechChatScreen(tech: tech, reportId: reportId)));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(context.l10n.reportDetailsTitle),
            Expanded(
              child: AnimatedSwitcher(
                duration: reduceMotion(context)
                    ? Duration.zero
                    : Duration(milliseconds: 300),
                child: _loading ? _Skeleton() : _Content(),
              ),
            ),
            if (!_loading)
              FadeSlideIn(
                child: Container(
                  padding: EdgeInsetsDirectional.fromSTEB(16, 10, 16, 14),
                  color: Colors.white,
                  child: PrimaryButton(
                    context.l10n.requestTechnician,
                    onPressed: _requestTech,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton();

  @override
  Widget build(BuildContext context) => Shimmer(
    child: ListView(
      physics: NeverScrollableScrollPhysics(),
      padding: EdgeInsets.all(14),
      children: [
        SkeletonBox(height: 90, radius: 12),
        SizedBox(height: 12),
        SkeletonBox(height: 130, radius: 12),
        SizedBox(height: 12),
        SkeletonBox(height: 170, radius: 12),
        SizedBox(height: 12),
        SkeletonBox(height: 110, radius: 12),
      ],
    ),
  );
}

class _Content extends StatelessWidget {
  const _Content();

  Widget _title(IconData icon, String t) => Row(
    children: [
      Icon(icon, size: 18, color: AppColors.primary),
      SizedBox(width: 8),
      Text(t, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
    ],
  );

  Widget _bullet(String t) => Padding(
    padding: EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsetsDirectional.only(top: 7, end: 8),
          child: Icon(Icons.circle, size: 5, color: AppColors.hint),
        ),
        Expanded(
          child: Text(t, style: TextStyle(fontSize: 12.5, height: 1.55)),
        ),
      ],
    ),
  );

  Widget _step(int n, String t) => Padding(
    padding: EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.warnBg,
          ),
          child: Text(
            '$n',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.warn,
            ),
          ),
        ),
        SizedBox(width: 8),
        Expanded(
          child: Text(t, style: TextStyle(fontSize: 12.5, height: 1.55)),
        ),
      ],
    ),
  );

  Widget _kv(String k, String v) => Padding(
    padding: EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$k: ',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
            color: AppColors.navy,
          ),
        ),
        Expanded(child: Text(v, style: TextStyle(fontSize: 12.5, height: 1.5))),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final cards = <Widget>[
      InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.description_outlined, color: AppColors.navy),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    context.l10n.reportLeakTitle,
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
              ],
            ),
            SizedBox(height: 10),
            Pill(
              context.l10n.severityLabel(context.l10n.severityComplex),
              icon: Icons.warning_amber_rounded,
              fg: AppColors.warn,
              bg: AppColors.warnBg,
            ),
            SizedBox(height: 12),
            Text(
              context.l10n.reportDescriptionLabel,
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
            ),
            SizedBox(height: 4),
            Text(
              context.l10n.reportDescriptionText,
              style: TextStyle(
                fontSize: 12.5,
                height: 1.55,
                color: AppColors.hint,
              ),
            ),
          ],
        ),
      ),
      InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title(Icons.search_rounded, context.l10n.reportDiagnosisTitle),
            _bullet(context.l10n.reportDiagnosisPoint1),
            _bullet(context.l10n.reportDiagnosisPoint2),
          ],
        ),
      ),
      InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title(Icons.health_and_safety_outlined, context.l10n.safetyTitle),
            _step(1, context.l10n.safetyStep1),
            _step(2, context.l10n.safetyStep2),
            _step(3, context.l10n.safetyStep3),
            SizedBox(height: 10),
            Container(
              padding: EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warnBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                context.l10n.reportSafetyNote,
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.warn,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ),
      ),
      InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title(Icons.build_circle_outlined, context.l10n.requirementsTitle),
            _kv(
              context.l10n.requiredSpecialty,
              context.l10n.specialtyLeakPlumber,
            ),
            _kv(context.l10n.estimatedDuration, context.l10n.durationRange),
            _kv(context.l10n.expectedEquipment, context.l10n.equipmentList),
          ],
        ),
      ),
    ];
    return ListView(
      key: ValueKey('content'),
      padding: EdgeInsets.all(14),
      children: [
        for (var i = 0; i < cards.length; i++)
          FadeSlideIn(
            index: i,
            child: Padding(
              padding: EdgeInsets.only(bottom: 12),
              child: cards[i],
            ),
          ),
      ],
    );
  }
}

class _SentCard extends StatelessWidget {
  final Technician tech;
  const _SentCard({required this.tech});

  @override
  Widget build(BuildContext context) => Container(
    padding: EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.field,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        TechAvatar(size: 44),
        SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tech.name,
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
              ),
              SizedBox(height: 2),
              Text(
                context.l10n.reportSentSummary(
                  'TR-2048',
                  context.l10n.etaWithinMinutes(15),
                ),
                style: TextStyle(fontSize: 11.5, color: AppColors.hint),
              ),
            ],
          ),
        ),
        Pill(
          context.l10n.sentLabel,
          fg: AppColors.success,
          bg: AppColors.okBg,
          fontSize: 11,
        ),
      ],
    ),
  );
}

/// Modal bottom sheet: pick the technician who receives the report.
class _SuggestedSheet extends StatefulWidget {
  const _SuggestedSheet();
  @override
  State<_SuggestedSheet> createState() => _SuggestedSheetState();
}

class _SuggestedSheetState extends State<_SuggestedSheet> {
  // Plumber first: the best match for a water-leak report.
  late final _techs = () {
    final t = SampleData(context.l10n).bestLeakPlumber;
    return [t, t, t];
  }();
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          children: [
            SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.dotOff,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16, 10, 16, 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          context.l10n.suggestedTechsTitle,
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          context.l10n.suggestedTechsSubtitle,
                          style: TextStyle(
                            fontSize: 12.5,
                            color: AppColors.hint,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.field,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.attach_file_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      context.l10n.reportAttachedAuto,
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: controller,
                padding: EdgeInsetsDirectional.fromSTEB(16, 8, 16, 8),
                itemCount: _techs.length,
                itemBuilder: (_, i) => FadeSlideIn(
                  index: i,
                  dy: 10,
                  child: _TechOption(
                    tech: _techs[i],
                    best: i == 0,
                    selected: _selected == i,
                    onTap: () => setState(() => _selected = i),
                  ),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsetsDirectional.fromSTEB(16, 4, 16, 14),
              child: SafeArea(
                top: false,
                child: PrimaryButton(
                  context.l10n.sendReportTo(_techs[_selected].name),
                  icon: Icons.send_rounded,
                  onPressed: () => Navigator.of(context).pop(_techs[_selected]),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TechOption extends StatelessWidget {
  final Technician tech;
  final bool best, selected;
  final VoidCallback onTap;
  const _TechOption({
    required this.tech,
    required this.best,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: AnimatedContainer(
      duration: Duration(milliseconds: 220),
      curve: Curves.easeOut,
      margin: EdgeInsets.only(bottom: 10),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: selected ? Color(0xFFF3F6FF) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.line,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: Duration(milliseconds: 220),
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: selected ? AppColors.primary : Colors.white,
              border: Border.all(
                color: selected ? AppColors.primary : AppColors.dotOff,
                width: 1.5,
              ),
            ),
            child: selected
                ? Icon(Icons.check_rounded, size: 15, color: Colors.white)
                : null,
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      tech.name,
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    SizedBox(width: 6),
                    if (best)
                      Pill(
                        context.l10n.bestMatch,
                        fg: AppColors.success,
                        bg: AppColors.okBg,
                        fontSize: 10.5,
                      ),
                  ],
                ),
                SizedBox(height: 2),
                Text(
                  tech.specialty,
                  style: TextStyle(fontSize: 12, color: AppColors.hint),
                ),
                SizedBox(height: 6),
                Row(
                  children: [
                    Icon(Icons.star_rounded, size: 15, color: AppColors.orange),
                    Text(
                      ' ${tech.rating} (${tech.reviews})  •  ',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    Icon(
                      Icons.near_me_outlined,
                      size: 13,
                      color: AppColors.hint,
                    ),
                    Text(
                      context.l10n.distanceAndEta(tech.km, 15),
                      style: TextStyle(fontSize: 11.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
          TechAvatar(size: 46),
        ],
      ),
    ),
  );
}

/// Shared success/confirmation dialog.
class ResultDialog extends StatelessWidget {
  final String title, subtitle, primaryLabel;
  final Widget body;
  final IconData? primaryIcon;
  final VoidCallback onPrimary;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  const ResultDialog({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.primaryLabel,
    required this.onPrimary,
    this.primaryIcon,
    this.secondaryLabel,
    this.onSecondary,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: Container(
      margin: EdgeInsets.symmetric(horizontal: 24),
      padding: EdgeInsetsDirectional.fromSTEB(18, 22, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SuccessBadge(),
          SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
          ),
          SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12.5,
              color: AppColors.hint,
              height: 1.5,
            ),
          ),
          SizedBox(height: 14),
          body,
          SizedBox(height: 16),
          PrimaryButton(primaryLabel, icon: primaryIcon, onPressed: onPrimary),
          if (secondaryLabel != null) ...[
            SizedBox(height: 8),
            SecondaryButton(secondaryLabel!, onPressed: onSecondary),
          ],
        ],
      ),
    ),
  );
}
