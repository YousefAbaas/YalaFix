import 'package:flutter/material.dart';

import '../../../theme.dart';
import '../assistant_models.dart';

/// Assistant bubbles are teal and sit at the start side; user bubbles are
/// blue and sit at the end side.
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
    final maxWidth = MediaQuery.sizeOf(context).width * 0.72;
    return Align(
      alignment: fromAssistant
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: fromAssistant ? AppColors.assistantTeal : AppColors.primary,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(20, 14, 16, 10),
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
                    fontSize: 15,
                    height: 1.65,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: const TextStyle(color: Colors.white, fontSize: 13),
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
class DayChip extends StatelessWidget {
  final String label;
  const DayChip(this.label, {super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: AppColors.chipGray,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.slate400),
          ),
        ),
      ),
    );
  }
}

/// Un-bubbled assistant line.
class NoteLine extends StatelessWidget {
  final String text;
  const NoteLine(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsetsDirectional.only(start: 10),
    child: Text(
      text,
      style: const TextStyle(fontSize: 14, color: AppColors.slate600),
    ),
  );
}
