import 'dart:async';

import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../core/security/text_sanitizer.dart';
import '../data/data.dart';
import '../core/emergency/dialer.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'report_screen.dart';
import 'technicians_screen.dart';

abstract class _Entry {
  final DateTime at = DateTime.now();
}

class _TextEntry extends _Entry {
  final String text;
  final bool fromUser;
  _TextEntry(this.text, {required this.fromUser});
}

class _DiagnosisEntry extends _Entry {
  final Diagnosis diagnosis;
  _DiagnosisEntry(this.diagnosis);
}

class AiChatScreen extends StatefulWidget {
  final String? userName;
  const AiChatScreen({super.key, this.userName});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _scaffold = GlobalKey<ScaffoldState>();
  final _entries = <_Entry>[];
  bool _typing = false;
  Timer? _replyTimer;

  @override
  void initState() {
    super.initState();
  }

  _TextEntry _welcome() => _TextEntry(
    context.l10n.assistantWelcome(
      widget.userName ?? context.l10n.defaultUserName,
    ),
    fromUser: false,
  );

  bool _welcomed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_welcomed) return;
    _welcomed = true;
    _entries.add(_welcome());
  }

  void _send() {
    final text = sanitizeChatText(_input.text);
    if (text.isEmpty || _typing) return;
    setState(() {
      _entries.add(_TextEntry(text, fromUser: true));
      _typing = true;
    });
    _input.clear();
    _toBottom();
    // TODO: replace with the real diagnosis API call.
    _replyTimer = Timer(const Duration(milliseconds: 1500), () {
      if (!mounted) return;
      setState(() {
        _typing = false;
        _entries.add(_DiagnosisEntry(SampleData(context.l10n).diagnose(text)));
      });
      _toBottom();
    });
  }

  void _toBottom() => WidgetsBinding.instance.addPostFrameCallback((_) {
    if (!mounted || !_scroll.hasClients) return;
    final end = _scroll.position.maxScrollExtent;
    if (reduceMotion(context)) {
      _scroll.jumpTo(end);
    } else {
      _scroll.animateTo(
        end,
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    }
  });

  void _newChat() {
    _replyTimer?.cancel();
    setState(() {
      _typing = false;
      _entries
        ..clear()
        ..add(_welcome());
    });
  }

  void _resolved() {
    setState(
      () => _entries.add(
        _TextEntry(context.l10n.assistantResolved, fromUser: false),
      ),
    );
    _toBottom();
  }

  void _openReport() => Navigator.of(context).push(appRoute(const ReportScreen()));
  void _openTechnicians() =>
      Navigator.of(context).push(appRoute(const TechniciansScreen()));

  @override
  void dispose() {
    _replyTimer?.cancel();
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffold,
      backgroundColor: AppColors.backgroundSecondary,
      drawer: _HistoryDrawer(
        onNewChat: () {
          Navigator.of(context).pop();
          _newChat();
        },
      ),
      body: SafeArea(
        child: Column(
          children: [
            _Header(onMenu: () => _scaffold.currentState?.openDrawer()),
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsetsDirectional.fromSTEB(14, 14, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final e in _entries)
                      FadeSlideIn(
                        key: ObjectKey(e),
                        dy: 12,
                        child: e is _TextEntry
                            ? _Bubble(e)
                            : _DiagnosisView(
                                (e as _DiagnosisEntry).diagnosis,
                                onResolved: _resolved,
                                onReport: _openReport,
                                onTech: _openTechnicians,
                              ),
                      ),
                    if (_typing) const FadeSlideIn(child: _TypingBubble()),
                  ],
                ),
              ),
            ),
            _InputBar(controller: _input, onSend: _send, enabled: !_typing),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final VoidCallback onMenu;
  const _Header({required this.onMenu});

  Widget _box(IconData icon, VoidCallback onTap, {TextDirection? dir}) =>
      Pressable(
        onTap: onTap,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.slate100,
            borderRadius: BorderRadius.circular(12),
          ),
          // Arrows keep pointing left like the design, even in RTL.
          child: Icon(icon, size: 20, color: AppColors.primary, textDirection: dir),
        ),
      );

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(17, 14, 19, 14),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: const Color(0x750E7C86)),
      borderRadius: const BorderRadius.vertical(
        top: Radius.circular(5),
        bottom: Radius.circular(17),
      ),
    ),
    child: Row(
      children: [
        Container(
          width: 46,
          height: 46,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.white,
            border: Border.all(color: AppColors.ink, width: 1.5),
          ),
          clipBehavior: Clip.antiAlias,
          child: Image.asset(
            'assets/images/assistant_bot.png',
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                const Icon(Icons.smart_toy_rounded, color: AppColors.primary, size: 26),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.assistantTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 16,
                  height: 1.5,
                  color: Colors.black,
                ),
              ),
              Row(
                children: [
                  Container(
                    width: 9,
                    height: 9,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.okGreen,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    context.l10n.assistantReady,
                    style: const TextStyle(fontSize: 14, height: 1.5, color: Colors.black),
                  ),
                ],
              ),
            ],
          ),
        ),
        _box(Icons.menu_rounded, onMenu),
        const SizedBox(width: 13),
        _box(
          Icons.chevron_left_rounded,
          () => Navigator.of(context).maybePop(),
          dir: TextDirection.ltr,
        ),
      ],
    ),
  );
}

