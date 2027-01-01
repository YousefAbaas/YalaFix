import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import '../art.dart';
import 'ai_chat_screen.dart';
import 'messages_screen.dart';
import 'technicians_screen.dart';

/// Sample requests are shown only with `--dart-define=DEMO_DATA=true`;
/// release builds show the real empty state.
const bool kDemoData = bool.fromEnvironment('DEMO_DATA');

class _Request {
  final String title, date;
  final bool done;
  const _Request(this.title, this.date, this.done);
}

// Figma colours specific to this screen.
const _bodyGrey = Color(0xFF444650);
const _greenBadgeBg = Color(0xFFECFDF5);
const _greenText = Color(0xFF047857);

/// Home tab. Hosted by [MainShell] (which provides the Scaffold + nav bar).
/// Layout, sizes and colours follow the Figma "Home" frame.
class HomeScreen extends StatelessWidget {
  final String? userName;
  const HomeScreen({super.key, this.userName});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final requests = kDemoData
        ? [
            _Request(l.sampleRequestMicrowave, '30/5/2026', true),
            _Request(l.sampleRequestHeater, '30/5/2026', false),
          ]
        : <_Request>[];
    final given = userName;
    final name = (given == null || given.isEmpty) ? l.defaultUserName : given;

    final blocks = <Widget>[
      _Header(name: name),
      const SizedBox(height: 10),
      _DiagnosisBanner(
        onDiagnose: () =>
            Navigator.of(context).push(appRoute(AiChatScreen(userName: name))),
        onInstant: () =>
            Navigator.of(context).push(appRoute(const TechniciansScreen())),
      ),
      _SectionHeader(
        title: l.latestOngoingRequests,
        onMore: () => showMsg(context, l.comingSoonTab(l.viewMore)),
      ),
      if (requests.isEmpty)
        _EmptyCard(l.noRequests)
      else
        for (final r in requests) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: Pressable(
              onTap: () => showMsg(context, l.comingSoonRequestDetails),
              child: _RequestCard(request: r),
            ),
          ),
          const SizedBox(height: 12),
        ],
      if (requests.isNotEmpty) ...[
        _SectionHeader(
          title: l.latestActiveWarranty,
          onMore: () => showMsg(context, l.comingSoonTab(l.viewMore)),
        ),
        _WarrantyCard(
          device: l.sampleWarrantyItem,
          onMaintenance: () =>
              showMsg(context, l.comingSoonTab(l.requestMaintenance)),
          onDocument: () =>
              showMsg(context, l.comingSoonTab(l.viewWarrantyDocument)),
        ),
      ],
    ];

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.only(top: 10, bottom: 24),
        children: [
          for (var i = 0; i < blocks.length; i++)
            FadeSlideIn(index: i, child: blocks[i]),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final String name;
  const _Header({required this.name});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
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
                  l.greeting(name),
                  style: const TextStyle(
                    fontSize: 20,
                    height: 32 / 20,
                    fontWeight: FontWeight.w700,
                    color: Colors.black,
                  ),
                ),
                Text(
                  l.homeSubtitle,
                  style: const TextStyle(
                    fontSize: 12,
                    height: 22 / 12,
                    color: _bodyGrey,
                  ),
                ),
              ],
            ),
          ),
          _BellButton(
            onTap: () =>
                Navigator.of(context).push(appRoute(const NotificationsScreen())),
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
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      color: AppColors.slate200,
    ),
    clipBehavior: Clip.antiAlias,
    child: Image.asset(
      'assets/images/user_avatar.png',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) =>
          Icon(Icons.person, size: size * 0.6, color: AppColors.slate400),
    ),
  );
}

