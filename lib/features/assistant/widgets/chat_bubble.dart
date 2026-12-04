import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../theme.dart';
import '../assistant_models.dart';

/// Assistant bubbles are teal and sit at the start side; user bubbles are
/// blue and sit at the end side. Specs from Figma: 14/24 text, 16pt side
/// padding, 12pt radii with one small "tail" corner (4pt) at the top.
class ChatBubble extends StatelessWidget {
  final Sender sender;
  final String text;
  final String time;
  const ChatBubble({
    super.key,
    required this.sender,
    required this.text,
    required this.time,
  });

  @override
  Widget build(BuildContext context) {
    final fromAssistant = sender == Sender.assistant;
    final maxWidth = (MediaQuery.sizeOf(context).width * 0.72).clamp(0.0, 280.0);
    return Align(
      alignment: fromAssistant
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fromAssistant ? AppColors.assistantTeal : AppColors.primary,
            borderRadius: BorderRadiusDirectional.only(
              // Tail: top-start for the assistant, top-end for the user.
              topStart: Radius.circular(fromAssistant ? 4 : 12),
              topEnd: Radius.circular(fromAssistant ? 12 : 4),
              bottomStart: const Radius.circular(12),
              bottomEnd: const Radius.circular(12),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              // `end` keeps the bubble shrink-wrapped to its text while the
              // time still sits on the trailing (left, in RTL) edge.
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 24 / 14,
                  ),
                ),
                Text(
                  time,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    height: 20 / 14,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Pill with the conversation start time ("اليوم • 11:42 ص").
/// Figma: Cairo Medium 11, slate-400 on slate-200 @ 60%.
class DayChip extends StatelessWidget {
  final String label;
  const DayChip(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0x99E2E8F0),
          borderRadius: BorderRadius.circular(9999),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Text(
            label,
            style: GoogleFonts.cairo(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              height: 1.5,
              color: AppColors.slate400,
            ),
          ),
        ),
      ),
    );
  }
}

/// Un-bubbled assistant line (Figma: 14/22, #3F4849).
class NoteLine extends StatelessWidget {
  final String text;
  const NoteLine(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsetsDirectional.only(start: 10),
        child: Text(
          text,
          style: const TextStyle(
            fontSize: 14,
            height: 22 / 14,
            color: Color(0xFF3F4849),
          ),
        ),
      );
}