String _fmt(BuildContext c, DateTime t) => TimeOfDay.fromDateTime(t).format(c);

class _Bubble extends StatelessWidget {
  final _TextEntry e;
  const _Bubble(this.e);

  @override
  Widget build(BuildContext context) {
    final user = e.fromUser;
    return Align(
      alignment: user
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: math.min(280, MediaQuery.sizeOf(context).width * 0.72),
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          // Figma: 16pt side padding, 12pt radii with a 4pt "tail" corner.
          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 8),
          decoration: BoxDecoration(
            color: user ? AppColors.chatBlue : AppColors.chatTeal,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(user ? 12 : 4),
              topEnd: Radius.circular(user ? 4 : 12),
              bottomStart: const Radius.circular(12),
              bottomEnd: const Radius.circular(12),
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            // `end` keeps the bubble shrink-wrapped; time sits on the end edge.
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                e.text,
                style: const TextStyle(color: Colors.white, fontSize: 14, height: 24 / 14),
              ),
              Text(
                _fmt(context, e.at),
                style: const TextStyle(color: Colors.white, fontSize: 14, height: 20 / 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  const _TypingBubble();
  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1000),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (reduceMotion(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Align(
    alignment: AlignmentDirectional.centerStart,
    child: Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.chatTeal,
        borderRadius: BorderRadius.circular(14),
      ),
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, __) => Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < 3; i++)
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 2.5),
                width: 8,
                height: 8,
                transform: Matrix4.translationValues(
                  0,
                  -4 * _wave((_c.value - i * 0.16) % 1.0),
                  0,
                ),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.white.withAlpha(
                    (140 + 115 * _wave((_c.value - i * 0.16) % 1.0)).round(),
                  ),
                ),
              ),
          ],
        ),
      ),
    ),
  );

  // 0 -> 1 -> 0 bump during the first half of the cycle.
  double _wave(double t) => t < 0.5 ? Curves.easeInOut.transform(t * 2) : 0;
}

