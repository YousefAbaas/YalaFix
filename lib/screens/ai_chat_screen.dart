import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../core/security/text_sanitizer.dart';
import '../data/data.dart';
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
      backgroundColor: const Color(0xFFF4F6FB),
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

  Widget _box(IconData icon, VoidCallback onTap) => Pressable(
    onTap: onTap,
    child: Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: AppColors.chatTeal.withAlpha(110)),
      ),
      child: Icon(icon, size: 20, color: AppColors.navy),
    ),
  );

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.fromSTEB(14, 10, 14, 10),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: AppColors.chatTeal.withAlpha(90)),
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
    ),
    child: Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: AppColors.chatBlue,
          ),
          child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 26),
        ),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.assistantTitle,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.okGreen,
                  ),
                ),
                const SizedBox(width: 5),
                Text(
                  context.l10n.assistantReady,
                  style: const TextStyle(fontSize: 12, color: AppColors.hint),
                ),
              ],
            ),
          ],
        ),
        const Spacer(),
        _box(Icons.menu_rounded, onMenu),
        const SizedBox(width: 8),
        _box(Icons.adaptive.arrow_back, () => Navigator.of(context).maybePop()),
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
          maxWidth: MediaQuery.sizeOf(context).width * 0.78,
        ),
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsetsDirectional.fromSTEB(14, 12, 14, 8),
          decoration: BoxDecoration(
            color: user ? AppColors.chatBlue : AppColors.chatTeal,
            borderRadius: BorderRadiusDirectional.only(
              topStart: Radius.circular(user ? 14 : 4),
              topEnd: Radius.circular(user ? 4 : 14),
              bottomStart: const Radius.circular(14),
              bottomEnd: const Radius.circular(14),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                e.text,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  height: 1.55,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _fmt(context, e.at),
                style: const TextStyle(color: Colors.white70, fontSize: 11),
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
    final s = d.severity;
    final (label, fg, bg, icon) = switch (s) {
      Severity.simple => (
        context.l10n.severitySimple,
        AppColors.success,
        AppColors.okBg,
        Icons.check_circle_outline,
      ),
      Severity.complex => (
        context.l10n.severityComplex,
        AppColors.warn,
        AppColors.warnBg,
        Icons.warning_amber_rounded,
      ),
      Severity.danger => (
        context.l10n.severityDanger,
        AppColors.danger,
        AppColors.dangerBg,
        Icons.report_gmailerrorred_rounded,
      ),
    };
    final noteBg = s == Severity.danger
        ? AppColors.dangerBg
        : s == Severity.complex
        ? AppColors.warnBg
        : const Color(0x22FFFFFF);
    final noteFg = s == Severity.danger
        ? AppColors.danger
        : s == Severity.complex
        ? AppColors.warn
        : Colors.white;

    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Pill(
              context.l10n.severityLabel(label),
              icon: icon,
              fg: fg,
              bg: bg,
              fontSize: 12.5,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.chatTeal,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        d.heading,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 14,
                        ),
                      ),
                    ),
                    Icon(
                      s == Severity.simple
                          ? Icons.handyman_rounded
                          : Icons.health_and_safety_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < d.steps.length; i++)
                  FadeSlideIn(
                    index: i + 1,
                    dy: 8,
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            alignment: Alignment.center,
                            decoration: const BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.white,
                            ),
                            child: Text(
                              '${i + 1}',
                              style: const TextStyle(
                                color: AppColors.chatTeal,
                                fontWeight: FontWeight.w800,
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
                                fontSize: 13,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: noteBg,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        s == Severity.simple
                            ? Icons.info_outline_rounded
                            : Icons.warning_amber_rounded,
                        size: 18,
                        color: s == Severity.simple ? AppColors.orange : noteFg,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          d.note,
                          style: TextStyle(
                            color: noteFg,
                            fontSize: 12.5,
                            height: 1.5,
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
                  ? context.l10n.assistantResultQuestion
                  : context.l10n.recommendedStep,
              style: const TextStyle(fontSize: 13, color: AppColors.hint),
            ),
          ),
          const SizedBox(height: 8),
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
          style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
        ),
        style: FilledButton.styleFrom(
          foregroundColor: fg,
          backgroundColor: bg ?? Colors.white,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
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
          fg: AppColors.navy,
          border: AppColors.line,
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
          fg: AppColors.navy,
          border: AppColors.line,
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
        // TODO: launch the local civil-defence number (url_launcher tel:).
        Builder(
          builder: (c) => _btn(
            context.l10n.actionCivilDefense,
            Icons.local_fire_department_outlined,
            () => showMsg(c, context.l10n.comingSoonCivilDefense),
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
    padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 10),
    color: Colors.white,
    child: Row(
      children: [
        Expanded(
          child: Container(
            height: 46,
            padding: const EdgeInsetsDirectional.only(start: 12, end: 6),
            decoration: BoxDecoration(
              color: AppColors.field,
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.photo_camera_outlined,
                  size: 20,
                  color: AppColors.hint,
                ),
                const SizedBox(width: 10),
                const Icon(Icons.mic_none_rounded, size: 21, color: AppColors.hint),
                const SizedBox(width: 6),
                Expanded(
                  child: TextField(
                    controller: controller,
                    enabled: enabled,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => onSend(),
                    style: const TextStyle(fontSize: 13.5),
                    decoration: InputDecoration(
                      hintText: context.l10n.assistantInputHint,
                      hintStyle: const TextStyle(color: AppColors.hint, fontSize: 13),
                      border: InputBorder.none,
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 8),
        PressScale(
          child: Material(
            color: AppColors.navy,
            shape: const CircleBorder(),
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: enabled ? onSend : null,
              child: const SizedBox(
                width: 46,
                height: 46,
                child: Icon(Icons.send_rounded, color: Colors.white, size: 20),
              ),
            ),
          ),
        ),
      ],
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
