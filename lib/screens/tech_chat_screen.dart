import 'package:flutter/material.dart';

import '../animations.dart';
import '../data.dart';
import '../theme.dart';
import '../widgets.dart';

class _Msg {
  final String text;
  final bool mine;
  final String time;
  const _Msg(this.text, {required this.mine, required this.time});
}

/// Chat with a technician. [reportId] adds the attached-report card on top.
class TechChatScreen extends StatefulWidget {
  final Technician tech;
  final String? reportId;
  const TechChatScreen({super.key, required this.tech, this.reportId});

  @override
  State<TechChatScreen> createState() => _TechChatScreenState();
}

class _TechChatScreenState extends State<TechChatScreen> {
  final _input = TextEditingController();
  final _scroll = ScrollController();
  // TODO: load/stream from the backend (WebSocket/Firebase) instead of mock text.
  late final List<_Msg> _msgs = [
    const _Msg(
      'أهلاً بك، وصلني التقرير الفني وأطلعت على تفاصيل التسريب، جهزت جهاز الكشف الحراري والوصلات البديلة وأنا في طريقي إليك الآن.',
      mine: false,
      time: '11:45 ص',
    ),
    const _Msg(
      'شكراً لك، أغلقت المحبس الرئيسي حسب التوصيات وبانتظارك.',
      mine: true,
      time: '11:46 ص',
    ),
    const _Msg(
      'ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
      mine: false,
      time: '11:46 ص',
    ),
  ];

  void _send() {
    final t = _input.text.trim();
    if (t.isEmpty) return;
    setState(
      () =>
          _msgs.add(_Msg(t, mine: true, time: TimeOfDay.now().format(context))),
    );
    _input.clear();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients) return;
      final end = _scroll.position.maxScrollExtent;
      reduceMotion(context)
          ? _scroll.jumpTo(end)
          : _scroll.animateTo(
              end,
              duration: const Duration(milliseconds: 280),
              curve: Curves.easeOutCubic,
            );
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Widget _bubble(_Msg m) => Align(
    alignment: m.mine
        ? AlignmentDirectional.centerEnd
        : AlignmentDirectional.centerStart,
    child: ConstrainedBox(
      constraints: BoxConstraints(
        maxWidth: MediaQuery.sizeOf(context).width * 0.76,
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
        decoration: BoxDecoration(
          color: m.mine ? AppColors.chatTeal : Colors.white,
          borderRadius: BorderRadius.circular(14),
          boxShadow: m.mine
              ? null
              : const [BoxShadow(color: Color(0x14000000), blurRadius: 6)],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              m.text,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.55,
                color: m.mine ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              m.time,
              style: TextStyle(
                fontSize: 10.5,
                color: m.mine ? Colors.white70 : AppColors.hint,
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _reportCard() => Align(
    alignment: AlignmentDirectional.centerEnd,
    child: Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.chatTeal,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.description_outlined, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'التقرير الفني للعطل',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w800,
                  fontSize: 13.5,
                ),
              ),
              Text(
                '${widget.reportId}.pdf • 1.4 MB',
                textDirection: TextDirection.ltr,
                style: const TextStyle(color: Colors.white70, fontSize: 11.5),
              ),
            ],
          ),
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final t = widget.tech;
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(8, 8, 14, 8),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(18),
                ),
                boxShadow: [BoxShadow(color: Color(0x12000000), blurRadius: 8)],
              ),
              child: Row(
                children: [
                  TechAvatar(size: 42, online: t.availableNow),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        t.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 15,
                        ),
                      ),
                      Text(
                        t.availableNow ? 'متصل الآن' : 'غير متصل',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: t.availableNow
                              ? AppColors.okGreen
                              : AppColors.hint,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(
                      Icons.call_outlined,
                      color: AppColors.navy,
                    ),
                    onPressed: () => showMsg(context, 'قريباً: الاتصال بالفني'),
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.navy,
                    ),
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: _scroll,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    if (widget.reportId != null)
                      FadeSlideIn(child: _reportCard()),
                    for (var i = 0; i < _msgs.length; i++)
                      FadeSlideIn(
                        key: ObjectKey(_msgs[i]),
                        index: i + 1,
                        dy: 10,
                        child: _bubble(_msgs[i]),
                      ),
                  ],
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 10),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 46,
                      padding: const EdgeInsetsDirectional.only(
                        start: 14,
                        end: 6,
                      ),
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
                          Expanded(
                            child: TextField(
                              controller: _input,
                              textInputAction: TextInputAction.send,
                              onSubmitted: (_) => _send(),
                              style: const TextStyle(fontSize: 13.5),
                              decoration: const InputDecoration(
                                hintText: 'اكتب رسالتك للفني...',
                                hintStyle: TextStyle(
                                  color: AppColors.hint,
                                  fontSize: 13,
                                ),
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
                        onTap: _send,
                        child: const SizedBox(
                          width: 46,
                          height: 46,
                          child: Icon(
                            Icons.send_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                    ),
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
