import 'package:flutter/material.dart';

import '../../motion/fade_slide_in.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';
import '../report/tech_avatar.dart';
import 'technician_chat_screen.dart';

class Conversation {
  final int id;
  final String name, lastMessage, time;
  final bool online;
  final bool unread;
  const Conversation({
    required this.id,
    required this.name,
    required this.lastMessage,
    required this.time,
    this.online = true,
    this.unread = false,
  });

  Conversation read() => Conversation(
      id: id,
      name: name,
      lastMessage: lastMessage,
      time: time,
      online: online,
      unread: false);
}

// Placeholder data until the messaging backend exists.
const _demoConversations = [
  Conversation(
      id: 1,
      name: 'أحمد المنصور',
      lastMessage: 'ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
      time: '11:46 ص',
      unread: true),
  Conversation(
      id: 2,
      name: 'أحمد المنصور',
      lastMessage: 'ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
      time: '11:46 ص'),
  Conversation(
      id: 3,
      name: 'أحمد المنصور',
      lastMessage: 'ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
      time: '11:46 ص'),
  Conversation(
      id: 4,
      name: 'أحمد المنصور',
      lastMessage: 'ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
      time: 'أمس'),
  Conversation(
      id: 5,
      name: 'أحمد المنصور',
      lastMessage: 'ممتاز جداً، سأتصل بك فور وصولي للبوابة.',
      time: '14 نوفمبر'),
];

class ConversationsScreen extends StatefulWidget {
  final VoidCallback onBack;
  const ConversationsScreen({super.key, required this.onBack});

  @override
  State<ConversationsScreen> createState() => _ConversationsScreenState();
}

class _ConversationsScreenState extends State<ConversationsScreen> {
  late List<Conversation> _items = List.of(_demoConversations);
  final _search = TextEditingController();

  int get _unread => _items.where((c) => c.unread).length;

  List<Conversation> get _visible {
    final q = _search.text.trim();
    if (q.isEmpty) return _items;
    return _items
        .where((c) => c.name.contains(q) || c.lastMessage.contains(q))
        .toList();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _open(Conversation c) async {
    final i = _items.indexWhere((x) => x.id == c.id);
    if (i >= 0 && c.unread) setState(() => _items[i] = c.read());
    await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => TechnicianChatScreen(technicianName: c.name)));
  }

  @override
  Widget build(BuildContext context) {
    final visible = _visible;
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          _Header(unread: _unread, onBack: widget.onBack),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 6, 17, 10),
            child: _SearchField(
                controller: _search, onChanged: (_) => setState(() {})),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: Motion.base,
              child: visible.isEmpty
                  ? const _NoResults(key: ValueKey('empty'))
                  : ListView.builder(
                      key: const ValueKey('list'),
                      padding: const EdgeInsets.fromLTRB(17, 8, 17, 16),
                      itemCount: visible.length,
                      itemBuilder: (_, i) => Staggered(
                        key: ValueKey(visible[i].id),
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 16),
                          child: _ConversationTile(
                              conversation: visible[i],
                              onTap: () => _open(visible[i])),
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final int unread;
  final VoidCallback onBack;
  const _Header({required this.unread, required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
      child: Row(
        children: [
          const SizedBox(width: 6),
          const Text('المحادثات',
              style: TextStyle(
                  fontSize: 20, fontWeight: FontWeight.w800, color: AppColors.ink)),
          const SizedBox(width: 10),
          CountBadge(count: unread),
          const Spacer(),
          IconButton(
            tooltip: 'رجوع',
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back,
                color: AppColors.ink, textDirection: TextDirection.ltr),
          ),
        ],
      ),
    );
  }
}

/// Indigo count bubble; pops when the number changes and hides at zero.
class CountBadge extends StatelessWidget {
  final int count;
  const CountBadge({super.key, required this.count});

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Motion.base,
      transitionBuilder: (child, animation) => ScaleTransition(
          scale: animation.drive(CurveTween(curve: Motion.pop)), child: child),
      child: count == 0
          ? const SizedBox.shrink(key: ValueKey('none'))
          : DecoratedBox(
              key: ValueKey(count),
              decoration: const BoxDecoration(
                  color: AppColors.indigo, shape: BoxShape.circle),
              child: SizedBox(
                width: 24,
                height: 24,
                child: Center(
                  child: Text('$count',
                      style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: Colors.white)),
                ),
              ),
            ),
    );
  }
}

class _SearchField extends StatelessWidget {
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  const _SearchField({required this.controller, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      style: const TextStyle(fontSize: 14),
      decoration: InputDecoration(
        hintText: 'بحث...',
        hintStyle: const TextStyle(fontSize: 14, color: AppColors.slate500),
        prefixIcon: const Icon(Icons.search, size: 20, color: AppColors.ink),
        filled: true,
        fillColor: AppColors.slate100,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
        enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24), borderSide: BorderSide.none),
        focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(24),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.2)),
      ),
    );
  }
}

class _ConversationTile extends StatelessWidget {
  final Conversation conversation;
  final VoidCallback onTap;
  const _ConversationTile({required this.conversation, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final c = conversation;
    return Pressable(
      scale: 0.985,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.slate200)),
                  child: const TechAvatar(size: 52),
                ),
                if (c.online)
                  const PositionedDirectional(
                    end: 0,
                    bottom: 0,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.online,
                        shape: BoxShape.circle,
                        border: Border.fromBorderSide(
                            BorderSide(color: AppColors.chatBg, width: 2)),
                      ),
                      child: SizedBox(width: 13, height: 13),
                    ),
                  ),
              ],
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(c.name,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink)),
                  const SizedBox(height: 2),
                  AnimatedDefaultTextStyle(
                    duration: Motion.base,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: c.unread ? FontWeight.w800 : FontWeight.w500,
                        color: c.unread ? AppColors.ink : AppColors.slate600),
                    child: Text(c.lastMessage),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                AnimatedDefaultTextStyle(
                  duration: Motion.base,
                  style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: c.unread ? AppColors.primary : AppColors.slate500),
                  child: Text(c.time),
                ),
                const SizedBox(height: 8),
                AnimatedScale(
                  duration: Motion.base,
                  curve: Motion.pop,
                  scale: c.unread ? 1 : 0,
                  child: const DecoratedBox(
                    decoration: BoxDecoration(
                        color: AppColors.primary, shape: BoxShape.circle),
                    child: SizedBox(width: 10, height: 10),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NoResults extends StatelessWidget {
  const _NoResults({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: Text('لا توجد محادثات مطابقة',
            style: TextStyle(fontSize: 14, color: AppColors.slate500)),
      );
}
