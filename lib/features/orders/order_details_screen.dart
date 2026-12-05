import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../motion/fade_slide_in.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';
import '../../widgets.dart';
import '../messaging/technician_chat_screen.dart';
import 'order_models.dart';

// Palette of the order-details frames (Figma).
const _bg = Color(0xFFF4F3FA);
const _ink = Color(0xFF1A1B20);
const _grey = Color(0xFF444651);
const _deepBlue = Color(0xFF1B3B82);
const _paleBlue = Color(0xFFDCE6F2);
const _hairline = Color(0x4DC4C6D2); // #C4C6D2 @ 30%

/// Details screens use Cairo for almost all text.
TextStyle _cairo(double size, FontWeight weight, Color color, double line) =>
    GoogleFonts.cairo(
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: line / size,
    );

enum _Step { done, current, upcoming }

/// Order details. Layout and values for "قيد التنفيذ" and "بانتظار موافقتك"
/// come straight from Figma; other states reuse the shared header, tracker and
/// summary card (their dedicated sections were not read from the design yet).
class OrderDetailsScreen extends StatelessWidget {
  final OrderSummary order;
  const OrderDetailsScreen({super.key, required this.order});

  /// "طلب  #4567 -السخان معطل" -> "طلب #4567 - السخان معطل".
  String get _title => order.title
      .trim()
      .replaceAll(RegExp(r'\s+'), ' ')
      .replaceFirst(RegExp(r' ?- ?'), ' - ');

  List<_Step> get _tracker => switch (order.status) {
        OrderStatus.inProgress ||
        OrderStatus.awaitingApproval =>
          [_Step.done, _Step.done, _Step.current, _Step.upcoming],
        OrderStatus.diagnosing => [
            _Step.done,
            _Step.current,
            _Step.upcoming,
            _Step.upcoming
          ],
        OrderStatus.done => [_Step.done, _Step.done, _Step.done, _Step.done],
        OrderStatus.cancelled ||
        OrderStatus.dispute =>
          [_Step.upcoming, _Step.upcoming, _Step.upcoming, _Step.upcoming],
      };