class _DiagnosisView extends StatelessWidget {
  final Diagnosis d;
  final VoidCallback onResolved, onReport, onTech;
  const _DiagnosisView(
    this.d, {
    required this.onResolved,
    required this.onReport,
    required this.onTech,
  });

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = d.severity;
    final st = _SevStyle.of(s);
    final label = switch (s) {
      Severity.simple => l.severitySimple,
      Severity.complex => l.severityComplex,
      Severity.danger => l.severityDanger,
    };
    final arabic = Localizations.localeOf(context).languageCode == 'ar';
    String digit(int n) => arabic
        ? String.fromCharCodes('$n'.codeUnits.map((c) => c - 0x30 + 0x0660))
        : '$n';

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: _SeverityChip(prefix: l.severityPrefix, label: label, st: st),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(17),
            decoration: BoxDecoration(
              color: AppColors.chatTeal,
              // Figma: 16pt corners except a 2pt top-end corner.
              borderRadius: const BorderRadiusDirectional.only(
                topStart: Radius.circular(16),
                topEnd: Radius.circular(2),
                bottomStart: Radius.circular(16),
                bottomEnd: Radius.circular(16),
              ),
              border: Border.all(color: const Color(0xCCE2E8F0)),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x0D000000),
                  blurRadius: 30,
                  spreadRadius: -4,
                  offset: Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: st.cardIconBg,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: Icon(
                          s == Severity.simple
                              ? Icons.handyman_outlined
                              : Icons.warning_amber_rounded,
                          size: 16,
                          color: st.cardIconFg,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        d.heading,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          height: 20 / 14,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 11),
                Container(height: 1, color: AppColors.slate100),
                const SizedBox(height: 14),
                for (var i = 0; i < d.steps.length; i++)
                  FadeSlideIn(
                    index: i + 1,
                    dy: 8,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: st.badgeBg,
                              border: Border.all(color: st.badgeBorder),
                            ),
                            child: Text(
                              digit(i + 1),
                              style: TextStyle(
                                color: st.badgeText,
                                fontWeight: FontWeight.w700,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              d.steps[i],
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                height: 19.5 / 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                if (s == Severity.simple) ...[
                  Container(height: 1, color: AppColors.slate100),
                  const SizedBox(height: 11),
                  Row(
                    children: [
                      const Icon(Icons.info_rounded, size: 16, color: Color(0xFFF59E0B)),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          d.note,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            height: 19.5 / 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else
                  Container(
                    padding: const EdgeInsets.all(11),
                    decoration: BoxDecoration(
                      color: st.warnBg,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: st.warnBorder),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 2),
                          child: Icon(
                            Icons.warning_rounded,
                            size: 16,
                            color: st.warnIcon,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            d.note,
                            style: TextStyle(
                              color: st.warnText,
                              fontSize: 11,
                              height: 17.88 / 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              s == Severity.simple
                  ? l.assistantResultQuestion
                  : l.recommendedStep,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.slate400,
              ),
            ),
          ),
          const SizedBox(height: 10),
          _actions(context, s),
        ],
      ),
    );
  }

  Widget _btn(
    String label,
    IconData icon,
    VoidCallback onTap, {
    required Color fg,
    Color? bg,
    Color? border,
  }) => PressScale(
    child: SizedBox(
      height: 44,
      child: FilledButton.icon(
        onPressed: onTap,
        icon: Icon(icon, size: 18),
        label: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
        ),
        style: FilledButton.styleFrom(
          foregroundColor: fg,
          backgroundColor: bg ?? Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: border == null ? BorderSide.none : BorderSide(color: border),
          ),
        ),
      ),
    ),
  );

  Widget _actions(BuildContext context, Severity s) {
    final List<Widget> two = switch (s) {
      Severity.simple => [
        _btn(
          context.l10n.actionResolved,
          Icons.check_rounded,
          onResolved,
          fg: Colors.white,
          bg: AppColors.okGreen,
        ),
        _btn(
          context.l10n.actionPrepareReport,
          Icons.description_outlined,
          onReport,
          fg: AppColors.primary,
          bg: Colors.white,
          border: AppColors.primary,
        ),
      ],
      Severity.complex => [
        _btn(
          context.l10n.actionRequestTechNow,
          Icons.call_rounded,
          onTech,
          fg: Colors.white,
          bg: const Color(0xFF4F46E5),
        ),
        _btn(
          context.l10n.actionPrepareFullReport,
          Icons.description_outlined,
          onReport,
          fg: AppColors.primary,
          bg: Colors.white,
          border: AppColors.primary,
        ),
      ],
      Severity.danger => [
        _btn(
          context.l10n.actionEmergencyTech,
          Icons.call_rounded,
          onTech,
          fg: Colors.white,
          bg: AppColors.danger,
        ),
        Builder(
          builder: (c) => _btn(
            context.l10n.actionCivilDefense,
            Icons.local_fire_department_outlined,
            () async {
              final l = context.l10n;
              final placed = await dial(civilDefenseNumber);
              // If the dialer cannot open, show the number so the user can call.
              if (!placed && c.mounted) {
                showMsg(c, l.civilDefenseDialFailed(civilDefenseNumber));
              }
            },
            fg: AppColors.danger,
            border: AppColors.danger,
          ),
        ),
      ],
    };
    return Row(
      children: [
        Expanded(child: two[0]),
        const SizedBox(width: 8),
        Expanded(child: two[1]),
      ],
    );
  }
}

