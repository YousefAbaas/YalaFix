import 'package:flutter/material.dart';

import '../../motion/fade_slide_in.dart';
import '../../motion/motion.dart';
import '../../theme.dart';
import '../../widgets.dart';
import '../report/report_details_screen.dart';
import '../technicians/technicians_list_screen.dart';
import 'assistant_controller.dart';
import 'assistant_models.dart';
import 'widgets/advice_actions.dart';
import 'widgets/advice_card.dart';
import 'widgets/assistant_header.dart';
import 'widgets/chat_bubble.dart';
import 'widgets/chat_input_bar.dart';
import 'widgets/chat_skeleton.dart';
import 'widgets/history_drawer.dart';
import 'widgets/report_card.dart';
import 'widgets/severity_chip.dart';
import 'widgets/stage_dots.dart';

class AssistantScreen extends StatefulWidget {
  const AssistantScreen({super.key});

  @override
  State<AssistantScreen> createState() => _AssistantScreenState();
}

class _AssistantScreenState extends State<AssistantScreen> {
  final _chat = AssistantController();
  final _scroll = ScrollController();
  final _input = TextEditingController();
  final _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void initState() {
    super.initState();
    _chat.addListener(_scheduleScrollToEnd);
  }

  @override
  void dispose() {
    _chat.removeListener(_scheduleScrollToEnd);
    _chat.dispose();
    _scroll.dispose();
    _input.dispose();
    super.dispose();
  }

  void _scheduleScrollToEnd() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (MediaQuery.disableAnimationsOf(context)) {
        _scroll.jumpTo(end);
      } else {
        _scroll.animateTo(
          end,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _submit() {
    final text = _input.text;
    if (text.trim().isEmpty) return;
    _input.clear();
    _chat.send(text);
  }

  void _soon(String what) => showMsg(context, 'قريباً: $what');

  void _openReport() => Navigator.of(
    context,
  ).push(MaterialPageRoute<void>(builder: (_) => const ReportDetailsScreen()));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: AppColors.chatBg,
      drawer: HistoryDrawer(
        onNewChat: () {
          Navigator.of(context).pop();
          _chat.reset();
        },
      ),
      body: Column(
        children: [
          AssistantHeader(
            onBack: () => Navigator.of(context).maybePop(),
            onMenu: () => _scaffoldKey.currentState?.openDrawer(),
          ),
          Expanded(
            child: ListenableBuilder(
              listenable: _chat,
              builder: (context, _) => _buildList(),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 6, bottom: 12),
            child: StageDots(),
          ),
          ChatInputBar(
            controller: _input,
            onSend: _submit,
            onMic: () => _soon('التسجيل الصوتي'),
            onCamera: () => _soon('إرسال صورة العطل'),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    final rows = <Widget>[DayChip(_chat.dayLabel)];
    for (var i = 0; i < _chat.items.length; i++) {
      final item = _chat.items[i];
      // Position-based key: each message animates in exactly once.
      rows.add(KeyedSubtree(
        key: ValueKey('item-$i'),
        child: _entrance(item, _rowFor(item)),
      ));
    }
    if (_chat.thinking) {
      rows.add(const FadeSlideIn(
          key: ValueKey('skeleton'), dy: 0.05, child: ChatSkeleton()));
    }
    final pending = _chat.pending;
    if (pending != null) {
      final advice = _chat.items.whereType<AdviceItem>().last.advice;
      rows.add(
        FadeSlideIn(
          key: ValueKey('actions-${_chat.items.length}'),
          // Buttons appear after the card's steps have finished entering.
          delay: const Duration(milliseconds: 700),
          child: Padding(
          padding: const EdgeInsets.only(top: 12),
          child: AdviceActions(
            advice: advice,
            onResolved: _chat.markResolved,
            onRequestReport: _chat.requestReport,
            onRequestTechnician: _openTechnicians,
            onCivilDefense: () => _soon('الاتصال بالدفاع المدني'),
          ),
        )),
      );
    }
    return ListView.separated(
      controller: _scroll,
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
      itemCount: rows.length,
      separatorBuilder: (_, __) => const SizedBox(height: 14),
      itemBuilder: (_, i) => rows[i],
    );
  }

  void _openTechnicians() => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => const TechniciansListScreen()),
      );

  /// Assistant content slides in from the start side, the user's own bubbles
  /// from the end side.
  Widget _entrance(ChatItem item, Widget child) {
    final fromUser = item is TextItem && item.sender == Sender.user;
    return FadeSlideIn(
      dx: fromUser ? -0.1 : 0.1,
      dy: 0.04,
      duration: Motion.medium,
      child: child,
    );
  }

  Widget _rowFor(ChatItem item) => switch (item) {
    TextItem(:final sender, :final text, :final time) => ChatBubble(
      sender: sender,
      text: text,
      time: time,
    ),
    AdviceItem(:final advice) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SeverityChip(advice),
        const SizedBox(height: 12),
        AdviceCard(advice),
      ],
    ),
    NoteItem(:final text) => NoteLine(text),
    final ReportItem report => ReportCard(report: report, onOpen: _openReport),
  };
}