  @override
  Widget build(BuildContext context) {
    final status = order.status;
    final body = <Widget>[
      _Tracker(steps: _tracker),
      _SummaryCard(title: _title, order: order),
      if (status == OrderStatus.inProgress) ...[
        const _ExecutionCard(),
        _TechnicianCard(
          onCall: () => showMsg(context, 'قريباً: الاتصال بالفني'),
        ),
        _PrimaryAction(
          label: 'التواصل مع الفني',
          icon: Icons.chat_outlined,
          onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) =>
                  const TechnicianChatScreen(technicianName: 'م. خالد العتيبي'))),
        ),
      ],
      if (status == OrderStatus.awaitingApproval) ...[
        const _FindingsCard(),
        _CostCard(
          onApprove: () => Navigator.of(context).pushReplacement(
            MaterialPageRoute<void>(
              builder: (_) => OrderDetailsScreen(
                order: OrderSummary(order.title, order.date, OrderStatus.inProgress),
              ),
            ),
          ),
          onReject: () => showMsg(context, 'قريباً: رفض العرض'),
        ),
      ],
    ];

    return Scaffold(
      backgroundColor: _bg,
      body: Column(
        children: [
          _Header(onBack: () => Navigator.of(context).maybePop()),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
              itemCount: body.length,
              separatorBuilder: (_, __) => const SizedBox(height: 16),
              itemBuilder: (_, i) => Staggered(index: i, child: body[i]),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onBack;
  const _Header({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(bottom: BorderSide(color: Color(0x66C4C6D2))),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 13),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _RoundButton(
                icon: Icons.arrow_forward_rounded,
                label: 'الرجوع إلى الطلبات',
                onTap: onBack,
              ),
              Text('تفاصيل الطلب', style: _cairo(20, FontWeight.w700, _ink, 28)),
              _RoundButton(
                icon: Icons.headset_mic_outlined,
                label: 'المساعدة',
                onTap: () => showMsg(context, 'قريباً: المساعدة'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _RoundButton(
      {required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: Pressable(
          child: Material(
            color: AppColors.actionSubtle,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: onTap,
              child: SizedBox(
                width: 40,
                height: 40,
                child: Icon(icon,
                    size: 18,
                    color: _deepBlue,
                    textDirection: TextDirection.ltr),
              ),
            ),
          ),
        ),
      );
}

/// موافقة الفني -> التشخيص -> المعالجة -> الفاتورة (first item on the start side).
class _Tracker extends StatelessWidget {
  final List<_Step> steps;
  const _Tracker({required this.steps});

  static const _labels = ['موافقة الفني', 'التشخيص', 'المعالجة', 'الفاتورة'];

  Color _color(_Step s) => switch (s) {
        _Step.done => const Color(0xFF16A34A),
        _Step.current => AppColors.primary,
        _Step.upcoming => AppColors.slate400,
      };

  @override
  Widget build(BuildContext context) {
    final items = <Widget>[];
    for (var i = 0; i < _labels.length; i++) {
      if (i > 0) {
        items.add(Expanded(
            child: Container(height: 1, color: AppColors.slate400)));
      }
      items.add(
        SizedBox(
          width: 56,
          child: Column(
            children: [
              DecoratedBox(
                decoration:
                    BoxDecoration(color: _color(steps[i]), shape: BoxShape.circle),
                child: const SizedBox(
                  width: 32,
                  height: 32,
                  child: Icon(Icons.check_circle_outline,
                      size: 15, color: Colors.white),
                ),
              ),
              Text(
                _labels[i],
                maxLines: 1,
                overflow: TextOverflow.visible,
                softWrap: false,
                style: const TextStyle(
                    fontSize: 10, height: 24 / 10, color: AppColors.ink),
              ),
            ],
          ),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 2),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: items),
    );
  }
}

BoxDecoration _cardDeco() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      boxShadow: const [
        BoxShadow(color: Color(0x0D000000), offset: Offset(0, 1), blurRadius: 1),
      ],
    );

class _SummaryCard extends StatelessWidget {
  final String title;
  final OrderSummary order;
  const _SummaryCard({required this.title, required this.order});

  @override
  Widget build(BuildContext context) {
    final s = order.status;
    final inProgress = s == OrderStatus.inProgress;
    final time = switch (s) {
      OrderStatus.inProgress => ' • 08:45 ص',
      OrderStatus.awaitingApproval => ' • 09:20 ص',
      _ => '',
    };
    return DecoratedBox(
      decoration: _cardDeco(),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Column(
          children: [
            Container(height: 4, color: _deepBlue),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(title,
                                style: _cairo(18, FontWeight.w700, _deepBlue, 26)),
                            const SizedBox(height: 4),
                            Text('تاريخ الطلب: ${order.date}$time',
                                style: _cairo(13, FontWeight.w400, _grey, 20)),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      _StatusPill(status: s, cairo: inProgress),
                    ],
                  ),
                  if (inProgress) ...[
                    const SizedBox(height: 12),
                    const _HairlineRow(),
                  ],
                  if (s == OrderStatus.done) ...[
                    const SizedBox(height: 12),
                    const _PaidRow(),
                  ],
                  if (s == OrderStatus.awaitingApproval) ...[
                    const SizedBox(height: 12),
                    const _ApprovalNotice(),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  final OrderStatus status;
  final bool cairo;
  const _StatusPill({required this.status, required this.cairo});

  @override
  Widget build(BuildContext context) {
    final bg = cairo ? _paleBlue : status.background;
    final fg = cairo ? _deepBlue : status.foreground;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: cairo ? 12 : 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(status.icon, size: cairo ? 14 : 12, color: fg),
            const SizedBox(width: 4),
            Text(
              status.label,
              style: cairo
                  ? _cairo(12, FontWeight.w600, fg, 16)
                  : TextStyle(fontSize: 14, height: 20 / 14, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}

/// Divider + "موعد الانتهاء المتوقع" / "التكلفة المعتمدة" columns.
class _HairlineRow extends StatelessWidget {
  const _HairlineRow();

  @override
  Widget build(BuildContext context) {
    Widget col(String label, String value, Color valueColor) => Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: _cairo(12, FontWeight.w600, _grey, 16)),
              const SizedBox(height: 4),
              Text(value, style: _cairo(14, FontWeight.w700, valueColor, 20)),
            ],
          ),
        );
    return DecoratedBox(
      decoration: const BoxDecoration(border: Border(top: BorderSide(color: _hairline))),
      child: Padding(
        padding: const EdgeInsets.only(top: 9),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            col('موعد الانتهاء المتوقع', 'اليوم • 05:30 م', _deepBlue),
            const SizedBox(width: 8),
            col('التكلفة المعتمدة', '240 ل.س', _ink),
          ],
        ),
      ),
    );
  }
}

class _PaidRow extends StatelessWidget {
  const _PaidRow();

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration:
            const BoxDecoration(border: Border(top: BorderSide(color: _hairline))),
        child: Padding(
          padding: const EdgeInsets.only(top: 9),
          child: Row(
            children: [
              Text('المبلغ المدفوع', style: _cairo(12, FontWeight.w600, _grey, 16)),
              const Spacer(),
              Text('310 ل.س', style: _cairo(14, FontWeight.w700, _ink, 20)),
            ],
          ),
        ),
      );
}

class _ApprovalNotice extends StatelessWidget {
  const _ApprovalNotice();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0x80F3E4C2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            const Icon(Icons.error_outline, size: 24, color: Color(0xFF6E4A10)),
            const SizedBox(width: 8),
            const Expanded(
              child: Text(
                'أكمل الفني تشخيص الجهاز وأصدر عرض تكلفة الإصلاح. لن يبدأ العمل قبل موافقتك.',
                style: TextStyle(fontSize: 13, height: 20 / 13, color: Color(0xFF6E4A10)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "مراحل التنفيذ" list: done / current (ringed) / upcoming.
class _ExecutionCard extends StatelessWidget {
  const _ExecutionCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _cardDeco(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('مراحل التنفيذ',
                      style: _cairo(16, FontWeight.w700, _ink, 24)),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: _paleBlue,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text('جاري الإصلاح',
                        style: _cairo(12, FontWeight.w600, _deepBlue, 16)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            const _ExecItem(
              kind: _Step.done,
              icon: Icons.check,
              title: 'تم اعتماد التكلفة وتأكيد القطع',
              subtitle: '30/5/2026 • 11:00 ص',
            ),
            const SizedBox(height: 12),
            const _ExecItem(
              kind: _Step.current,
              icon: Icons.engineering_outlined,
              title: 'استبدال عنصر التسخين والثرموستات',
              subtitle: 'يجري التركيب واختبار الأمان الحراري',
            ),
            const SizedBox(height: 12),
            const _ExecItem(
              kind: _Step.upcoming,
              icon: Icons.local_shipping_outlined,
              title: 'الاختبار النهائي والتسليم',
              subtitle: 'سيصلك إشعار فور الجاهزية',
            ),
          ],
        ),
      ),
    );
  }
}

class _ExecItem extends StatelessWidget {
  final _Step kind;
  final IconData icon;
  final String title, subtitle;
  const _ExecItem({
    required this.kind,
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    final done = kind == _Step.done;
    final current = kind == _Step.current;
    final circle = done
        ? const Color(0xFFC7F2D9)
        : current
            ? _paleBlue
            : const Color(0xFFE8ECF4);
    final iconColor = done
        ? const Color(0xFF15803D)
        : current
            ? _deepBlue
            : _grey;
    final titleColor = done ? _ink : current ? _deepBlue : _grey;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: circle,
            shape: BoxShape.circle,
            // Ring around the active stage.
            boxShadow: current
                ? const [BoxShadow(color: Color(0x4D1B3B82), spreadRadius: 2)]
                : null,
          ),
          child: Icon(icon, size: 14, color: iconColor),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: _cairo(14, FontWeight.w700, titleColor, 20)),
              const SizedBox(height: 4),
              Text(subtitle, style: _cairo(13, FontWeight.w400, _grey, 20)),
            ],
          ),
        ),
      ],
    );
  }
}