class _InputBar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onSend;
  final bool enabled;
  const _InputBar({
    required this.controller,
    required this.onSend,
    required this.enabled,
  });

  @override
  Widget build(BuildContext context) => Container(
    // Figma: white at 90% with a hairline top border.
    padding: const EdgeInsetsDirectional.fromSTEB(14, 15, 14, 14),
    decoration: const BoxDecoration(
      color: Color(0xE6FFFFFF),
      border: Border(top: BorderSide(color: Color(0xE6E2E8F0))),
    ),
    child: Container(
      padding: const EdgeInsetsDirectional.fromSTEB(9, 7, 9, 7),
      decoration: BoxDecoration(
        color: AppColors.slate100,
        borderRadius: BorderRadius.circular(9999),
        border: Border.all(color: const Color(0xE6E2E8F0)),
      ),
      child: Row(
        children: [
          const Icon(Icons.photo_camera_outlined, size: 20, color: AppColors.slate500),
          const SizedBox(width: 12),
          const Icon(Icons.mic_none_rounded, size: 20, color: AppColors.slate500),
          const SizedBox(width: 6),
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => onSend(),
              style: const TextStyle(fontSize: 14),
              decoration: InputDecoration(
                hintText: context.l10n.assistantInputHint,
                hintStyle: const TextStyle(color: AppColors.slate400, fontSize: 12),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          PressScale(
            child: Material(
              color: AppColors.ink,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: enabled ? onSend : null,
                child: const SizedBox(
                  width: 36,
                  height: 36,
                  child: Icon(Icons.send_rounded, color: Colors.white, size: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

// ---- severity visuals (Figma "moderate" frame; the other two follow it) ----

class _SevStyle {
  final Color chipBg, chipBorder, pillBg, pillText, iconBg, label;
  final IconData chipIcon;
  final Color cardIconBg, cardIconFg;
  final Color badgeBg, badgeBorder, badgeText;
  final Color warnBg, warnBorder, warnText, warnIcon;
  const _SevStyle({
    required this.chipBg,
    required this.chipBorder,
    required this.pillBg,
    required this.pillText,
    required this.iconBg,
    required this.label,
    required this.chipIcon,
    required this.cardIconBg,
    required this.cardIconFg,
    required this.badgeBg,
    required this.badgeBorder,
    required this.badgeText,
    required this.warnBg,
    required this.warnBorder,
    required this.warnText,
    required this.warnIcon,
  });

  static _SevStyle of(Severity s) => switch (s) {
    Severity.simple => const _SevStyle(
      chipBg: Color(0xFFECFDF5),
      chipBorder: Color(0xFFA7F3D0),
      pillBg: Color(0xFFBBF7D0),
      pillText: Color(0xFF15803D),
      iconBg: Color(0xFF10B981),
      label: Color(0xFF064E3B),
      chipIcon: Icons.verified_user_outlined,
      cardIconBg: Color(0xFFEEF2FF),
      cardIconFg: Color(0xFF4F46E5),
      badgeBg: Color(0xFFEEF2FF),
      badgeBorder: Color(0xFFC7D2FE),
      badgeText: Color(0xFF4F46E5),
      warnBg: Color(0xCCFFFBEB),
      warnBorder: Color(0xCCF1F5F9),
      warnText: Color(0xFF92400E),
      warnIcon: Color(0xFFD97706),
    ),
    Severity.complex => const _SevStyle(
      chipBg: Color(0xFFFFFBEB),
      chipBorder: Color(0xCCFCD34D),
      pillBg: Color(0xCCFEF3C7),
      pillText: Color(0xFFB45309),
      iconBg: Color(0xFFF59E0B),
      label: Color(0xFF78350F),
      chipIcon: Icons.warning_amber_rounded,
      cardIconBg: Color(0xFFFFFBEB),
      cardIconFg: Color(0xFFD97706),
      badgeBg: Color(0xFFFFFBEB),
      badgeBorder: Color(0xCCFDE68A),
      badgeText: Color(0xFFB45309),
      warnBg: Color(0xCCFFFBEB),
      warnBorder: Color(0xCCF1F5F9),
      warnText: Color(0xFF92400E),
      warnIcon: Color(0xFFD97706),
    ),
    Severity.danger => const _SevStyle(
      chipBg: Color(0xFFFFF1F2),
      chipBorder: Color(0xFFFECDD3),
      pillBg: Color(0xFFFFE4E6),
      pillText: Color(0xFF9F1239),
      iconBg: Color(0xFFE11D48),
      label: Color(0xFF881337),
      chipIcon: Icons.warning_amber_rounded,
      cardIconBg: Color(0xFFFFF1F2),
      cardIconFg: Color(0xFFE11D48),
      badgeBg: Color(0xFFFFF1F2),
      badgeBorder: Color(0xFFFECDD3),
      badgeText: Color(0xFF9F1239),
      warnBg: Color(0xFFE8E5E7),
      warnBorder: Color(0xFFF1EEF0),
      warnText: Color(0xFF9F1239),
      warnIcon: Color(0xFFE11D48),
    ),
  };
}

/// "<prefix> <pill>": 13x7 padding, 8pt gaps, 12pt bold text, 20pt icon disc.
class _SeverityChip extends StatelessWidget {
  final String prefix, label;
  final _SevStyle st;
  const _SeverityChip({
    required this.prefix,
    required this.label,
    required this.st,
  });

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: st.chipBg,
      borderRadius: BorderRadius.circular(9999),
      border: Border.all(color: st.chipBorder),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(color: st.iconBg, shape: BoxShape.circle),
            child: SizedBox(
              width: 20,
              height: 20,
              child: Icon(st.chipIcon, size: 14, color: Colors.white),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            prefix,
            style: TextStyle(
              fontSize: 12,
              height: 16 / 12,
              fontWeight: FontWeight.w700,
              letterSpacing: -0.3,
              color: st.label,
            ),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: st.pillBg,
                borderRadius: BorderRadius.circular(6),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 12,
                    height: 16 / 12,
                    fontWeight: FontWeight.w700,
                    color: st.pillText,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

class _HistoryDrawer extends StatelessWidget {
  final VoidCallback onNewChat;
  const _HistoryDrawer({required this.onNewChat});

  @override
  Widget build(BuildContext context) => Drawer(
    backgroundColor: Colors.white,
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 4),
            child: Row(
              children: [
                const Icon(Icons.auto_awesome, color: AppColors.chatBlue),
                const SizedBox(width: 8),
                Text(
                  context.l10n.assistantTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.search_rounded),
                  onPressed: () =>
                      showMsg(context, context.l10n.comingSoonSearchChats),
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded),
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 16, 12),
            child: PrimaryButton(
              context.l10n.newChat,
              icon: Icons.edit_outlined,
              onPressed: onNewChat,
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                for (final g in SampleData(context.l10n).history) ...[
                  Padding(
                    padding: const EdgeInsets.only(top: 10, bottom: 8),
                    child: Text(
                      g.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  for (final item in g.items)
                    Pressable(
                      onTap: () =>
                          showMsg(context, context.l10n.comingSoonOpenChat),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          border: Border.all(color: AppColors.line),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.chat_bubble_outline_rounded,
                              size: 16,
                              color: AppColors.navy,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                item.title,
                                style: const TextStyle(fontSize: 13.5),
                              ),
                            ),
                            Text(
                              item.time,
                              style: const TextStyle(
                                fontSize: 11.5,
                                color: AppColors.hint,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
