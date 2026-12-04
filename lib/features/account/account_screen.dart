import 'package:flutter/material.dart';

import '../../motion/count_up.dart';
import '../../motion/fade_slide_in.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../screens/welcome_screen.dart';
import '../../theme.dart';
import '../../widgets.dart';

// Figma colours specific to this screen.
const _amber500 = Color(0xFFF5950A);
const _blue700 = Color(0xFF1E3C7E);
const _rowBorder = AppColors.blue100;
const _rowShadow = BoxShadow(color: Color(0x0D000000), offset: Offset(1, 2));

/// "حسابي" tab: profile header, three counters and the settings list.
class AccountScreen extends StatelessWidget {
  final String name;
  final String email;
  const AccountScreen({
    super.key,
    this.name = 'ليلى عنقا',
    this.email = 'lalaanka2003@gmail.com',
  });

  void _logout(BuildContext context) {
    // TODO: clear the session / tokens here.
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute<void>(builder: (_) => const WelcomeScreen()),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chatBg,
      body: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              _Header(name: name, email: email),
              // The counters straddle the bottom edge of the blue header.
              Padding(
                padding: const EdgeInsets.only(top: 197),
                child: Staggered(index: 1, child: const _Counters()),
              ),
            ],
          ),
          // 265 (header) + 106 (cards that overhang it) leaves ~72pt of gap.
          const SizedBox(height: 72),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                Staggered(
                  index: 2,
                  child: _SettingRow(
                    title: 'اللغة',
                    subtitle: 'العربية',
                    icon: Icons.language,
                    leading: const Icon(Icons.keyboard_arrow_down,
                        size: 27, color: AppColors.ink),
                    bordered: true,
                    onTap: () => showMsg(context, 'قريباً: تغيير اللغة'),
                  ),
                ),
                const SizedBox(height: 12),
                Staggered(
                  index: 3,
                  child: _ThemeRow(
                    onTap: () => showMsg(context, 'قريباً: المظهر الليلي'),
                  ),
                ),
                const SizedBox(height: 12),
                Staggered(
                  index: 4,
                  child: _SettingRow(
                    title: 'موقعي الحالي',
                    subtitle: 'حماه / مصياف',
                    icon: Icons.location_on_outlined,
                    bordered: true,
                    onTap: () => showMsg(context, 'قريباً: إعدادات الموقع'),
                  ),
                ),
                const SizedBox(height: 12),
                Staggered(
                  index: 5,
                  child: _SettingRow(
                    title: 'الدعم والمساعدة',
                    icon: Icons.help_outline,
                    bordered: true,
                    leading: const Icon(Icons.chevron_left,
                        size: 20,
                        color: AppColors.ink,
                        textDirection: TextDirection.ltr),
                    onTap: () => showMsg(context, 'قريباً: الدعم والمساعدة'),
                  ),
                ),
                const SizedBox(height: 24),
                Staggered(
                  index: 6,
                  child: _LogoutButton(onTap: () => _logout(context)),
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name;
  final String email;
  const _Header({required this.name, required this.email});

  @override
  Widget build(BuildContext context) {
    final initial = name.trim().isEmpty ? '؟' : String.fromCharCode(name.trim().runes.first);
    return FadeSlideIn(
      dy: 0,
      child: Container(
        height: 265,
        decoration: const BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 18, 16, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'حسابي',
                  style: TextStyle(
                    fontSize: 18,
                    height: 30 / 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    _InitialAvatar(initial: initial),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            name,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 24 / 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                          Text(
                            email,
                            textDirection: TextDirection.ltr,
                            style: const TextStyle(
                              fontSize: 14,
                              height: 24 / 14,
                              fontWeight: FontWeight.w700,
                              color: Color(0xADFFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Pressable(
                      child: InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => showMsg(context, 'قريباً: تعديل الملف الشخصي'),
                        child: Container(
                          width: 84,
                          height: 32,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: AppColors.blue100),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.edit_outlined,
                                  size: 14, color: Colors.white),
                              SizedBox(width: 10),
                              Text(
                                'تعديل',
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 24 / 14,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _InitialAvatar extends StatelessWidget {
  final String initial;
  const _InitialAvatar({required this.initial});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 74,
      height: 74,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 74,
            height: 74,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.blue100,
              shape: BoxShape.circle,
              border: Border.all(color: _amber500, width: 4),
            ),
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 32,
                height: 1.1,
                fontWeight: FontWeight.w700,
                color: AppColors.navy,
              ),
            ),
          ),
          // Presence dot at the bottom-end corner.
          const PositionedDirectional(
            end: 0,
            bottom: 2,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.safe,
                shape: BoxShape.circle,
                border: Border.fromBorderSide(
                    BorderSide(color: Colors.white, width: 2)),
              ),
              child: SizedBox(width: 16, height: 16),
            ),
          ),
        ],
      ),
    );
  }
}

