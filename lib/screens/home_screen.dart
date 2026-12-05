import 'package:flutter/material.dart';

import '../features/assistant/assistant_screen.dart';
import '../features/messaging/notifications_screen.dart';
import '../features/orders/order_card.dart';
import '../features/orders/order_details_screen.dart';
import '../features/orders/order_models.dart';
import '../features/technicians/technicians_list_screen.dart';
import '../motion/fade_slide_in.dart';
import '../motion/motion.dart';
import '../motion/pressable.dart';
import '../theme.dart';
import '../widgets.dart';

/// Set to false to preview the empty states.
const bool kDemoData = true;

class _Warranty {
  final String device, validUntil, remaining;

  /// Share of the warranty period still left (0..1).
  final double remainingFraction;
  const _Warranty(
      this.device, this.validUntil, this.remaining, this.remainingFraction);
}

// Placeholder data until the orders/warranty APIs exist (values from Figma).
const _order =
    OrderSummary('طلب  #4567 -السخان معطل', '30/5/2026', OrderStatus.inProgress);
const _warranty =
    _Warranty('لابتوب Dell', '30/5/2026', '(متبقي شهر و 21 يوم)', 0.72);

// Figma colours specific to this screen.
const _greenBadgeBg = Color(0xFFECFDF5);
const _greenText = Color(0xFF047857);
const _bodyGrey = Color(0xFF444650);

/// Home tab. Layout, sizes and colours follow the Figma "Home" frame.
class HomeScreen extends StatelessWidget {
  final String userName;
  const HomeScreen({super.key, this.userName = 'ليلى'});

  @override
  Widget build(BuildContext context) {
    final name = userName.isEmpty ? 'ليلى' : userName;
    final children = <Widget>[
      _Header(name: name),
      const SizedBox(height: 10),
      _DiagnosisBanner(
        onDiagnose: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const AssistantScreen())),
        onInstant: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => const TechniciansListScreen())),
      ),
      _SectionHeader(
        title: 'أحدث الطلبات الجارية',
        onMore: () => showMsg(context, 'قريباً: كل الطلبات'),
      ),
      if (kDemoData)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 25),
          child: OrderCard(
            order: _order,
            onDetails: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => OrderDetailsScreen(order: _order))),
          ),
        )
      else
        const _EmptyCard('ليس لديك طلبات صيانة'),
      _SectionHeader(
        title: 'أحدث ضمان نشط',
        onMore: () => showMsg(context, 'قريباً: كل الضمانات'),
      ),
      if (kDemoData)
        _WarrantyCard(
          warranty: _warranty,
          onMaintenance: () => showMsg(context, 'قريباً: طلب صيانة'),
          onDocument: () => showMsg(context, 'قريباً: وثيقة الضمان'),
        )
      else
        const _EmptyCard('لا توجد ضمانات نشطة'),
    ];

    return Scaffold(
      backgroundColor: AppColors.chatBg,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(top: 10, bottom: 24),
          children: [
            for (var i = 0; i < children.length; i++)
              Staggered(index: i, child: children[i]),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name;
  const _Header({required this.name});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 22),
      child: Row(
        children: [
          const _Avatar(size: 50),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'أهلاً $name',
                  style: const TextStyle(
                    fontSize: 20,
                    height: 32 / 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                const Text(
                  'كيف حال أجهزتك المنزلية اليوم؟',
                  style: TextStyle(fontSize: 12, height: 22 / 12, color: _bodyGrey),
                ),
              ],
            ),
          ),
          _BellButton(
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
                builder: (_) => const NotificationsScreen())),
          ),
        ],
      ),
    );
  }
}

/// User photo; falls back to a neutral placeholder until
/// `assets/images/user_avatar.png` is added.
class _Avatar extends StatelessWidget {
  final double size;
  const _Avatar({required this.size});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: const BoxDecoration(
          shape: BoxShape.circle, color: AppColors.slate200),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/images/user_avatar.png',
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) =>
            Icon(Icons.person, size: size * 0.6, color: AppColors.slate400),
      ),
    );
  }
}

