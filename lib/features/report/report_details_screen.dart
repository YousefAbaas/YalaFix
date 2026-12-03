import 'package:flutter/material.dart';

import '../../motion/fade_slide_in.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';
import 'technician_request_flow.dart';

/// "تفاصيل التقرير الفني" — read-only summary of the generated report.
class ReportDetailsScreen extends StatelessWidget {
  const ReportDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chatBg,
      body: SafeArea(
        child: Column(
          children: [
            const _TopBar(title: 'تفاصيل التقرير الفني'),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(13, 6, 13, 12),
                children: const [
                  Staggered(index: 0, child: _SummaryCard()),
                  SizedBox(height: 12),
                  Staggered(index: 1, child: _DiagnosisCard()),
                  SizedBox(height: 12),
                  Staggered(index: 2, child: _SafetyCard()),
                  SizedBox(height: 12),
                  Staggered(index: 3, child: _RequirementsCard()),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(23, 4, 23, 16),
              child: FadeSlideIn(
                delay: const Duration(milliseconds: 320),
                child: Pressable(
                  child: SizedBox(
                width: double.infinity,
                height: 50,
                child: FilledButton(
                  onPressed: () => startTechnicianRequest(context),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'طلب فني',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                  ),
                ),
              ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  final String title;
  const _TopBar({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: AppColors.ink,
              ),
            ),
          ),
          IconButton(
            tooltip: 'رجوع',
            onPressed: () => Navigator.of(context).maybePop(),
            // Arrow points left like the design, regardless of text direction.
            icon: const Icon(
              Icons.arrow_back,
              color: AppColors.slate600,
              textDirection: TextDirection.ltr,
            ),
          ),
        ],
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget child;
  const _Card({required this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      border: Border.all(color: const Color(0xFFE8EAF0)),
      boxShadow: const [
        BoxShadow(
          color: Color(0x0F000000),
          blurRadius: 8,
          offset: Offset(0, 2),
        ),
      ],
    ),
    child: Padding(padding: const EdgeInsets.all(16), child: child),
  );
}

class _SectionTitle extends StatelessWidget {
  final String text;
  final IconData icon;
  final Color iconColor;
  const _SectionTitle(this.text, this.icon, this.iconColor);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 20, color: iconColor),
      const SizedBox(width: 8),
      Expanded(
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w800,
            color: AppColors.ink,
          ),
        ),
      ),
    ],
  );
}

class _SandNotice extends StatelessWidget {
  final String text;
  final bool compact;
  const _SandNotice(this.text, {this.compact = false});

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppColors.sand,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Padding(
      padding: EdgeInsets.symmetric(horizontal: 14, vertical: compact ? 7 : 10),
      child: Row(
        children: [
          const Icon(
            Icons.warning_amber_rounded,
            size: 18,
            color: Color(0xFF78350F),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13.5,
                height: 1.5,
                color: AppColors.sandText,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.slate200,
                  borderRadius: BorderRadius.all(Radius.circular(12)),
                ),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Icon(
                    Icons.picture_as_pdf_outlined,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Text(
                  'تقرير فحص تسريب مياه',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: AppColors.ink,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const _SandNotice(
            'تقييم الخطورة: معقد - يتطلب فنياً مختصاً',
            compact: true,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Divider(height: 1, color: Color(0xFFECEEEE)),
          ),
          const Text(
            'وصف البلاغ',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'تنقيط مستمر من الحنفية مع وجود تسريب قوي ظاهر من داخل الجدار.',
            style: TextStyle(
              fontSize: 15,
              height: 1.6,
              color: AppColors.slate600,
            ),
          ),
        ],
      ),
    );
  }
}

class _DiagnosisCard extends StatelessWidget {
  const _DiagnosisCard();

  static const _points = [
    'احتمال وجود شرخ أو تآكل في وصلة الماسورة الداخلية المغذية للحنفية خلف الجدار.',
    'استمرار تدفق المياه تحت الضغط يؤدي إلى تشبّع الجدار بالرطوبة واحتمال تضرر العزل.',
  ];

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionTitle(
            'التشخيص الفني المبدئي',
            Icons.biotech_outlined,
            AppColors.primary,
          ),
          const SizedBox(height: 12),
          for (final p in _points)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 10),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                      ),
                      child: SizedBox(width: 6, height: 6),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p,
                      style: const TextStyle(
                        fontSize: 15,
                        height: 1.6,
                        color: AppColors.slate600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SafetyCard extends StatelessWidget {
  const _SafetyCard();

  static const _steps = [
    ('إغلاق المحبس الرئيسي للمنزل', 'فوراً لوقف تغلغل المياه داخل الجدران.'),
    ('تجنب تشغيل الكهرباء', 'أو لمس القواطع والمقابس المجاورة للمكان الرطب.'),
    ('التقاط صورة واضحة للتسريب', 'لإرفاقها مباشرة في ملف الفني المختص.'),
  ];

  @override
  Widget build(BuildContext context) {
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _SectionTitle(
            'توصيات السلامة والخطوات الوقائية',
            Icons.health_and_safety_outlined,
            AppColors.amber,
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < _steps.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  DecoratedBox(
                    decoration: const BoxDecoration(
                      color: AppColors.sand,
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: Center(
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF78350F),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _steps[i].$1,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink,
                          ),
                        ),
                        Text(
                          _steps[i].$2,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: AppColors.slate600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          const _SandNotice(
            'تنبيه: محاولة كسر السيراميك أو فك المواسير الداخلية دون معدات خاصة قد تفاقم الضرر وتسبب التماساً كهربائياً.',
          ),
        ],
      ),
    );
  }
}

class _RequirementsCard extends StatelessWidget {
  const _RequirementsCard();

  @override
  Widget build(BuildContext context) {
    return const _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionTitle(
            'متطلبات التنفيذ والتخصص',
            Icons.engineering_outlined,
            AppColors.primary,
          ),
          SizedBox(height: 12),
          _KeyValue('التخصص المطلوب', 'سباك كشف تسربات'),
          _Rule(),
          _KeyValue('المدة التقديرية', '45 – 60 دقيقة'),
          _Rule(),
          Text(
            'المعدات المتوقعة',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.slate600,
            ),
          ),
          SizedBox(height: 4),
          Text(
            'جهاز كشف التسرب الحراري، قاطع سيراميك دقيق، وصلات نحاسية بديلة.',
            style: TextStyle(fontSize: 16, height: 1.6, color: AppColors.ink),
          ),
        ],
      ),
    );
  }
}

class _Rule extends StatelessWidget {
  const _Rule();

  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.symmetric(vertical: 10),
    child: Divider(height: 1, color: Color(0xFFECEEEE)),
  );
}

class _KeyValue extends StatelessWidget {
  final String label, value;
  const _KeyValue(this.label, this.value);

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Text(
        label,
        style: const TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: AppColors.slate600,
        ),
      ),
      const Spacer(),
      Text(
        value,
        style: const TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.w800,
          color: AppColors.ink,
        ),
      ),
    ],
  );
}