class _Counters extends StatelessWidget {
  const _Counters();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _CounterCard(
              value: 2,
              label: 'طلبات مكتملة',
              icon: Icons.check_circle_outline,
              iconBg: Color(0xFFECFDF5),
              iconFg: Color(0xFF059669),
              height: 106,
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: _CounterCard(
              value: 7,
              label: 'طلبات جارية',
              icon: Icons.schedule,
              iconBg: Color(0xFFEFF6FF),
              iconFg: Color(0xFF2563EB),
            ),
          ),
          SizedBox(width: 10),
          Expanded(
            child: _CounterCard(
              value: 4,
              label: 'ضمان نشط',
              icon: Icons.shield_outlined,
              iconBg: AppColors.amberBg,
              iconFg: AppColors.amber,
            ),
          ),
        ],
      ),
    );
  }
}

class _CounterCard extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final double height;
  const _CounterCard({
    required this.value,
    required this.label,
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    this.height = 102,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [
          BoxShadow(
              color: AppColors.slate400, offset: Offset(0, 4), blurRadius: 4),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: iconBg, shape: BoxShape.circle),
            child: SizedBox(
              width: 32,
              height: 32,
              child: Icon(icon, size: 16, color: iconFg),
            ),
          ),
          CountUp(
            value: value.toDouble(),
            style: const TextStyle(
              fontSize: 24,
              height: 38 / 24,
              fontWeight: FontWeight.w700,
              color: _blue700,
            ),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
                fontSize: 14, height: 24 / 14, color: AppColors.slate600),
          ),
        ],
      ),
    );
  }
}

/// White 71pt row: 40pt icon tile + title (+ optional grey subtitle) and an
/// optional trailing widget at the end side.
class _SettingRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? leading;
  final bool bordered;
  final VoidCallback onTap;

  const _SettingRow({
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.leading,
    this.bordered = false,
  });

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: 0.99,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Ink(
            height: 71,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: bordered ? Border.all(color: _rowBorder) : null,
              boxShadow: const [_rowShadow],
            ),
            child: Row(
              children: [
                _IconTile(icon: icon),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 24 / 14,
                          color: Colors.black,
                        ),
                      ),
                      if (subtitle != null)
                        Text(
                          subtitle!,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 24 / 14,
                            color: AppColors.slate400,
                          ),
                        ),
                    ],
                  ),
                ),
                if (leading != null) leading!,
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _IconTile extends StatelessWidget {
  final IconData icon;
  const _IconTile({required this.icon});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.actionSubtle,
          borderRadius: BorderRadius.circular(10),
        ),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 24, color: AppColors.navy),
        ),
      );
}

/// Appearance row with the pill switch (sun thumb on a pale yellow-to-sky
/// gradient). Dark mode is not implemented yet, so the switch only reacts.
class _ThemeRow extends StatelessWidget {
  final VoidCallback onTap;
  const _ThemeRow({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      scale: 0.99,
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Container(
            height: 71,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                const _IconTile(icon: Icons.format_paint_outlined),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'المظهر ',
                    style: TextStyle(
                        fontSize: 14, height: 24 / 14, color: Colors.black),
                  ),
                ),
                const _ThemeSwitch(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ThemeSwitch extends StatelessWidget {
  const _ThemeSwitch();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 58,
      height: 30,
      padding: const EdgeInsets.all(2),
      alignment: AlignmentDirectional.centerEnd,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: AppColors.slate200),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFFFEF9C3), Color(0xFFE0F2FE)],
        ),
        boxShadow: const [
          BoxShadow(
              color: Color(0x140F172A), offset: Offset(0, 4), blurRadius: 6),
        ],
      ),
      child: AnimatedContainer(
        duration: Motion.base,
        width: 26,
        height: 26,
        decoration: const BoxDecoration(
          color: Colors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
                color: Color(0x290F172A), offset: Offset(0, 2), blurRadius: 3),
          ],
        ),
        child: const Icon(Icons.wb_sunny_outlined,
            size: 16, color: Color(0xFFF59E0B)),
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  final VoidCallback onTap;
  const _LogoutButton({required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Pressable(
      child: Material(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        child: InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: onTap,
          child: Ink(
            height: 42,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: const Color(0xFFDC2626)),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'تسجيل الخروج',
                  style: TextStyle(
                    fontSize: 14,
                    height: 24 / 14,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFFB91C1C),
                  ),
                ),
                SizedBox(width: 8),
                Icon(Icons.logout, size: 16, color: Color(0xFFB91C1C)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
