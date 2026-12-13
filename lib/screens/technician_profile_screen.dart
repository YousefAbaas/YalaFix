import 'dart:math';

import 'package:flutter/material.dart';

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
          padding: EdgeInsets.all(12),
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
    padding: EdgeInsets.symmetric(vertical: 4),
    child: Row(
      children: [
        Text(k, style: TextStyle(fontSize: 12.5, color: AppColors.hint)),
        Spacer(),
        Text(v, style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800)),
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
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
            ),
          ],
        ),
        SizedBox(height: 2),
        Text(bottom, style: TextStyle(fontSize: 11, color: AppColors.hint)),
      ],
    ),
  );

  Widget _heading(String t, {Widget? trailing}) => Padding(
    padding: EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        Text(t, style: TextStyle(fontWeight: FontWeight.w800, fontSize: 14)),
        Spacer(),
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
            Hero(tag: 'tech-${tech.id}', child: TechAvatar(size: 76)),
            SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  tech.name,
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
                SizedBox(width: 4),
                Icon(
                  Icons.verified_rounded,
                  size: 18,
                  color: AppColors.primary,
                ),
              ],
            ),
            SizedBox(height: 2),
            Text(
              tech.specialty,
              style: TextStyle(fontSize: 12.5, color: AppColors.hint),
            ),
            SizedBox(height: 8),
            if (tech.availableNow)
              Pill(
                context.l10n.availableNow,
                icon: Icons.check_circle_outline,
                fg: AppColors.success,
                bg: AppColors.okBg,
              ),
            SizedBox(height: 14),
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
      _DeliveryUnavailableCard(),
      InfoCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _heading(context.l10n.aboutAndSpecialties),
            Text(tech.bio, style: TextStyle(fontSize: 12.5, height: 1.6)),
            SizedBox(height: 10),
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
                margin: EdgeInsets.only(bottom: 8),
                padding: EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.line),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.title,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (s.note != null) ...[
                            SizedBox(height: 2),
                            Text(
                              s.note!,
                              style: TextStyle(
                                fontSize: 11.5,
                                color: AppColors.hint,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Text(
                      context.l10n.price(s.priceSar),
                      style: TextStyle(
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
              child: Text(context.l10n.viewAll, style: TextStyle(fontSize: 12)),
            ),
          ),
          for (final r in tech.reviewList)
            Padding(
              padding: EdgeInsets.only(bottom: 8),
              child: InfoCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          r.author,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        Spacer(),
                        Icon(
                          Icons.star_rounded,
                          size: 15,
                          color: AppColors.orange,
                        ),
                        Text(' ${r.rating}', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                    SizedBox(height: 4),
                    Text(
                      r.text,
                      style: TextStyle(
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
      backgroundColor: Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: AppTopBar('', showBack: true),
            ),
            Expanded(
              child: ListView(
                padding: EdgeInsetsDirectional.fromSTEB(16, 0, 16, 16),
                children: [
                  for (var i = 0; i < sections.length; i++)
                    FadeSlideIn(
                      index: i,
                      child: Padding(
                        padding: EdgeInsets.only(bottom: 12),
                        child: sections[i],
                      ),
                    ),
                ],
              ),
            ),
            Container(
              padding: EdgeInsetsDirectional.fromSTEB(16, 10, 16, 12),
              decoration: BoxDecoration(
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
                  SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.l10n.inspectionFee,
                        style: TextStyle(fontSize: 11, color: AppColors.hint),
                      ),
                      Text(
                        context.l10n.price(75),
                        style: TextStyle(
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

/// Parts-pickup delivery is not offered: the repair is done at the customer's
/// location. Shown as a muted card, as in the Figma profile design.
class _DeliveryUnavailableCard extends StatelessWidget {
  const _DeliveryUnavailableCard();

  static const _muted = Color(0xFF5B6980);
  static const _mutedBg = Color(0xFFF1F5F9);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(shape: BoxShape.circle, color: _mutedBg),
            child: Icon(Icons.block_rounded, size: 18, color: _muted),
          ),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l.deliveryServiceTitle,
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Pill(
                      l.deliveryServiceUnavailable,
                      fg: _muted,
                      bg: _mutedBg,
                      fontSize: 11,
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Text(
                  l.deliveryServiceUnavailableBody,
                  style: TextStyle(fontSize: 12, color: _muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