class _TechnicianCard extends StatelessWidget {
  final VoidCallback onCall;
  const _TechnicianCard({required this.onCall});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _cardDeco(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const DecoratedBox(
              decoration:
                  BoxDecoration(color: _paleBlue, shape: BoxShape.circle),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(Icons.person_outline, size: 20, color: _deepBlue),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('م. خالد العتيبي',
                      style: _cairo(16, FontWeight.w700, _ink, 24)),
                  const SizedBox(height: 4),
                  Text('فني أجهزة منزلية وسخانات • ★ 4.9',
                      style: _cairo(13, FontWeight.w400, _grey, 20)),
                ],
              ),
            ),
            _RoundButton(
              icon: Icons.phone_outlined,
              label: 'الاتصال بالفني',
              onTap: onCall,
            ),
          ],
        ),
      ),
    );
  }
}

class _PrimaryAction extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _PrimaryAction(
      {required this.label, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
        child: Material(
          color: _deepBlue,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 18, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(label,
                      style: _cairo(14, FontWeight.w700, Colors.white, 20)),
                ],
              ),
            ),
          ),
        ),
      );
}

class _FindingsCard extends StatelessWidget {
  const _FindingsCard();

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _cardDeco(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(Icons.fact_check_outlined, size: 24, color: _deepBlue),
                const SizedBox(width: 8),
                Text('نتيجة الفحص الفني',
                    style: _cairo(16, FontWeight.w700, _ink, 24)),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'تبيّن وجود تلف في منفذ الشحن السريع وانخفاض كفاءة البطارية إلى 58%، ويوصى باستبدالهما بقطع أصلية.',
              style: _cairo(14, FontWeight.w500, _grey, 22),
            ),
          ],
        ),
      ),
    );
  }
}

