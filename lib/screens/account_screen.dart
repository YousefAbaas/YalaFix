import 'dart:async';

import 'package:flutter/material.dart';

import '../animations.dart';
import '../core/auth/auth_api.dart';
import '../core/auth/auth_scope.dart';
import '../core/l10n/locale_controller.dart';
import '../data/data.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'home_screen.dart' show kDemoData;
import 'language_sheet.dart';
import 'welcome_screen.dart';

// Figma colours specific to this screen.
const _amber500 = Color(0xFFF5950A);
const _blue700 = Color(0xFF1E3C7E);
const _rowShadow = BoxShadow(color: Color(0x0D000000), offset: Offset(1, 2));

/// Account tab: profile header, three counters and the settings list.
/// Layout follows the Figma "Profile" frame; language and sign-out are real.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  Future<AuthUser?>? _user;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Local read of the saved session; never throws.
    _user ??= AuthScope.of(context).restoreSession();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = LocaleScope.of(context).locale;
    final orders = SampleData(l).orders;
    final done = orders.where((o) => o.status == OrderStatus.done).length;
    final ongoing = orders
        .where(
          (o) =>
              o.status != OrderStatus.done && o.status != OrderStatus.cancelled,
        )
        .length;
    final warranties = kDemoData ? 1 : 0;

    return ColoredBox(
      color: AppColors.backgroundSecondary,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              FutureBuilder<AuthUser?>(
                future: _user,
                builder: (context, snap) =>
                    _Header(email: snap.data?.email ?? ''),
              ),
              // The counters straddle the bottom edge of the blue header.
              Padding(
                padding: EdgeInsets.only(top: 197),
                child: FadeSlideIn(
                  index: 1,
                  child: _Counters(
                    completed: done,
                    ongoing: ongoing,
                    warranties: warranties,
                  ),
                ),
              ),
            ],
          ),
          // Header (265) + overhanging cards (106) leaves a 72pt gap below.
          SizedBox(height: 72),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                FadeSlideIn(
                  index: 2,
                  child: _SettingRow(
                    title: l.languageTitle,
                    subtitle: languageLabel(context, locale),
                    icon: Icons.language_rounded,
                    trailing: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 27,
                      color: AppColors.ink,
                    ),
                    bordered: true,
                    onTap: () => showLanguageSheet(context),
                  ),
                ),
                SizedBox(height: 12),
                FadeSlideIn(
                  index: 3,
                  child: _ThemeRow(
                    title: l.appearanceTitle,
                    onTap: () => showMsg(
                      context,
                      l.comingSoonTab(l.appearanceTitle),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                FadeSlideIn(
                  index: 4,
                  child: _SettingRow(
                    title: l.myCurrentLocation,
                    icon: Icons.location_on_outlined,
                    bordered: true,
                    onTap: () => showMsg(
                      context,
                      l.comingSoonTab(l.myCurrentLocation),
                    ),
                  ),
                ),
                SizedBox(height: 12),
                FadeSlideIn(
                  index: 5,
                  child: _SettingRow(
                    title: l.supportAndHelp,
                    icon: Icons.help_outline_rounded,
                    bordered: true,
                    trailing: Icon(
                      Icons.chevron_left_rounded,
                      size: 24,
                      color: AppColors.ink,
                      textDirection: TextDirection.ltr,
                    ),
                    onTap: () =>
                        showMsg(context, l.comingSoonTab(l.supportAndHelp)),
                  ),
                ),
                SizedBox(height: 24),
                FadeSlideIn(
                  index: 6,
                  child: _LogoutButton(
                    label: l.logout,
                    onTap: () => _signOut(context),
                  ),
                ),
                SizedBox(height: 24),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String email;
  const _Header({required this.email});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final initial = email.isEmpty ? '' : String.fromCharCode(email.runes.first);
    return Container(
      height: 265,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsetsDirectional.fromSTEB(16, 18, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l.navAccount,
                style: TextStyle(
                  fontSize: 18,
                  height: 30 / 18,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              SizedBox(height: 14),
              Row(
                children: [
                  _InitialAvatar(initial: initial),
                  SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      email,
                      textDirection: TextDirection.ltr,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        height: 24 / 14,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  Pressable(
                    onTap: () =>
                        showMsg(context, l.comingSoonTab(l.editProfile)),
                    child: Container(
                      width: 84,
                      height: 32,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: AppColors.blue100),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.edit_outlined, size: 14, color: Colors.white),
                          SizedBox(width: 10),
                          Text(
                            l.editProfile,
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
                ],
              ),
            ],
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
  Widget build(BuildContext context) => SizedBox(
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
          child: initial.isEmpty
              ? Icon(Icons.person_rounded, size: 34, color: AppColors.navy)
              : Text(
                  initial.toUpperCase(),
                  style: TextStyle(
                    fontSize: 32,
                    height: 1.1,
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
        ),
        PositionedDirectional(
          end: 0,
          bottom: 2,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: Color(0xFF10B981),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: SizedBox(width: 16, height: 16),
          ),
        ),
      ],
    ),
  );
}

class _Counters extends StatelessWidget {
  final int completed, ongoing, warranties;
  const _Counters({
    required this.completed,
    required this.ongoing,
    required this.warranties,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 8),
      // Equal-height cards that grow with the content (large text, Arabic).
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _CounterCard(
                value: completed,
                label: l.counterCompleted,
                icon: Icons.check_circle_outline_rounded,
                iconBg: Color(0xFFECFDF5),
                iconFg: Color(0xFF059669),
                height: 106,
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _CounterCard(
                value: ongoing,
                label: l.counterOngoing,
                icon: Icons.schedule_rounded,
                iconBg: Color(0xFFEFF6FF),
                iconFg: Color(0xFF2563EB),
              ),
            ),
            SizedBox(width: 10),
            Expanded(
              child: _CounterCard(
                value: warranties,
                label: l.counterWarranties,
                icon: Icons.shield_outlined,
                iconBg: Color(0xFFFFFBEB),
                iconFg: Color(0xFFF59E0B),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CounterCard extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color iconBg, iconFg;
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
  Widget build(BuildContext context) => Container(
    constraints: BoxConstraints(minHeight: height),
    padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: [
        BoxShadow(color: AppColors.slate400, offset: Offset(0, 4), blurRadius: 4),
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
        // Counts up from zero on first display.
        TweenAnimationBuilder<int>(
          tween: IntTween(begin: 0, end: value),
          duration: reduceMotion(context)
              ? Duration.zero
              : Duration(milliseconds: 600),
          curve: Curves.easeOutCubic,
          builder: (context, v, _) => Text(
            '$v',
            style: TextStyle(
              fontSize: 24,
              height: 38 / 24,
              fontWeight: FontWeight.w700,
              color: _blue700,
            ),
          ),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            height: 24 / 14,
            color: AppColors.slate600,
          ),
        ),
      ],
    ),
  );
}

/// White 71pt row: 40pt icon tile, title (+ optional grey subtitle) and an
/// optional trailing widget at the end side.
class _SettingRow extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? trailing;
  final bool bordered;
  final VoidCallback onTap;

  const _SettingRow({
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.trailing,
    this.bordered = false,
  });

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      height: 71,
      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: bordered ? Border.all(color: AppColors.blue100) : null,
        boxShadow: [_rowShadow],
      ),
      child: Row(
        children: [
          _IconTile(icon: icon),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    height: 24 / 14,
                    color: Colors.black,
                  ),
                ),
                if (subtitle != null)
                  Text(
                    subtitle!,
                    style: TextStyle(
                      fontSize: 14,
                      height: 24 / 14,
                      color: AppColors.slate400,
                    ),
                  ),
              ],
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    ),
  );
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
  final String title;
  final VoidCallback onTap;
  const _ThemeRow({required this.title, required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      height: 71,
      padding: EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        boxShadow: [_rowShadow],
      ),
      child: Row(
        children: [
          _IconTile(icon: Icons.format_paint_outlined),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              title,
              style: TextStyle(fontSize: 14, height: 24 / 14, color: Colors.black),
            ),
          ),
          _ThemeSwitch(),
        ],
      ),
    ),
  );
}

