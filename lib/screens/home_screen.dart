import 'package:material_ui/material_ui.dart';

import '../animations.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';
import 'ai_chat_screen.dart';
import 'messages_screen.dart';

/// Sample requests are shown only with `--dart-define=DEMO_DATA=true`;
/// release builds show the real empty state.
const bool kDemoData = bool.fromEnvironment('DEMO_DATA');

class _Request {
  final String title, date;
  final bool done;
  const _Request(this.title, this.date, this.done);
}

/// Home tab. Hosted by [MainShell] (which provides the Scaffold + nav bar).
class HomeScreen extends StatelessWidget {
  final String? userName;
  const HomeScreen({super.key, this.userName});

  @override
  Widget build(BuildContext context) {
    final requests = kDemoData
        ? [
            _Request(context.l10n.sampleRequestMicrowave, '30/5/2026', true),
            _Request(context.l10n.sampleRequestHeater, '30/5/2026', false),
          ]
        : <_Request>[];
    final given = userName;
    final name = (given == null || given.isEmpty)
        ? context.l10n.defaultUserName
        : given;
    final blocks = <Widget>[
      _box(
        radius: 10,
        fill: Colors.white,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              context.l10n.homeProblemTitle,
              style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
            ),
            const SizedBox(height: 8),
            Text(
              context.l10n.homeProblemBody,
              style: const TextStyle(fontSize: 16, height: 1.5),
            ),
            const SizedBox(height: 10),
            SecondaryButton(
              context.l10n.startNewDiagnosis,
              onPressed: () =>
                  Navigator.of(context)
                      .push(appRoute(AiChatScreen(userName: name))),
            ),
          ],
        ),
      ),
      const SizedBox(height: 24),
      _section(context.l10n.ongoingRequests),
      if (requests.isEmpty)
        _box(
          child: SizedBox(
            height: 100,
            child: Center(
              child: Text(
                context.l10n.noRequests,
                style: const TextStyle(color: AppColors.hint, fontSize: 16),
              ),
            ),
          ),
        )
      else
        for (final r in requests) ...[
          Pressable(
            onTap: () =>
                showMsg(context, context.l10n.comingSoonRequestDetails),
            child: _box(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          r.title,
                          style: const TextStyle(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      _StatusChip(done: r.done),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _footer(context, r.date),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      if (requests.isNotEmpty) ...[
        const SizedBox(height: 24),
        _section(context.l10n.activeWarranty),
        _box(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                context.l10n.sampleWarrantyItem,
                style: const TextStyle(
                  color: AppColors.navy,
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 18),
              _footer(context, '30/5/2026'),
            ],
          ),
        ),
      ],
    ];

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          FadeSlideIn(
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    context.l10n.greeting(name),
                    style: const TextStyle(fontSize: 30, fontWeight: FontWeight.w800),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: AppColors.navy,
                  ),
                  onPressed: () =>
                      Navigator.of(context)
                          .push(appRoute(const NotificationsScreen())),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < blocks.length; i++)
            FadeSlideIn(index: i + 1, child: blocks[i]),
        ],
      ),
    );
  }

  Widget _section(String t) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(t, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
  );

  Widget _box({
    required Widget child,
    double radius = 12,
    Color fill = AppColors.field,
  }) => Container(
    width: double.infinity,
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: fill,
      borderRadius: BorderRadius.circular(radius),
      border: Border.all(color: AppColors.primary),
    ),
    child: child,
  );

  Widget _footer(BuildContext context, String date) => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      Text(date, style: const TextStyle(fontSize: 13)),
      Row(
        children: [
          const Icon(Icons.open_in_full, size: 16),
          const SizedBox(width: 6),
          Text(context.l10n.viewDetails, style: const TextStyle(fontSize: 12)),
        ],
      ),
    ],
  );
}

class _StatusChip extends StatelessWidget {
  final bool done;
  const _StatusChip({required this.done});

  @override
  Widget build(BuildContext context) {
    final color = done ? AppColors.success : AppColors.navy;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: done ? AppColors.successBg : AppColors.field,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            done ? Icons.check_box_outlined : Icons.build,
            size: 16,
            color: color,
          ),
          const SizedBox(width: 6),
          Text(
            done ? context.l10n.statusDone : context.l10n.statusInProgress,
            style: TextStyle(color: color, fontSize: 13),
          ),
        ],
      ),
    );
  }
}
