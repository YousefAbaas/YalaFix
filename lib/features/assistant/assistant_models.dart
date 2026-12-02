/// How dangerous the AI considers the reported fault.
enum Severity { safe, moderate, danger }

enum Sender { assistant, user }

class AdviceStep {
  /// Bold lead-in of the step.
  final String lead;

  /// Regular text that follows the lead.
  final String body;
  const AdviceStep(this.lead, this.body);
}

/// The assistant's structured answer to a complaint.
class Advice {
  final Severity severity;

  /// Text inside the pill of the "تقييم الخطورة" chip.
  final String assessment;

  /// Title of the teal card.
  final String title;
  final List<AdviceStep> steps;

  /// Highlighted warning box under the steps (moderate / danger).
  final String? warning;

  /// Small info line under the steps (safe).
  final String? footnote;

  /// Label above the call-to-action buttons.
  final String ctaLabel;

  const Advice({
    required this.severity,
    required this.assessment,
    required this.title,
    required this.steps,
    required this.ctaLabel,
    this.warning,
    this.footnote,
  });
}

sealed class ChatItem {
  const ChatItem();
}

class TextItem extends ChatItem {
  final Sender sender;
  final String text;

  /// Already formatted, e.g. `07:32`.
  final String time;
  const TextItem(this.sender, this.text, this.time);
}

class AdviceItem extends ChatItem {
  final Advice advice;
  const AdviceItem(this.advice);
}

/// Plain, un-bubbled assistant line (e.g. "تم تجهيز ملف التقرير...").
class NoteItem extends ChatItem {
  final String text;
  const NoteItem(this.text);
}

class ReportItem extends ChatItem {
  final String title;
  final String fileName;
  final String fileSize;
  const ReportItem(this.title, this.fileName, this.fileSize);
}
