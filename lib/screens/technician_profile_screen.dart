import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../data/data.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'report_screen.dart' show ResultDialog;

class TechnicianProfileScreen extends StatelessWidget {
  final Technician tech;
  const TechnicianProfileScreen({super.key, required this.tech});

  Future<void> _order(BuildContext context) async {
    // TODO: POST the order to the backend and use the returned order number.
    final orderNo = '#${1000 + Random().nextInt(9000)}';
    await showAppDialog<void>(
      context,
      (c) => ResultDialog(
        title: context.l10n.orderConfirmedTitle,
        subtitle: context.l10n.orderConfirmedBody,
        body: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.field,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Column(
            children: [
              _row(context.l10n.assignedTechnician, tech.name),
              _row(context.l10n.orderNumber, orderNo),
              _row(
                context.l10n.expectedArrival,
                context.l10n.etaWithinMinutes(25),
              ),
            ],
          ),
        ),
        primaryLabel: context.l10n.ok,
        onPrimary: () => Navigator.of(c).pop(),
        secondaryLabel: context.l10n.trackOrder,
        onSecondary: () {
          Navigator.of(c).pop();
          showMsg(context, context.l10n.comingSoonTrackOrder);
        },
      ),
    );
  }

  static Widget _row(String k, String v) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Text(k, style: const TextStyle(fontSize: 12.5, color: AppColors.hint)),
        const Spacer(),
        Text(v, style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
      ],
    ),
  );

  Widget _stat(String top, String bottom, {IconData? icon}) => Expanded(
    child: Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) Icon(icon, size: 15, color: AppColors.orange),
            Text(
              top,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(bottom, style: const TextStyle(fontSize: 11, color: AppColors.hint)),
      ],
    ),
  );

  Widget _heading(String t, {Widget? trailing}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Text(t, style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        const Spacer(),
        if (trailing != null) trailing,
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final sections = <Widget>[
      InfoCard(
        child: Column(
          children: [
            Hero(tag: 'tech-${tech.id}', child: const TechAvatar(size: 76)),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  tech.name,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
                const SizedBox(width: 4),
                const Icon(
                  Icons.verified_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ),
            const SizedBox(height: 2),
            Text(
              tech.specialty,
              style: const TextStyle(fontSize: 12.5, color: AppColors.hint),
            ),
            const SizedBox(height: 8),
            if (tech.availableNow)
              Pill(
                context.l10n.availableNow,
                icon: Icons.check_circle_outline,
                fg: AppColors.success,
                bg: AppColors.okBg,
              ),
            const SizedBox(height: 14),
            Row(
              children: [
                _stat(
                  '${tech.rating}',
                  context.l10n.reviewsParen(tech.reviews),
                  icon: Icons.star_rounded,
                ),
                Container(width: 1, height: 28, color: AppColors.line),
                _stat('${tech.years}', context.l10n.yearsOfExperience),
                Container(width: 1, height: 28, color: AppColors.line),
                _stat(
                  context.l10n.distanceKm(tech.km),
                  context.l10n.awayFromYou,
                ),
              ],
            ),
          ],
        ),
      ),
      InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(context.l10n.aboutAndSpecialties),
            Text(tech.bio, style: const TextStyle(fontSize: 12.5, height: 1.6)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in tech.tags)
                  Pill(
                    t,
                    fg: AppColors.navy,
                    bg: AppColors.field,
                    fontSize: 11.5,
                  ),
              ],
            ),
          ],
        ),
      ),
      InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(context.l10n.servicesAndPrices),
            for (final s in tech.services)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.line),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(s.title, style: const TextStyle(fontSize: 13)),
                    ),
                    Text(
                      context.l10n.price(s.priceSar),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _heading(
            context.l10n.customerReviews,
            trailing: TextButton(
              onPressed: () =>
                  showMsg(context, context.l10n.comingSoonAllReviews),
              child: Text(context.l10n.viewAll, style: const TextStyle(fontSize: 12)),
            ),
          ),
          for (final r in tech.reviewList)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: InfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          r.author,
                          style: const TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.orange,
                        ),
                        Text(' ${r.rating}', style: const TextStyle(fontSize: 12)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      r.text,
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.hint,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            const Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppTopBar('', showBack: true),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
                children: [
                  for (var i = 0; i < sections.length; i++)
                    FadeSlideIn(
                      index: i,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: sections[i],
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 10, 16, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Color(0x14000000),
                    blurRadius: 10,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: PrimaryButton(
                      context.l10n.orderTechNow,
                      onPressed: () => _order(context),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.inspectionFee,
                        style: const TextStyle(fontSize: 11, color: AppColors.hint),
                      ),
                      Text(
                        context.l10n.price(75),
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                    ],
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
