import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../core/auth/auth_api.dart';
import '../core/auth/auth_scope.dart';
import '../core/l10n/locale_controller.dart';
import '../data/data.dart';
import '../l10n/l10n.dart';
import '../loading.dart' show GearMark;
import '../theme.dart';
import '../widgets.dart';
import 'home_screen.dart' show kDemoData;
import 'language_sheet.dart';
import 'welcome_screen.dart';
import '../core/auth/auth_error_text.dart';
import 'change_password_screen.dart';

const _amber500 = Color(0xFFF5950A);
const _cardShadow = [
  BoxShadow(color: Color(0x0F0F172A), blurRadius: 18, offset: Offset(0, 6)),
];

/// Account tab: gradient profile header, three counters overlapping it, and
/// the settings in grouped cards. Language and sign-out are real.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  AuthUser? _current;
  bool _started = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    unawaited(_load(AuthScope.of(context)));
  }

  /// Shows the saved profile at once, then refreshes it from the server.
  Future<void> _load(AuthApi api) async {
    final saved = await api.restoreSession();
    if (!mounted) return;
    setState(() => _current = saved);
    if (saved == null) return;
    try {
      final fresh = await api.fetchProfile();
      if (mounted && fresh != null) setState(() => _current = fresh);
    } on ApiException {
      // If a refresh rejection cleared the saved session, leave the shell;
      // otherwise (offline / transient error) keep showing the cached profile.
      final stillSignedIn = await api.restoreSession();
      if (!mounted || stillSignedIn != null) return;
      unawaited(
        Navigator.of(context)
            .pushAndRemoveUntil(appRoute(const WelcomeScreen()), (_) => false),
      );
    }
  }

  Future<void> _handleSignOut() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _signOut(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _handleLogoutAll() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await _logoutAll(context);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final locale = LocaleScope.of(context).locale;
    final orders = kDemoData ? SampleData(l).orders : null;
    final done =
        orders?.where((o) => o.status == OrderStatus.done).length ?? 0;
    final ongoing = orders
            ?.where(
              (o) =>
                  o.status != OrderStatus.done &&
                  o.status != OrderStatus.cancelled,
            )
            .length ??
        0;
    const warranties = kDemoData ? 1 : 0;
    final headerHeight = MediaQuery.paddingOf(context).top + 204;

    return ColoredBox(
      color: AppColors.backgroundSecondary,
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              _Header(
                height: headerHeight,
                email: _current?.email ?? '',
                name: _current?.fullName ?? '',
              ),
              // The counters straddle the bottom edge of the header.
              Padding(
                padding: EdgeInsets.only(top: headerHeight - 52),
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
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              children: [
                FadeSlideIn(
                  index: 2,
                  child: _Group(
                    children: [
                      _Row(
                        title: l.languageTitle,
                        subtitle: languageLabel(context, locale),
                        icon: Icons.language_rounded,
                        trailing: const _Chevron(),
                        onTap: () => showLanguageSheet(context),
                      ),
                      _Row(
                        title: l.appearanceTitle,
                        icon: Icons.palette_outlined,
                        trailing: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.wb_sunny_outlined,
                              size: 18,
                              color: _amber500,
                            ),
                            SizedBox(width: 8),
                            _Chevron(),
                          ],
                        ),
                        onTap: () =>
                            showMsg(context, l.comingSoonTab(l.appearanceTitle)),
                      ),
                      _Row(
                        title: l.myCurrentLocation,
                        icon: Icons.location_on_outlined,
                        trailing: const _Chevron(),
                        onTap: () => showMsg(
                          context,
                          l.comingSoonTab(l.myCurrentLocation),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                FadeSlideIn(
                  index: 3,
                  child: _Group(
                    children: [
                      _Row(
                        title: l.supportAndHelp,
                        icon: Icons.help_outline_rounded,
                        trailing: const _Chevron(),
                        onTap: () =>
                            showMsg(context, l.comingSoonTab(l.supportAndHelp)),
                      ),
                    ],
                  ),
                ),
                if (_current != null) ...[
                  const SizedBox(height: 14),
                  FadeSlideIn(
                    index: 3,
                    child: _Group(
                      children: [
                        _Row(
                          title: l.changePasswordTitle,
                          icon: Icons.lock_outline_rounded,
                          trailing: const _Chevron(),
                          onTap: () => Navigator.of(context).push(
                            appRoute<void>(
                              ChangePasswordScreen(email: _current!.email),
                            ),
                          ),
                        ),
                        _Row(
                          title: l.logoutAllTitle,
                          icon: Icons.devices_rounded,
                          trailing: const _Chevron(),
                          onTap: _busy ? () {} : _handleLogoutAll,
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                FadeSlideIn(
                  index: 4,
                  child: _LogoutButton(
                    label: l.logout,
                    onTap: _busy ? null : _handleSignOut,
                  ),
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
  final double height;
  final String email;
  final String name;
  const _Header({
    required this.height,
    required this.email,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final source = name.trim().isNotEmpty ? name.trim() : email;
    final initial = source.isEmpty
        ? ''
        : String.fromCharCode(source.runes.first).toUpperCase();
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(28)),
      child: Container(
        height: height,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [AppColors.primaryHover, AppColors.primary],
          ),
        ),
        child: Stack(
          children: [
            PositionedDirectional(
              top: -46,
              end: -42,
              child: GearMark(
                size: 190,
                color: Colors.white.withValues(alpha: 0.07),
              ),
            ),
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(20, 16, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      l.navAccount,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Row(
                      children: [
                        _Avatar(initial: initial),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (name.trim().isNotEmpty)
                                Text(
                                  name.trim(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    height: 1.3,
                                    fontWeight: FontWeight.w800,
                                    color: Colors.white,
                                  ),
                                ),
                              Text(
                                email,
                                textDirection: TextDirection.ltr,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: name.trim().isNotEmpty ? 13 : 16,
                                  height: 1.35,
                                  fontWeight: name.trim().isNotEmpty
                                      ? FontWeight.w500
                                      : FontWeight.w700,
                                  color: Colors.white.withValues(
                                    alpha: name.trim().isNotEmpty ? 0.85 : 1,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Pressable(
                          onTap: () =>
                              showMsg(context, l.comingSoonTab(l.editProfile)),
                          child: Container(
                            height: 36,
                            padding: const EdgeInsets.symmetric(horizontal: 14),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.16),
                              borderRadius: BorderRadius.circular(18),
                              border: Border.all(
                                color: Colors.white.withValues(alpha: 0.28),
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.edit_outlined,
                                  size: 16,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  l.editProfile,
                                  style: const TextStyle(
                                    fontSize: 13,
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
          ],
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  final String initial;
  const _Avatar({required this.initial});

  @override
  Widget build(BuildContext context) => Container(
    width: 76,
    height: 76,
    padding: const EdgeInsets.all(3),
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: _amber500,
      boxShadow: [
        BoxShadow(
          color: Color(0x33000000),
          blurRadius: 14,
          offset: Offset(0, 6),
        ),
      ],
    ),
    child: Container(
      alignment: Alignment.center,
      decoration: const BoxDecoration(shape: BoxShape.circle, color: Colors.white),
      child: initial.isEmpty
          ? const Icon(Icons.person_rounded, size: 36, color: AppColors.primary)
          : Text(
              initial,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
    ),
  );
}

class _Counters extends StatelessWidget {
  final int completed;
  final int ongoing;
  final int warranties;
  const _Counters({
    required this.completed,
    required this.ongoing,
    required this.warranties,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _Stat(
              value: completed,
              label: l.counterCompleted,
              icon: Icons.check_circle_outline_rounded,
              bg: const Color(0xFFE7F7EE),
              fg: const Color(0xFF16A34A),
            ),
            const SizedBox(width: 10),
            _Stat(
              value: ongoing,
              label: l.counterOngoing,
              icon: Icons.schedule_rounded,
              bg: const Color(0xFFE8EEFB),
              fg: AppColors.primary,
            ),
            const SizedBox(width: 10),
            _Stat(
              value: warranties,
              label: l.counterWarranties,
              icon: Icons.shield_outlined,
              bg: const Color(0xFFFFF4DC),
              fg: _amber500,
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final int value;
  final String label;
  final IconData icon;
  final Color bg;
  final Color fg;
  const _Stat({
    required this.value,
    required this.label,
    required this.icon,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: _cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(shape: BoxShape.circle, color: bg),
            child: Icon(icon, size: 18, color: fg),
          ),
          const SizedBox(height: 10),
          CountUp(
            value,
            style: const TextStyle(
              fontSize: 24,
              height: 1.1,
              fontWeight: FontWeight.w800,
              color: AppColors.navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 11.5,
              height: 1.25,
              color: AppColors.slate500,
            ),
          ),
        ],
      ),
    ),
  );
}

/// Rows share one rounded card, separated by hairlines (inset grouped list).
class _Group extends StatelessWidget {
  final List<Widget> children;
  const _Group({required this.children});

  @override
  Widget build(BuildContext context) => Container(
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      boxShadow: _cardShadow,
    ),
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            const Divider(
              height: 1,
              thickness: 1,
              indent: 68,
              color: AppColors.slate100,
            ),
          children[i],
        ],
      ],
    ),
  );
}

class _Row extends StatelessWidget {
  final String title;
  final String? subtitle;
  final IconData icon;
  final Widget? trailing;
  final VoidCallback onTap;
  const _Row({
    required this.title,
    required this.icon,
    required this.onTap,
    this.subtitle,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) => Material(
    color: Colors.transparent,
    child: InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.actionSubtle,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, size: 20, color: AppColors.primary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.ink,
                    ),
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.slate500,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) trailing!,
          ],
        ),
      ),
    ),
  );
}

/// Points towards the end of the line in both reading directions.
class _Chevron extends StatelessWidget {
  const _Chevron();

  @override
  Widget build(BuildContext context) => Icon(
    Directionality.of(context) == TextDirection.rtl
        ? Icons.chevron_left_rounded
        : Icons.chevron_right_rounded,
    size: 22,
    color: AppColors.slate400,
  );
}

class _LogoutButton extends StatelessWidget {
  final String label;
  final VoidCallback? onTap;
  const _LogoutButton({required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => Material(
    color: AppColors.errorBg,
    borderRadius: BorderRadius.circular(16),
    child: InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Opacity(
        opacity: onTap == null ? 0.6 : 1,
        child: Container(
        height: 52,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF6CACA)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.logout_rounded, size: 20, color: AppColors.danger),
            const SizedBox(width: 10),
            Text(
              label,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.danger,
              ),
            ),
          ],
        ),
      ),
    ),
    ),
  );
}

Future<void> _signOut(BuildContext context) async {
  final auth = AuthScope.of(context);
  final navigator = Navigator.of(context);
  await auth.logout();
  unawaited(
    navigator.pushAndRemoveUntil(appRoute(const WelcomeScreen()), (_) => false),
  );
}

Future<void> _logoutAll(BuildContext context) async {
  final l = context.l10n;
  final auth = AuthScope.of(context);
  final navigator = Navigator.of(context);
  final confirmed = await showAppDialog<bool>(
    context,
    (ctx) => AlertDialog(
      title: Text(l.logoutAllTitle),
      content: Text(l.logoutAllBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(l.dialogCancel),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            l.logoutAllConfirm,
            style: const TextStyle(color: AppColors.danger),
          ),
        ),
      ],
    ),
  );
  if (confirmed != true) return;
  try {
    await auth.logoutAll();
  } on ApiException catch (e) {
    if (context.mounted) showMsg(context, authErrorText(l, e));
    return;
  }
  unawaited(
    navigator.pushAndRemoveUntil(appRoute(const WelcomeScreen()), (_) => false),
  );
}
