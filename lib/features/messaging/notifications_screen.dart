import 'package:flutter/material.dart';

import '../../motion/fade_slide_in.dart';
import '../../motion/motion.dart';
import '../../motion/pressable.dart';
import '../../theme.dart';
import 'conversations_screen.dart' show CountBadge;

class AppNotification {
  final String title, body, time;
  final bool unread;
  const AppNotification(this.title, this.body, this.time, {this.unread = true});

  AppNotification read() =>
      AppNotification(title, body, time, unread: false);
}

/// The design shows this screen without any items, so the demo list is empty.
const List<AppNotification> kDemoNotifications = [];

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  late List<AppNotification> _items = List.of(kDemoNotifications);

  int get _unread => _items.where((n) => n.unread).length;

  void _readAll() =>
      setState(() => _items = [for (final n in _items) n.read()]);

  @override
  Widget build(BuildContext context) {
    final hasUnread = _unread > 0;
    return Scaffold(
      backgroundColor: AppColors.chatBg,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 4),
              child: Row(
                children: [
                  const SizedBox(width: 6),
                  const Text('الإشعارات',
                      style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: AppColors.ink)),
                  const SizedBox(width: 10),
                  CountBadge(count: _unread),
                  const Spacer(),
                  IconButton(
                    tooltip: 'رجوع',
                    onPressed: () => Navigator.of(context).maybePop(),
                    icon: const Icon(Icons.arrow_back,
                        color: AppColors.ink, textDirection: TextDirection.ltr),
                  ),
                ],
              ),
            ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(17, 6, 17, 10),
                child: AnimatedOpacity(
                  duration: Motion.base,
                  opacity: hasUnread ? 1 : 0.45,
                  child: Pressable(
                    enabled: hasUnread,
                    child: Material(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(8),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(8),
                        onTap: hasUnread ? _readAll : null,
                        child: const Padding(
                          padding:
                              EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check, size: 16, color: Colors.white),
                              SizedBox(width: 8),
                              Text('قراءة الكل',
                                  style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white)),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: Motion.base,
                child: _items.isEmpty
                    ? const _EmptyState(key: ValueKey('empty'))
                    : ListView.separated(
                        key: const ValueKey('list'),
                        padding: const EdgeInsets.fromLTRB(17, 8, 17, 16),
                        itemCount: _items.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (_, i) => Staggered(
                            index: i, child: _NotificationTile(_items[i])),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  final AppNotification n;
  const _NotificationTile(this.n);

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Motion.base,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: n.unread ? Colors.white : AppColors.chatBg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.slate200),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(n.title,
                    style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.ink)),
                const SizedBox(height: 4),
                Text(n.body,
                    style: const TextStyle(
                        fontSize: 14, height: 1.5, color: AppColors.slate600)),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(n.time,
              style: const TextStyle(fontSize: 12, color: AppColors.slate500)),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({super.key});

  @override
  Widget build(BuildContext context) {
    return const FadeSlideIn(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                  color: AppColors.slate200, shape: BoxShape.circle),
              child: SizedBox(
                width: 72,
                height: 72,
                child: Icon(Icons.notifications_none_rounded,
                    size: 34, color: AppColors.slate500),
              ),
            ),
            SizedBox(height: 14),
            Text('لا توجد إشعارات حالياً',
                style: TextStyle(fontSize: 15, color: AppColors.slate500)),
          ],
        ),
      ),
    );
  }
}