class _ThemeSwitch extends StatelessWidget {
  const _ThemeSwitch();

  @override
  Widget build(BuildContext context) => Container(
    width: 58,
    height: 30,
    padding: EdgeInsets.all(2),
    alignment: AlignmentDirectional.centerEnd,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(9999),
      border: Border.all(color: AppColors.slate200),
      gradient: LinearGradient(
        begin: AlignmentDirectional.topStart,
        end: AlignmentDirectional.bottomEnd,
        colors: [Color(0xFFFEF9C3), Color(0xFFE0F2FE)],
      ),
      boxShadow: [
        BoxShadow(color: Color(0x140F172A), offset: Offset(0, 4), blurRadius: 6),
      ],
    ),
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(color: Color(0x290F172A), offset: Offset(0, 2), blurRadius: 3),
        ],
      ),
      child: SizedBox(
        width: 26,
        height: 26,
        child: Icon(Icons.wb_sunny_outlined, size: 16, color: Color(0xFFF59E0B)),
      ),
    ),
  );
}

class _LogoutButton extends StatelessWidget {
  final String label;
  final VoidCallback onTap;
  const _LogoutButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    child: Container(
      height: 42,
      decoration: BoxDecoration(
        color: Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Color(0xFFDC2626)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              height: 24 / 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFFB91C1C),
            ),
          ),
          SizedBox(width: 8),
          Icon(Icons.logout_rounded, size: 16, color: Color(0xFFB91C1C)),
        ],
      ),
    ),
  );
}

/// Clears the saved session and returns to the welcome screen.
Future<void> _signOut(BuildContext context) async {
  final auth = AuthScope.of(context);
  final navigator = Navigator.of(context);
  await auth.logout();
  unawaited(
    navigator.pushAndRemoveUntil(appRoute(const WelcomeScreen()), (_) => false),
  );
}
