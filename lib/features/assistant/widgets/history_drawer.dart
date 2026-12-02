import 'package:flutter/material.dart';

import '../../../theme.dart';
import '../../../widgets.dart';

class _HistoryEntry {
  final String title, time;
  final bool selected;
  const _HistoryEntry(this.title, this.time, {this.selected = false});
}

class _HistoryGroup {
  final String label;
  final List<_HistoryEntry> entries;
  const _HistoryGroup(this.label, this.entries);
}

// Placeholder data until conversations are persisted.
const _groups = [
  _HistoryGroup('اليوم', [
    _HistoryEntry('تصليح حنفية', '12:40', selected: true),
    _HistoryEntry('تصليح حنفية', '09:15'),
  ]),
  _HistoryGroup('أمس', [
    _HistoryEntry('تصليح حنفية', 'أمس'),
    _HistoryEntry('تصليح حنفية', 'أمس'),
  ]),
  _HistoryGroup('الاسبوع الماضي', [
    _HistoryEntry('تصليح حنفية', '22/11'),
    _HistoryEntry('تصليح حنفية', '22/11'),
  ]),
];

/// Conversation history panel opened from the header's menu button.
class HistoryDrawer extends StatelessWidget {
  final VoidCallback onNewChat;
  const HistoryDrawer({super.key, required this.onNewChat});

  @override
  Widget build(BuildContext context) {
    return Drawer(
      width: 320,
      backgroundColor: const Color(0xFFF8FAFC),
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
          children: [
            Row(
              children: [
                const DecoratedBox(
                  decoration: BoxDecoration(
                    color: Color(0xFFE0E7FF),
                    borderRadius: BorderRadius.all(Radius.circular(10)),
                  ),
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(
                      Icons.auto_awesome,
                      size: 18,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'المساعد الذكي',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'إغلاق',
                  onPressed: () => Navigator.of(context).pop(),
                  icon: const Icon(
                    Icons.cancel_outlined,
                    color: AppColors.slate600,
                  ),
                ),
                IconButton(
                  tooltip: 'بحث',
                  onPressed: () =>
                      showMsg(context, 'قريباً: البحث في المحادثات'),
                  icon: const Icon(Icons.search, color: AppColors.slate600),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 44,
              child: FilledButton.icon(
                onPressed: onNewChat,
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text(
                  'محادثة جديدة',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            for (final g in _groups) ...[
              Padding(
                padding: const EdgeInsets.only(top: 18, bottom: 8),
                child: Text(
                  g.label,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.slate600,
                  ),
                ),
              ),
              for (final e in g.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _HistoryTile(entry: e),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final _HistoryEntry entry;
  const _HistoryTile({required this.entry});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: entry.selected ? AppColors.slate200 : Colors.white,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: () => Navigator.of(context).pop(),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: entry.selected
                ? null
                : Border.all(color: AppColors.slate200),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: [
              Icon(
                entry.selected ? Icons.chat_bubble : Icons.chat_bubble_outline,
                size: 16,
                color: entry.selected ? AppColors.primary : AppColors.slate600,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  entry.title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: AppColors.ink,
                  ),
                ),
              ),
              Text(
                entry.time,
                style: const TextStyle(fontSize: 12, color: AppColors.slate500),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
