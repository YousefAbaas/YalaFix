import 'package:flutter/foundation.dart';

import 'assistant_demo.dart';
import 'assistant_models.dart';

String _hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

String _clock12(DateTime t) {
  final h = t.hour % 12 == 0 ? 12 : t.hour % 12;
  final m = t.minute.toString().padLeft(2, '0');
  return '$h:$m ${t.hour < 12 ? 'ص' : 'م'}';
}

/// Holds the conversation state. UI listens to it via [ListenableBuilder].
class AssistantController extends ChangeNotifier {
  AssistantController() {
    _seed();
  }

  static const _thinkTime = Duration(milliseconds: 1400);

  final List<ChatItem> items = <ChatItem>[];
  late DateTime startedAt;

  /// True while the "AI" is working: the skeleton is shown.
  bool thinking = false;

  /// Severity whose call-to-action buttons are currently shown.
  Severity? pending;

  bool _disposed = false;

  String get dayLabel => 'اليوم • ${_clock12(startedAt)}';

  void _seed() {
    startedAt = DateTime.now();
    items
      ..clear()
      ..add(
        TextItem(
          Sender.assistant,
          'أهلا ليلى أنا مساعدك الذكي صف لي ماذا يحدث أو ارسلا صورة أو سجل صوت وسأحدد العطل فورا',
          _hhmm(startedAt),
        ),
      );
  }

  void reset() {
    thinking = false;
    pending = null;
    _seed();
    notifyListeners();
  }

  Future<void> send(String raw) async {
    final text = raw.trim();
    if (text.isEmpty || thinking) return;
    items.add(TextItem(Sender.user, text, _hhmm(DateTime.now())));
    pending = null;
    thinking = true;
    notifyListeners();

    await Future<void>.delayed(_thinkTime);
    if (_disposed) return;

    final severity = classifyComplaint(text);
    items.add(AdviceItem(adviceFor(severity)));
    pending = severity;
    thinking = false;
    notifyListeners();
  }

  Future<void> requestReport() async {
    if (pending == null || thinking) return;
    items.add(TextItem(Sender.user, 'طلب تقرير فني', _hhmm(DateTime.now())));
    pending = null;
    thinking = true;
    notifyListeners();

    await Future<void>.delayed(_thinkTime);
    if (_disposed) return;

    items
      ..add(const NoteItem('تم تجهيز ملف التقرير الفني الخاص بالعطل:'))
      ..add(const ReportItem('التقرير الفني للعطل', 'TR-2048.pdf', '1.4 MB'));
    thinking = false;
    notifyListeners();
  }

  void markResolved() {
    if (pending == null) return;
    items.add(TextItem(Sender.user, 'انحلّت المشكلة', _hhmm(DateTime.now())));
    pending = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
