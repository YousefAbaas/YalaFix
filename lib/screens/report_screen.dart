import 'dart:async';

import 'package:flutter/material.dart';

import '../animations.dart';
import '../data.dart';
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
    _timer = Timer(const Duration(milliseconds: 1600), () {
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
      builder: (_) => const _SuggestedSheet(),
    );
    if (tech == null || !mounted) return;
    final go = await showAppDialog<bool>(
      context,
      (c) => ResultDialog(
        title: 'تم إرسال التقرير بنجاح',
        subtitle: 'وصل التقرير إلى الفني المختص، ويمكنك الآن المتابعة معه مباشرة في المحادثة.',
        body: _SentCard(tech: tech),
        primaryLabel: 'الانتقال للمحادثة',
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
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            const AppTopBar('تفاصيل التقرير الفني'),
            Expanded(
              child: AnimatedSwitcher(
                duration: reduceMotion(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 300),
                child: _loading ? const _Skeleton() : const _Content(),
              ),
            ),
            if (!_loading)
              FadeSlideIn(
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
                  color: Colors.white,
                  child: PrimaryButton('طلب فني', onPressed: _requestTech),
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
      physics: const NeverScrollableScrollPhysics(),
      padding: const EdgeInsets.all(14),
      children: const [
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
      const SizedBox(width: 8),
      Text(
        t,
        style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14),
      ),
    ],
  );

  Widget _bullet(String t) => Padding(
    padding: const EdgeInsets.only(top: 6),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.only(top: 7, left: 8),
          child: Icon(Icons.circle, size: 5, color: AppColors.hint),
        ),
        Expanded(
          child: Text(t, style: const TextStyle(fontSize: 12.5, height: 1.55)),
        ),
      ],
    ),
  );

  Widget _step(int n, String t) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 20,
          height: 20,
          alignment: Alignment.center,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.warnBg,
          ),
          child: Text(
            '$n',
            style: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w800,
              color: AppColors.warn,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(t, style: const TextStyle(fontSize: 12.5, height: 1.55)),
        ),
      ],
    ),
  );

  Widget _kv(String k, String v) => Padding(
    padding: const EdgeInsets.only(top: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$k: ',
          style: const TextStyle(
            fontWeight: FontWeight.w700,
            fontSize: 12.5,
            color: AppColors.navy,
          ),
        ),
        Expanded(
          child: Text(v, style: const TextStyle(fontSize: 12.5, height: 1.5)),
        ),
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
                const Icon(Icons.description_outlined, color: AppColors.navy),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'تقرير فحص تسريب مياه',
                    style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            const Pill(
              'تقييم الخطورة: معقد - يتطلب فنياً مختصاً',
              icon: Icons.warning_amber_rounded,
              fg: AppColors.warn,
              bg: AppColors.warnBg,
            ),
            const SizedBox(height: 12),
            const Text(
              'وصف البلاغ',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 12.5),
            ),
            const SizedBox(height: 4),
            const Text(
              'تقطيط مستمر من الحنفية مع تسريب قوي ظاهر من داخل الجدار.',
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
            _title(Icons.search_rounded, 'التشخيص الفني المبدئي'),
            _bullet(
              'احتمال وجود شرخ أو تآكل في وصلة الماسورة الداخلية المغذية للحنفية خلف الجدار.',
            ),
            _bullet(
              'استمرار تسرب المياه تحت الضغط يؤدي إلى تشبّع الجدار بالرطوبة وظهور البقع تدريجياً.',
            ),
          ],
        ),
      ),
      InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _title(
              Icons.health_and_safety_outlined,
              'توصيات السلامة والخطوات الوقائية',
            ),
            _step(
              1,
              'إغلاق المحبس الرئيسي فوراً لوقف تدفق المياه داخل الجدران.',
            ),
            _step(
              2,
              'تجنب تشغيل الكهرباء أو لمس القواطع والمقابس المجاورة للمكان الرطب.',
            ),
            _step(
              3,
              'التقاط صورة واضحة للتسريب لإرفاقها مباشرة في التقرير للفني المختص.',
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppColors.warnBg,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Text(
                'تنبيه: محاولة كسر السيراميك أو فك المواسير الداخلية دون معدات خاصة قد تفاقم الضرر.',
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
            _title(Icons.build_circle_outlined, 'متطلبات التنفيذ والتخصص'),
            _kv('التخصص المطلوب', 'سباك كشف تسريبات'),
            _kv('المدة التقديرية', '45 - 60 دقيقة'),
            _kv(
              'المعدات المتوقعة',
              'جهاز كشف حراري، قاطع سيراميك دقيق، وصلات نحاسية بديلة.',
            ),
          ],
        ),
      ),
    ];
    return ListView(
      key: const ValueKey('content'),
      padding: const EdgeInsets.all(14),
      children: [
        for (var i = 0; i < cards.length; i++)
          FadeSlideIn(
            index: i,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 12),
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
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: AppColors.field,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Row(
      children: [
        TechAvatar(size: 44),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                tech.name,
                style: const TextStyle(
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'التقرير TR-2048 • الوصول خلال 15 دقيقة',
                style: const TextStyle(fontSize: 11.5, color: AppColors.hint),
              ),
            ],
          ),
        ),
        const Pill(
          'تم الإرسال',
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
  // Plumber first: "الأنسب" for a water-leak report.
  final _techs = [kTechnicians[1], kTechnicians[1], kTechnicians[1]];
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.82,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, controller) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.dotOff,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          'أقرب الفنيين المقترحين',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'اختار الذكاء الاصطناعي هؤلاء بناءً على تخصص السباكة وقرب الموقع.',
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
                    icon: const Icon(Icons.close_rounded),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.field,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.attach_file_rounded,
                      size: 18,
                      color: AppColors.primary,
                    ),
                    SizedBox(width: 8),
                    Text(
                      'سيتم إرفاق التقرير الفني تلقائياً',
                      style: TextStyle(fontSize: 12.5),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                controller: controller,
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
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
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 14),
              child: SafeArea(
                top: false,
                child: PrimaryButton(
                  'إرسال التقرير إلى ${_techs[_selected].name}',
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
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFFF3F6FF) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? AppColors.primary : AppColors.line,
          width: selected ? 1.6 : 1,
        ),
      ),
      child: Row(
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 220),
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
                ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      tech.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 6),
                    if (best)
                      const Pill(
                        'الأنسب',
                        fg: AppColors.success,
                        bg: AppColors.okBg,
                        fontSize: 10.5,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  tech.specialty,
                  style: const TextStyle(fontSize: 12, color: AppColors.hint),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      size: 15,
                      color: AppColors.orange,
                    ),
                    Text(
                      ' ${tech.rating} (${tech.reviews})  •  ',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                    const Icon(
                      Icons.near_me_outlined,
                      size: 13,
                      color: AppColors.hint,
                    ),
                    Text(
                      ' ${tech.km} كم  •  15 د',
                      style: const TextStyle(fontSize: 11.5),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const TechAvatar(size: 46),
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
      margin: const EdgeInsets.symmetric(horizontal: 24),
      padding: const EdgeInsets.fromLTRB(18, 22, 18, 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SuccessBadge(),
          const SizedBox(height: 12),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 19),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12.5,
              color: AppColors.hint,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 14),
          body,
          const SizedBox(height: 16),
          PrimaryButton(primaryLabel, icon: primaryIcon, onPressed: onPrimary),
          if (secondaryLabel != null) ...[
            const SizedBox(height: 8),
            SecondaryButton(secondaryLabel!, onPressed: onSecondary),
          ],
        ],
      ),
    ),
  );
}
