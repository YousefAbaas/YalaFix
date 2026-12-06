import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../data/data.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'tech_chat_screen.dart';

/// Conversations list (also used as a tab, hence [showBack]).
class MessagesScreen extends StatelessWidget {
  final bool showBack;
  const MessagesScreen({super.key, this.showBack = true});

  @override
  Widget build(BuildContext context) {
    final conversations = SampleData(context.l10n).conversations;
    final unread = conversations.where((c) => c.unread).length;
    return Container(
      color: const Color(0xFFF1F2F8),
      child: SafeArea(
        child: Column(
          children: [
            AppTopBar(
              context.l10n.conversationsTitle,
              badge: unread,
              showBack: showBack,
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 10),
              child: TextField(
                decoration: InputDecoration(
                  hintText: context.l10n.searchHint,
                  hintStyle: const TextStyle(color: AppColors.hint, fontSize: 13),
                  suffixIcon: const Icon(Icons.search_rounded, color: AppColors.hint),
                  filled: true,
                  fillColor: const Color(0xFFE9ECF3),
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 12, 12),
                itemCount: conversations.length,
                itemBuilder: (_, i) {
                  final c = conversations[i];
                  return FadeSlideIn(
                    index: i,
                    dy: 10,
                    child: Pressable(
                      onTap: () =>
                          Navigator.of(context)
                              .push(appRoute(TechChatScreen(tech: c.tech))),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: 8,
                          horizontal: 4,
                        ),
                        child: Row(
                          children: [
                            TechAvatar(size: 52, online: c.tech.availableNow),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    c.tech.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 14.5,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Row(
                                    children: [
                                      if (c.unread) ...[
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        const SizedBox(width: 6),
                                      ],
                                      Expanded(
                                        child: Text(
                                          c.last,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: c.unread
                                                ? FontWeight.w800
                                                : FontWeight.w400,
                                            color: c.unread
                                                ? Colors.black87
                                                : AppColors.hint,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              c.time,
                              style: const TextStyle(
                                fontSize: 11,
                                color: AppColors.hint,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});
  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  // TODO: load from the notifications endpoint.
  late final _items = <(String, bool)>[
    (context.l10n.sampleNotification, false),
  ];

  int get _unread => _items.where((e) => !e.$2).length;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF1F2F8),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AppTopBar(context.l10n.notificationsTitle, badge: _unread),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 8),
              child: PressScale(
                child: FilledButton.icon(
                  onPressed: _unread == 0
                      ? null
                      : () => setState(() {
                          for (var i = 0; i < _items.length; i++) {
                            _items[i] = (_items[i].$1, true);
                          }
                        }),
                  icon: const Icon(Icons.done_rounded, size: 16),
                  label: Text(
                    context.l10n.markAllRead,
                    style: const TextStyle(fontSize: 12.5),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    visualDensity: VisualDensity.compact,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: _items.isEmpty
                  ? Center(
                      child: Text(
                        context.l10n.noNotifications,
                        style: const TextStyle(color: AppColors.hint, fontSize: 15),
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      children: [
                        for (var i = 0; i < _items.length; i++)
                          FadeSlideIn(
                            index: i,
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: const EdgeInsets.all(14),
                              margin: const EdgeInsets.only(bottom: 8),
                              decoration: BoxDecoration(
                                color: _items[i].$2
                                    ? Colors.transparent
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: AppColors.line),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    Icons.notifications_none_rounded,
                                    color: _items[i].$2
                                        ? AppColors.hint
                                        : AppColors.primary,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _items[i].$1,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: _items[i].$2
                                            ? FontWeight.w400
                                            : FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ],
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
