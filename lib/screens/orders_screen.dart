import 'package:flutter/material.dart';

import '../animations.dart';
import '../data/data.dart';
import '../l10n/l10n.dart';
import '../theme.dart';
import '../widgets.dart';

/// "Ongoing requests" tab: searchable, filterable list of the user's requests.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _search = TextEditingController();
  OrderFilter _filter = OrderFilter.all;

  List<OrderSummary> _visible(AppLocalizations l) {
    final q = _search.text.trim().toLowerCase();
    return SampleData(l).orders.where((o) {
      if (!_filter.matches(o.status)) return false;
      if (q.isEmpty) return true;
      return o.number.contains(q) || o.device.toLowerCase().contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  String _filterLabel(AppLocalizations l, OrderFilter f) => switch (f) {
    OrderFilter.all => l.orderFilterAll,
    OrderFilter.inProgress => l.orderFilterInProgress,
    OrderFilter.awaiting => l.orderFilterAwaiting,
    OrderFilter.done => l.orderFilterDone,
    OrderFilter.cancelled => l.orderFilterCancelled,
  };

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = _visible(l);
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6FB),
      body: SafeArea(
        child: Column(
          children: [
            AppTopBar(l.ordersTitle, showBack: false),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(16, 6, 16, 10),
              child: TextField(
                controller: _search,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: l.ordersSearchHint,
                  hintStyle: const TextStyle(color: AppColors.hint, fontSize: 13),
                  prefixIcon: const Icon(Icons.search_rounded, color: AppColors.hint),
                  filled: true,
                  fillColor: Colors.white,
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(vertical: 13),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: const BorderSide(color: AppColors.line),
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: OrderFilter.values.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (_, i) {
                  final f = OrderFilter.values[i];
                  final on = f == _filter;
                  return Pressable(
                    onTap: () => setState(() => _filter = f),
                    child: Semantics(
                      button: true,
                      selected: on,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 220),
                        curve: Curves.easeOut,
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          color: on ? AppColors.primary : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: on ? AppColors.primary : AppColors.line,
                          ),
                        ),
                        child: Text(
                          _filterLabel(l, f),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: on ? Colors.white : AppColors.navy,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: AnimatedSwitcher(
                duration: reduceMotion(context)
                    ? Duration.zero
                    : const Duration(milliseconds: 250),
                child: items.isEmpty
                    ? Center(
                        key: const ValueKey('empty'),
                        child: Text(
                          l.ordersEmpty,
                          style: const TextStyle(
                            color: AppColors.hint,
                            fontSize: 15,
                          ),
                        ),
                      )
                    : ListView.builder(
                        key: ValueKey('${_filter.name}|${_search.text.trim()}'),
                        padding: const EdgeInsetsDirectional.fromSTEB(16, 4, 16, 16),
                        itemCount: items.length,
                        itemBuilder: (_, i) => FadeSlideIn(
                          index: i,
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: _OrderCard(
                              order: items[i],
                              onDetails: () => showMsg(context, l.orderDetailsSoon),
                            ),
                          ),
                        ),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusStyle {
  const _StatusStyle(this.background, this.foreground, this.icon);
  final Color background;
  final Color foreground;
  final IconData icon;
}

_StatusStyle _styleOf(OrderStatus s) => switch (s) {
  OrderStatus.inProgress => const _StatusStyle(
    AppColors.navBg, AppColors.navy, Icons.build_outlined),
  OrderStatus.done => const _StatusStyle(
    AppColors.successBg, AppColors.success, Icons.check_box_outlined),
  OrderStatus.awaitingApproval => const _StatusStyle(
    AppColors.warnBg, AppColors.warn, Icons.error_outline),
  OrderStatus.cancelled => const _StatusStyle(
    AppColors.dangerBg, AppColors.danger, Icons.cancel_outlined),
  OrderStatus.diagnosing => const _StatusStyle(
    Color(0xFFFAF2FE), Color(0xFF9031B8), Icons.chat_bubble_outline),
  OrderStatus.dispute => const _StatusStyle(
    AppColors.dangerBg, AppColors.danger, Icons.warning_amber_rounded),
};

String _statusLabel(AppLocalizations l, OrderStatus s) => switch (s) {
  OrderStatus.inProgress => l.orderStatusInProgress,
  OrderStatus.done => l.orderStatusDone,
  OrderStatus.awaitingApproval => l.orderStatusAwaiting,
  OrderStatus.cancelled => l.orderStatusCancelled,
  OrderStatus.diagnosing => l.orderStatusDiagnosing,
  OrderStatus.dispute => l.orderStatusDispute,
};

class _OrderCard extends StatelessWidget {
  const _OrderCard({required this.order, required this.onDetails});

  final OrderSummary order;
  final VoidCallback onDetails;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final style = _styleOf(order.status);
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: ColoredBox(
        color: Colors.white,
        child: Column(
          children: [
            Container(height: 4, color: AppColors.primary),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l.orderTitle(order.number, order.device),
                          style: const TextStyle(
                            fontSize: 14,
                            height: 24 / 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          color: style.background,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(style.icon, size: 12, color: style.foreground),
                              const SizedBox(width: 4),
                              Text(
                                _statusLabel(l, order.status),
                                style: TextStyle(
                                  fontSize: 13,
                                  height: 24 / 13,
                                  color: style.foreground,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        MaterialLocalizations.of(context).formatCompactDate(order.date),
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.hint,
                        ),
                      ),
                      const Spacer(),
                      InkWell(
                        onTap: onDetails,
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                l.orderViewDetails,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(
                                Icons.open_in_full,
                                size: 16,
                                color: AppColors.navy,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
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
