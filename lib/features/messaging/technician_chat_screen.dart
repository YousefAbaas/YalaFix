import 'package:flutter/material.dart';

import '../../motion/fade_slide_in.dart';
import '../../motion/motion.dart';
import '../../theme.dart';
import '../../widgets.dart';
import '../assistant/widgets/assistant_header.dart';
import '../assistant/widgets/chat_bubble.dart' show DayChip;
import '../assistant/widgets/chat_input_bar.dart';
import '../report/tech_avatar.dart';

class _Message {
  final bool mine;
  final String? text;
  final String? fileTitle;
  final String? fileInfo;
  final String time;
  final String? status;
  const _Message.text(this.text, this.time, {required this.mine, this.status})
      : fileTitle = null,
        fileInfo = null;
  const _Message.file(this.fileTitle, this.fileInfo, this.time,
      {required this.mine, this.status})
      : text = null;
}

String _clock12(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.hour < 12 ? 'ص' : 'م'}';
}

/// Chat with the assigned technician. Seeded with the conversation shown in
/// the design; sent messages are appended locally (no backend yet).
class TechnicianChatScreen extends StatefulWidget {
  final String technicianName;
  const TechnicianChatScreen({super.key, required this.technicianName});

  @override
  State<TechnicianChatScreen> createState() => _TechnicianChatScreenState();
}

class _TechnicianChatScreenState extends State<TechnicianChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final List<_Message> _messages = [
    const _Message.file('التقرير الفني للعطل', 'TR-2048.pdf • 1.4 MB', '11:44 ص',
        mine: true, status: 'تم الإرسال'),
    const _Message.text(
        'أهلًا بك، وصلني التقرير الفني #TR-2048 واطلعت على تفاصيل التسريب. جهّزت جهاز الكشف الحراري والوصلات البديلة وأنا في طريقي إليك الآن.',
        '11:45 ص',
        mine: false),
    const _Message.text(
        'شكراً لك، أغلقت المحبس الرئيسي حسب التوصيات وبانتظارك.', '11:46 ص',
        mine: true),
    const _Message.text('ممتاز جداً، سأتصل بك فور وصولي للبوابة.', '11:46 ص',
        mine: false),
  ];

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    _input.clear();
    setState(() => _messages
        .add(_Message.text(text, _clock12(DateTime.now()), mine: true)));
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      if (Motion.reduced(context)) {
        _scroll.jumpTo(end);
      } else {
        _scroll.animateTo(end, duration: Motion.base, curve: Motion.enter);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.chatBg,
      body: Column(
        children: [
          AssistantHeader(
            title: widget.technicianName,
            status: 'متصل الآن',
            avatar: const TechAvatar(size: 46),
            actionIcon: Icons.call_outlined,
            actionLabel: 'اتصال بالفني',
            onBack: () => Navigator.of(context).maybePop(),
            onMenu: () => showMsg(context, 'قريباً: الاتصال بالفني'),
          ),
          Expanded(
            child: ListView.separated(
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 16),
              itemCount: _messages.length + 1,
              separatorBuilder: (_, __) => const SizedBox(height: 14),
              itemBuilder: (_, i) {
                if (i == 0) return const DayChip('اليوم • 11:42 ص');
                final m = _messages[i - 1];
                return _Bubble(key: ValueKey(i), message: m);
              },
            ),
          ),
          ChatInputBar(
            controller: _input,
            hint: 'اكتب رسالتك للفني',
            onSend: _send,
            onMic: () => showMsg(context, 'قريباً: التسجيل الصوتي'),
            onCamera: () => showMsg(context, 'قريباً: إرسال صورة'),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  final _Message message;
  const _Bubble({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final m = message;
    final maxWidth = MediaQuery.sizeOf(context).width * 0.8;
    final meta = m.status == null ? m.time : '${m.time} • ${m.status}';

    // Sent messages sit on the start side and slide in from it; received ones
    // from the end side.
    return FadeSlideIn(
      dx: m.mine ? 0.12 : -0.12,
      dy: 0.05,
      duration: Motion.base,
      child: Align(
        alignment: m.mine
            ? AlignmentDirectional.centerStart
            : AlignmentDirectional.centerEnd,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment:
                m.mine ? CrossAxisAlignment.start : CrossAxisAlignment.end,
            children: [
              DecoratedBox(
                decoration: BoxDecoration(
                  color: m.mine ? AppColors.assistantTeal : Colors.white,
                  borderRadius: BorderRadius.circular(22),
                  boxShadow: m.mine
                      ? null
                      : const [
                          BoxShadow(
                              color: Color(0x14000000),
                              blurRadius: 6,
                              offset: Offset(0, 1)),
                        ],
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 18, vertical: 14),
                  child: m.fileTitle != null
                      ? _FileContent(title: m.fileTitle!, info: m.fileInfo!)
                      : Text(m.text!,
                          style: TextStyle(
                              fontSize: 14,
                              height: 1.6,
                              color: m.mine ? Colors.white : AppColors.ink)),
                ),
              ),
              const SizedBox(height: 4),
              Text(meta,
                  style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.slate600)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FileContent extends StatelessWidget {
  final String title, info;
  const _FileContent({required this.title, required this.info});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            color: Color(0x33FFFFFF),
            borderRadius: BorderRadius.all(Radius.circular(12)),
          ),
          child: SizedBox(
            width: 44,
            height: 44,
            child: Icon(Icons.picture_as_pdf_outlined,
                size: 22, color: Colors.white),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(title,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: Colors.white)),
              Text(info,
                  textDirection: TextDirection.ltr,
                  style: const TextStyle(fontSize: 12, color: Colors.white)),
            ],
          ),
        ),
      ],
    );
  }
}