class _CostCard extends StatelessWidget {
  final VoidCallback onApprove;
  final VoidCallback onReject;
  const _CostCard({required this.onApprove, required this.onReject});

  static const _lines = [
    ('بطارية أصلية (Redmi Note 11s)', '145 ل.س'),
    ('منفذ شحن أصلي', '65 ل.س'),
    ('أجور الفحص والتركيب', '75 ل.س'),
  ];

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: _cardDeco(),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('تفاصيل التكلفة وقطع الغيار',
                      style: _cairo(16, FontWeight.w700, _ink, 24)),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.actionSubtle,
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    child: Text('ضمان 6 أشهر',
                        style: _cairo(12, FontWeight.w600, _deepBlue, 16)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            DecoratedBox(
              decoration: const BoxDecoration(
                border: Border.symmetric(
                    horizontal: BorderSide(color: _hairline)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 13),
                child: Column(
                  children: [
                    for (final l in _lines) ...[
                      _CostLine(label: l.$1, amount: l.$2),
                      const SizedBox(height: 8),
                    ],
                    Row(
                      children: [
                        Text('ضريبة القيمة المضافة (15%)',
                            style: _cairo(13, FontWeight.w400, _grey, 20)),
                        const Spacer(),
                        Text('42.75 ل.س',
                            style: _cairo(13, FontWeight.w400, _grey, 20)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Text('الإجمالي المستحق',
                    style: _cairo(16, FontWeight.w700, _ink, 24)),
                const Spacer(),
                Text('327.75 ل.س',
                    style: _cairo(18, FontWeight.w700, _deepBlue, 26)),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _DecisionButton(
                    label: 'الموافقة على\nالتكلفة',
                    bg: _deepBlue,
                    fg: Colors.white,
                    onTap: onApprove,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DecisionButton(
                    label: 'رفض العرض',
                    bg: const Color(0xFFFADAD9),
                    fg: const Color(0xFF8F1D22),
                    onTap: onReject,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CostLine extends StatelessWidget {
  final String label, amount;
  const _CostLine({required this.label, required this.amount});

  @override
  Widget build(BuildContext context) => Row(
        children: [
          Expanded(
            child: Text(label, style: _cairo(14, FontWeight.w500, _ink, 22)),
          ),
          Text(amount, style: _cairo(14, FontWeight.w700, _ink, 20)),
        ],
      );
}

class _DecisionButton extends StatelessWidget {
  final String label;
  final Color bg;
  final Color fg;
  final VoidCallback onTap;
  const _DecisionButton({
    required this.label,
    required this.bg,
    required this.fg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Pressable(
        child: Material(
          color: bg,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: onTap,
            child: SizedBox(
              height: 55,
              child: Center(
                child: Text(label,
                    textAlign: TextAlign.center,
                    style: _cairo(14, FontWeight.w700, fg, 20)),
              ),
            ),
          ),
        ),
      );
}
