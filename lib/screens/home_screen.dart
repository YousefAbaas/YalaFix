import 'package:flutter/material.dart';
import '../features/assistant/assistant_screen.dart';
import '../features/messaging/notifications_screen.dart';
import '../motion/fade_slide_in.dart';
import '../theme.dart';
import '../widgets.dart';

/// Set to false to preview the empty state ("ليس لديك طلبات صيانة").
const bool kDemoData = true;

class _Request {
  final String title, date;
  final bool done;
  const _Request(this.title, this.date, this.done);
}

const _requests = [
  _Request('طلب #1239 -خلل في المايكرويف', '30/5/2026', true),
  _Request('طلب #4567 -السخان معطل', '30/5/2026', false),
];

class HomeScreen extends StatelessWidget {
  final String userName;
  const HomeScreen({super.key, this.userName = 'ليلى'});

  @override
  Widget build(BuildContext context) {
    final requests = kDemoData ? _requests : const <_Request>[];
    return Scaffold(
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.all(16), children: _staggered([
          Row(children: [
            Expanded(
              child: Text('أهلاً ${userName.isEmpty ? 'ليلى' : userName}',
                  style: const TextStyle(
                      fontSize: 30, fontWeight: FontWeight.w800)),
            ),
            IconButton(
              tooltip: 'الإشعارات',
              onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                      builder: (_) => const NotificationsScreen())),
              icon: const Icon(Icons.notifications_none_rounded,
                  size: 28, color: AppColors.navy),
            ),
          ]),
          const SizedBox(height: 14),
          _box(
            radius: 10,
            fill: Colors.white,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('ما المشكلة؟', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
              const SizedBox(height: 8),
              const Text('دع مساعدك الذي يشخّص العطل ويقترح حلول أولية بسيطة',
                  style: TextStyle(fontSize: 16, height: 1.5)),
              const SizedBox(height: 10),
              SecondaryButton('بدء تشخيص جديد',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
                  builder: (_) => const AssistantScreen()))),
            ]),
          ),
          const SizedBox(height: 36),
          _section('طلبات جارية'),
          if (requests.isEmpty)
            _box(
              child: const SizedBox(
                height: 100,
                child: Center(
                    child: Text('ليس لديك طلبات صيانة',
                        style: TextStyle(color: AppColors.hint, fontSize: 16))),
              ),
            )
          else
            for (final r in requests) ...[
              _box(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Row(children: [
                    Expanded(
                        child: Text(r.title,
                            style: const TextStyle(
                                color: AppColors.navy, fontWeight: FontWeight.w700, fontSize: 14))),
                    _StatusChip(done: r.done),
                  ]),
                  const SizedBox(height: 10),
                  _footer(r.date),
                ]),
              ),
              const SizedBox(height: 12),
            ],
          if (requests.isNotEmpty) ...[
            const SizedBox(height: 24),
            _section('ضمان نشط'),
            _box(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('لابتوب DELL',
                    style: TextStyle(color: AppColors.navy, fontWeight: FontWeight.w800, fontSize: 14)),
                const SizedBox(height: 18),
                _footer('30/5/2026'),
              ]),
            ),
          ],
        ])),
      ),
    );
  }

  /// Entrance: each top-level block rises in with a small delay.
  List<Widget> _staggered(List<Widget> items) => [
        for (var i = 0; i < items.length; i++)
          Staggered(index: i, child: items[i]),
      ];

  Widget _section(String t) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
      );

  Widget _box({required Widget child, double radius = 12, Color fill = AppColors.field}) => Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(radius),
          border: Border.all(color: AppColors.primary),
        ),
        child: child,
      );

  Widget _footer(String date) => Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(date, style: const TextStyle(fontSize: 13)),
        const Row(children: [
          Icon(Icons.open_in_full, size: 16),
          SizedBox(width: 6),
          Text('عرض التفاصيل', style: TextStyle(fontSize: 12)),
        ]),
      ]);
}

class _StatusChip extends StatelessWidget {
  final bool done;
  const _StatusChip({required this.done});

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.success : AppColors.navy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: done ? AppColors.successBg : AppColors.field,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Icon(done ? Icons.check_box_outlined : Icons.build, size: 16, color: color),
        const SizedBox(width: 6),
        Text(done ? 'تم الإنجاز' : 'قيد التنفيذ', style: TextStyle(color: color, fontSize: 13)),
      ]),
    );
  }
}