class _BellButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BellButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: 'الإشعارات',
      child: Pressable(
        child: GestureDetector(
          onTap: onTap,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0x7AC4C6D2)),
            ),
            child: const Stack(
              alignment: Alignment.center,
              children: [
                Icon(Icons.notifications_none_rounded,
                    size: 18, color: AppColors.primary),
                PositionedDirectional(
                  top: 8,
                  end: 9,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                    child: SizedBox(width: 6, height: 6),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DiagnosisBanner extends StatelessWidget {
  final VoidCallback onDiagnose;
  final VoidCallback onInstant;
  const _DiagnosisBanner({required this.onDiagnose, required this.onInstant});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
                color: AppColors.slate200, offset: Offset(5, 5), blurRadius: 5),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      color: Color(0xFFE6ECFF),
                      borderRadius: BorderRadius.all(Radius.circular(12)),
                    ),
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(Icons.psychology_outlined,
                          size: 22, color: AppColors.primary),
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('ما المشكلة؟',
                            style: TextStyle(
                                fontSize: 16,
                                height: 20 / 16,
                                fontWeight: FontWeight.w700,
                                color: Colors.black)),
                        Text('دع مساعدك الذكي يشخّص العطل ويقترح حلول أولية بسيطة',
                            style: TextStyle(
                                fontSize: 14,
                                height: 24 / 14,
                                color: AppColors.ink)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _BannerButton(
                label: 'بدء تشخيص جديد',
                icon: Icons.auto_awesome,
                filled: true,
                onTap: onDiagnose,
              ),
              const SizedBox(height: 8),
              _BannerButton(
                label: 'طلب فني فوري',
                icon: Icons.engineering_outlined,
                filled: false,
                onTap: onInstant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BannerButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool filled;
  final VoidCallback onTap;
  const _BannerButton({
    required this.label,
    required this.icon,
    required this.filled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : AppColors.primary;
    return Pressable(
      child: Material(
        color: filled ? AppColors.primary : Colors.white,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Ink(
            height: 43,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: filled ? null : Border.all(color: AppColors.slate300),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: filled ? 18 : 20, color: fg),
                SizedBox(width: filled ? 9 : 12),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 14,
                    height: 26 / 14,
                    fontWeight: filled ? FontWeight.w400 : FontWeight.w700,
                    color: fg,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// "<title> ........ عرض المزيد" row above each section.
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onMore;
  const _SectionHeader({required this.title, required this.onMore});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 32, 16, 16),
      child: Row(
        children: [
          Expanded(
            child: Text(title,
                style: const TextStyle(
                    fontSize: 14,
                    height: 24 / 14,
                    fontWeight: FontWeight.w700,
                    color: Colors.black)),
          ),
          InkWell(
            onTap: onMore,
            borderRadius: BorderRadius.circular(8),
            child: const Padding(
              padding: EdgeInsets.all(2),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.arrow_circle_left_outlined,
                      size: 16, color: AppColors.ink),
                  SizedBox(width: 4),
                  Text('عرض المزيد',
                      style: TextStyle(
                          fontSize: 14, height: 24 / 14, color: AppColors.ink)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WarrantyCard extends StatelessWidget {
  final _Warranty warranty;
  final VoidCallback onMaintenance;
  final VoidCallback onDocument;
  const _WarrantyCard({
    required this.warranty,
    required this.onMaintenance,
    required this.onDocument,
  });

  @override
  Widget build(BuildContext context) {
    final w = warranty;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xCCE2E8F0)),
          boxShadow: const [
            BoxShadow(
                color: Color(0x0D000000), blurRadius: 2, offset: Offset(0, 1)),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: 4, color: const Color(0xFF15803D)),
              Padding(
                padding: const EdgeInsets.fromLTRB(17, 13, 17, 14),
                child: _WarrantyTitleRow(device: w.device),
              ),
              _WarrantyFooter(
                warranty: w,
                onMaintenance: onMaintenance,
                onDocument: onDocument,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WarrantyTitleRow extends StatelessWidget {
  final String device;
  const _WarrantyTitleRow({required this.device});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            color: _greenBadgeBg,
            borderRadius: BorderRadius.all(Radius.circular(12)),
            border: Border.fromBorderSide(BorderSide(color: Color(0xFFD1FAE5))),
          ),
          child: SizedBox(
            width: 48,
            height: 48,
            child: Icon(Icons.laptop_outlined, size: 24, color: _greenText),
          ),
        ),
        const SizedBox(width: 12),
        Text(device,
            style: const TextStyle(
                fontSize: 16,
                height: 22 / 16,
                fontWeight: FontWeight.w700,
                color: AppColors.ink)),
        const SizedBox(width: 8),
        const DecoratedBox(
          decoration: BoxDecoration(
            color: _greenBadgeBg,
            borderRadius: BorderRadius.all(Radius.circular(6)),
            border: Border.fromBorderSide(BorderSide(color: Color(0x99A7F3D0))),
          ),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 9, vertical: 3),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.check, size: 12, color: _greenText),
                SizedBox(width: 4),
                Text('ساري',
                    style: TextStyle(
                        fontSize: 10,
                        height: 15 / 10,
                        fontWeight: FontWeight.w700,
                        color: _greenText)),
              ],
            ),
          ),
        ),
        const Spacer(),
        const DecoratedBox(
          decoration: BoxDecoration(
            color: _greenBadgeBg,
            shape: BoxShape.circle,
            border: Border.fromBorderSide(BorderSide(color: Color(0xFFA7F3D0))),
          ),
          child: SizedBox(
            width: 28,
            height: 28,
            child: Icon(Icons.verified_user, size: 16, color: _greenText),
          ),
        ),
      ],
    );
  }
}

class _WarrantyFooter extends StatelessWidget {
  final _Warranty warranty;
  final VoidCallback onMaintenance;
  final VoidCallback onDocument;
  const _WarrantyFooter({
    required this.warranty,
    required this.onMaintenance,
    required this.onDocument,
  });

  @override
  Widget build(BuildContext context) {
    final w = warranty;
    return DecoratedBox(
      decoration: const BoxDecoration(
        color: Color(0x99F8FAFC),
        border: Border(top: BorderSide(color: AppColors.slate100)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 13, 16, 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Text.rich(
                  TextSpan(
                    style: const TextStyle(fontSize: 12, height: 16 / 12),
                    children: [
                      const TextSpan(
                          text: 'صالح حتى: ',
                          style: TextStyle(color: AppColors.slate600)),
                      TextSpan(
                          text: w.validUntil,
                          style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF1E293B))),
                    ],
                  ),
                ),
                const Spacer(),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xB3D1FAE5),
                    borderRadius: BorderRadius.circular(9999),
                  ),
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: Text(w.remaining,
                        style: const TextStyle(
                            fontSize: 11,
                            height: 16 / 11,
                            fontWeight: FontWeight.w700,
                            color: _greenText)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _ProgressBar(fraction: w.remainingFraction),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _FooterButton(
                    label: 'عرض وثيقة الضمان',
                    icon: Icons.description_outlined,
                    filled: true,
                    onTap: onDocument,
                  ),
                ),
                const SizedBox(width: 8),
                _FooterButton(
                  label: 'طلب صيانة',
                  filled: false,
                  onTap: onMaintenance,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// 6pt track; the green fill grows in from the start side.
class _ProgressBar extends StatelessWidget {
  final double fraction;
  const _ProgressBar({required this.fraction});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 6,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.slate200,
          borderRadius: BorderRadius.circular(9999),
        ),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: fraction),
          duration: Motion.reduced(context) ? Duration.zero : Motion.slow * 2,
          curve: Motion.standard,
          builder: (context, value, _) => FractionallySizedBox(
            alignment: AlignmentDirectional.centerStart,
            widthFactor: value,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.safe,
                borderRadius: BorderRadius.all(Radius.circular(9999)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FooterButton extends StatelessWidget {
  final String label;
  final IconData? icon;
  final bool filled;
  final VoidCallback onTap;
  const _FooterButton({
    required this.label,
    required this.filled,
    required this.onTap,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final fg = filled ? Colors.white : const Color(0xFF334155);
    return Pressable(
      child: Material(
        color: filled ? const Color(0xFF1E40AF) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: Ink(
            padding: EdgeInsets.symmetric(
                horizontal: filled ? 12 : 13, vertical: filled ? 8 : 9),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: filled ? null : Border.all(color: AppColors.slate200),
            ),
            child: Row(
              mainAxisSize: filled ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[
                  Icon(icon, size: 14, color: fg),
                  const SizedBox(width: 6),
                ],
                Text(label,
                    style: TextStyle(
                        fontSize: 12,
                        height: 16 / 12,
                        fontWeight: FontWeight.w700,
                        color: fg)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyCard extends StatelessWidget {
  final String text;
  const _EmptyCard(this.text);

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Center(
              child: Text(text,
                  style: const TextStyle(
                      fontSize: 14, color: AppColors.slate500)),
            ),
          ),
        ),
      );
}
