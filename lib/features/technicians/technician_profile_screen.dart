import 'package:flutter/material.dart';

import '../../motion/count_up.dart';
import '../../motion/fade_slide_in.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';
import '../../widgets.dart';
import '../report/tech_avatar.dart';
import 'order_confirmed_dialog.dart';
import 'technician_models.dart';
import 'technicians_list_screen.dart' show AvailabilityBadge;

class TechnicianProfileScreen extends StatelessWidget {
  final TechnicianProfile technician;
  const TechnicianProfileScreen({super.key, required this.technician});

  Future<void> _order(BuildContext context) async {
    final done = await showOrderConfirmedDialog(context, technician: technician);
    if (!context.mounted) return;
    if (done == true) {
      Navigator.of(context).popUntil((r) => r.isFirst);
    } else if (done == false) {
      showMsg(context, 'قريباً: تتبع حالة الطلب');
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = technician;
    return Scaffold(
      backgroundColor: AppColors.chatBg,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 12, 0),
                child: IconButton(
                  tooltip: 'رجوع',
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.arrow_back,
                      color: AppColors.ink, textDirection: TextDirection.ltr),
                ),
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(14, 4, 14, 16),
                children: [
                  Staggered(index: 0, child: _HeaderCard(t)),
                  Staggered(
                      index: 1,
                      child: _Section('نبذة والتخصصات', child: _About(t))),
                  Staggered(
                      index: 2,
                      child: _Section('الخدمات والأسعار التقديرية',
                          child: _Services(t.services))),
                  Staggered(
                      index: 3,
                      child: _Section('آراء العملاء',
                          trailing: _SeeAll(
                              onTap: () => showMsg(context, 'قريباً: كل الآراء')),
                          child: _Reviews(t.reviews))),
                ],
              ),
            ),
            _OrderBar(
                fee: t.inspectionFee, onOrder: () => _order(context)),
          ],
        ),
      ),
    );
  }
}

BoxDecoration _cardDecoration() => BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      border: Border.all(color: const Color(0xFFD9DDE8)),
    );

class _HeaderCard extends StatelessWidget {
  final TechnicianProfile t;
  const _HeaderCard(this.t);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: DecoratedBox(
        decoration: _cardDecoration(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
          child: Column(
            children: [
              const TechAvatar(size: 92),
              const SizedBox(height: 10),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.verified, size: 20, color: AppColors.navy),
                  const SizedBox(width: 6),
                  Text(t.name,
                      style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink)),
                ],
              ),
              const SizedBox(height: 2),
              Text('${t.title} معتمد',
                  style: const TextStyle(
                      fontSize: 15, color: AppColors.slate600)),
              const SizedBox(height: 8),
              AvailabilityBadge(t.availability),
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 14),
                child: Divider(height: 1, color: Color(0xFFE5E7EB)),
              ),
              Row(
                children: [
                  Expanded(
                    child: _Stat(
                      value: CountUp(
                          value: t.rating,
                          decimals: 1,
                          style: _statStyle,
                          suffix: ' ★'),
                      label: '${t.reviewCount} تقييم',
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      value: CountUp(
                          value: t.years.toDouble(),
                          style: _statStyle,
                          suffix: ' سنوات'),
                      label: 'الخبرة',
                    ),
                  ),
                  Expanded(
                    child: _Stat(
                      value: CountUp(
                          value: t.distanceKm,
                          decimals: 1,
                          style: _statStyle,
                          suffix: ' كم'),
                      label: 'يبعد عنك',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _statStyle = TextStyle(
    fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.navy);

class _Stat extends StatelessWidget {
  final Widget value;
  final String label;
  const _Stat({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Column(
        children: [
          value,
          const SizedBox(height: 2),
          Text(label,
              style: const TextStyle(fontSize: 13, color: AppColors.slate600)),
        ],
      );
}

class _Section extends StatelessWidget {
  final String title;
  final Widget child;
  final Widget? trailing;
  const _Section(this.title, {required this.child, this.trailing});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 10, left: 2, right: 2),
              child: Row(
                children: [
                  Expanded(
                    child: Text(title,
                        style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.ink)),
                  ),
                  if (trailing != null) trailing!,
                ],
              ),
            ),
            child,
          ],
        ),
      );
}

class _SeeAll extends StatelessWidget {
  final VoidCallback onTap;
  const _SeeAll({required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: const Padding(
          padding: EdgeInsets.symmetric(horizontal: 4, vertical: 4),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('عرض الكل',
                  style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primary)),
              SizedBox(width: 2),
              Icon(Icons.chevron_left,
                  size: 18,
                  color: AppColors.primary,
                  textDirection: TextDirection.ltr),
            ],
          ),
        ),
      );
}

class _About extends StatelessWidget {
  final TechnicianProfile t;
  const _About(this.t);

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: _cardDecoration(),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(t.bio,
                  style: const TextStyle(
                      fontSize: 15, height: 1.65, color: AppColors.slate600)),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final s in t.skills)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.slate200,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 6),
                        child: Text(s,
                            style: const TextStyle(
                                fontSize: 13, color: AppColors.navy)),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      );
}

class _Services extends StatelessWidget {
  final List<ServiceItem> services;
  const _Services(this.services);

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: _cardDecoration(),
        child: Column(
          children: [
            for (var i = 0; i < services.length; i++) ...[
              if (i > 0) const Divider(height: 1, color: Color(0xFFE5E7EB)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(services[i].name,
                              style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.ink)),
                          const SizedBox(height: 2),
                          Text(services[i].description,
                              style: const TextStyle(
                                  fontSize: 13, color: AppColors.slate600)),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text('${services[i].price} ر.س',
                        style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: AppColors.navy)),
                  ],
                ),
              ),
            ],
          ],
        ),
      );
}

class _Reviews extends StatelessWidget {
  final List<CustomerReview> reviews;
  const _Reviews(this.reviews);

  @override
  Widget build(BuildContext context) => Column(
        children: [
          for (final r in reviews)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: DecoratedBox(
                decoration: _cardDecoration(),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(r.author,
                                style: const TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.ink)),
                          ),
                          Text(r.rating.toStringAsFixed(1),
                              style: const TextStyle(
                                  fontSize: 12, color: AppColors.slate600)),
                          const SizedBox(width: 3),
                          const Icon(Icons.star_rounded,
                              size: 15, color: AppColors.navy),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(r.text,
                          style: const TextStyle(
                              fontSize: 14,
                              height: 1.55,
                              color: AppColors.slate600)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
}

class _OrderBar extends StatelessWidget {
  final int fee;
  final VoidCallback onOrder;
  const _OrderBar({required this.fee, required this.onOrder});

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE5E7EB))),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('رسوم الفحص',
                      style: TextStyle(fontSize: 12, color: AppColors.slate600)),
                  CountUp(
                      value: fee.toDouble(),
                      suffix: ' ر.س',
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink)),
                ],
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Pressable(
                  child: SizedBox(
                    height: 50,
                    child: FilledButton(
                      onPressed: onOrder,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: const Text('اطلب الفني الآن',
                          style: TextStyle(
                              fontSize: 17, fontWeight: FontWeight.w600)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