class _BellButton extends StatelessWidget {
  final VoidCallback onTap;
  const _BellButton({required this.onTap});

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: context.l10n.notificationsTitle,
    child: Pressable(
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
            Icon(
              Icons.notifications_none_rounded,
              size: 18,
              color: AppColors.primary,
            ),
            PositionedDirectional(
              top: 8,
              end: 9,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
                child: SizedBox(width: 6, height: 6),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

class _DiagnosisBanner extends StatelessWidget {
  final VoidCallback onDiagnose;
  final VoidCallback onInstant;
  const _DiagnosisBanner({required this.onDiagnose, required this.onInstant});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8),
          boxShadow: const [
            BoxShadow(
              color: AppColors.slate200,
              offset: Offset(5, 5),
              blurRadius: 5,
            ),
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
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: const Color(0xFFE6ECFF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const SizedBox(
                      width: 44,
                      height: 44,
                      child: Icon(
                        Icons.psychology_outlined,
                        size: 22,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.homeProblemTitle,
                          style: const TextStyle(
                            fontSize: 16,
                            height: 20 / 16,
                            fontWeight: FontWeight.w700,
                            color: Colors.black,
                          ),
                        ),
                        Text(
                          l.homeProblemBody,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 24 / 14,
                            color: AppColors.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _BannerButton(
                label: l.startNewDiagnosis,
                icon: Icons.auto_awesome,
                filled: true,
                onTap: onDiagnose,
              ),
              const SizedBox(height: 8),
              _BannerButton(
                label: l.requestInstantTechnician,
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
      onTap: onTap,
      child: Container(
        height: 43,
        decoration: BoxDecoration(
          color: filled ? AppColors.primary : Colors.white,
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
    );
  }
}

/// Section title on the start side, "view more" link on the end side.
class _SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback onMore;
  const _SectionHeader({required this.title, required this.onMore});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.fromSTEB(16, 32, 16, 16),
    child: Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              height: 24 / 14,
              fontWeight: FontWeight.w700,
              color: Colors.black,
            ),
          ),
        ),
        InkWell(
          onTap: onMore,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Directionality.of(context) == TextDirection.rtl
                      ? Icons.arrow_circle_left_outlined
                      : Icons.arrow_circle_right_outlined,
                  size: 16,
                  color: AppColors.ink,
                ),
                const SizedBox(width: 4),
                Text(
                  context.l10n.viewMore,
                  style: const TextStyle(
                    fontSize: 14,
                    height: 24 / 14,
                    color: AppColors.ink,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    ),
  );
}

/// Request row card: 4pt primary top border, status pill, date and link.
class _RequestCard extends StatelessWidget {
  final _Request request;
  const _RequestCard({required this.request});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final done = request.done;
    final bg = done ? const Color(0xFFBBF7D0) : AppColors.slate200;
    final fg = done ? const Color(0xFF08444A) : AppColors.navy;
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: Colors.white,
        child: Column(
          children: [
            Container(height: 4, color: AppColors.primary),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          request.title,
                          style: const TextStyle(
                            fontSize: 14,
                            height: 24 / 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: bg,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                done
                                    ? Icons.check_box_outlined
                                    : Icons.build_outlined,
                                size: 12,
                                color: fg,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                done ? l.statusDone : l.statusInProgress,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 24 / 14,
                                  color: fg,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        request.date,
                        style: const TextStyle(
                          fontSize: 14,
                          height: 24 / 14,
                          color: AppColors.slate400,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        l.viewDetails,
                        style: const TextStyle(
                          fontSize: 12,
                          height: 20 / 12,
                          color: AppColors.ink,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.open_in_full, size: 17, color: AppColors.ink),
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

/// Active-warranty card: green top bar, device header, validity and a
/// progress bar that fills in on entry, then the two actions.
class _WarrantyCard extends StatelessWidget {
  final String device;
  final VoidCallback onMaintenance;
  final VoidCallback onDocument;
  const _WarrantyCard({
    required this.device,
    required this.onMaintenance,
    required this.onDocument,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xCCE2E8F0)),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0D000000),
              blurRadius: 2,
              offset: Offset(0, 1),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(height: 4, color: const Color(0xFF15803D)),
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(17, 13, 17, 14),
                child: _WarrantyTitleRow(device: device),
              ),
              DecoratedBox(
                decoration: const BoxDecoration(
                  color: Color(0x99F8FAFC),
                  border: Border(top: BorderSide(color: AppColors.slate100)),
                ),
                child: Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(16, 13, 16, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          Text.rich(
                            TextSpan(
                              style: const TextStyle(fontSize: 12, height: 16 / 12),
                              children: [
                                TextSpan(
                                  text: l.warrantyValidUntil,
                                  style: const TextStyle(color: AppColors.slate600),
                                ),
                                const TextSpan(
                                  text: '30/5/2026',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF1E293B),
                                  ),
                                ),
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              child: Text(
                                l.sampleWarrantyRemaining,
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 16 / 11,
                                  fontWeight: FontWeight.w700,
                                  color: _greenText,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const _ProgressBar(fraction: 0.72),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _FooterButton(
                              label: l.viewWarrantyDocument,
                              icon: Icons.description_outlined,
                              filled: true,
                              onTap: onDocument,
                            ),
                          ),
                          const SizedBox(width: 8),
                          _FooterButton(
                            label: l.requestMaintenance,
                            filled: false,
                            onTap: onMaintenance,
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
      ),
    );
  }
}

class _WarrantyTitleRow extends StatelessWidget {
  final String device;
  const _WarrantyTitleRow({required this.device});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      DecoratedBox(
        decoration: BoxDecoration(
          color: _greenBadgeBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFD1FAE5)),
        ),
        child: const SizedBox(
          width: 48,
          height: 48,
          child: Icon(Icons.laptop_outlined, size: 24, color: _greenText),
        ),
      ),
      const SizedBox(width: 12),
      Text(
        device,
        style: const TextStyle(
          fontSize: 16,
          height: 22 / 16,
          fontWeight: FontWeight.w700,
          color: AppColors.ink,
        ),
      ),
      const SizedBox(width: 8),
      DecoratedBox(
        decoration: BoxDecoration(
          color: _greenBadgeBg,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: const Color(0x99A7F3D0)),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.check, size: 12, color: _greenText),
              const SizedBox(width: 4),
              Text(
                context.l10n.warrantyValid,
                style: const TextStyle(
                  fontSize: 10,
                  height: 15 / 10,
                  fontWeight: FontWeight.w700,
                  color: _greenText,
                ),
              ),
            ],
          ),
        ),
      ),
      const Spacer(),
      DecoratedBox(
        decoration: BoxDecoration(
          color: _greenBadgeBg,
          shape: BoxShape.circle,
          border: Border.all(color: const Color(0xFFA7F3D0)),
        ),
        child: const SizedBox(
          width: 28,
          height: 28,
          child: Icon(Icons.verified_user, size: 16, color: _greenText),
        ),
      ),
    ],
  );
}

/// 6pt track; the green fill grows in from the start side.
class _ProgressBar extends StatelessWidget {
  final double fraction;
  const _ProgressBar({required this.fraction});

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 6,
    child: DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.slate200,
        borderRadius: BorderRadius.circular(9999),
      ),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: fraction),
        duration: reduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 900),
        curve: Curves.easeInOutCubic,
        builder: (context, value, _) => FractionallySizedBox(
          alignment: AlignmentDirectional.centerStart,
          widthFactor: value,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: const Color(0xFF10B981),
              borderRadius: BorderRadius.circular(9999),
            ),
          ),
        ),
      ),
    ),
  );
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
      onTap: onTap,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: filled ? 12 : 13,
          vertical: filled ? 8 : 9,
        ),
        decoration: BoxDecoration(
          color: filled ? const Color(0xFF1E40AF) : Colors.white,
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
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                height: 16 / 12,
                fontWeight: FontWeight.w700,
                color: fg,
              ),
            ),
          ],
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
      child: SizedBox(
        height: 150,
        child: Center(child: EmptyState(text, compact: true)),
      ),
    ),
  );
}
