import 'package:flutter/material.dart';

import '../../motion/fade_slide_in.dart';
import '../../motion/motion.dart';
import '../../theme.dart';
import '../shared/search_top_bar.dart';
import 'order_card.dart';
import 'order_details_screen.dart';
import 'order_models.dart';

/// "طلبات جارية" tab: searchable, filterable list of the user's orders.
class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final _search = TextEditingController();
  String _filter = kOrderFilters.first;

  List<OrderSummary> get _visible {
    final q = _search.text.trim();
    return kDemoOrders
        .where((o) =>
            orderMatchesFilter(o, _filter) && (q.isEmpty || o.title.contains(q)))
        .toList();
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = _visible;
    return Scaffold(
      backgroundColor: AppColors.chatBg,
      body: Column(
        children: [
          SearchTopBar(
            title: 'طلبات جارية',
            hint: 'ابحث برقم الطلب أو اسم الجهاز...',
            searchController: _search,
            onSearchChanged: () => setState(() {}),
            filters: kOrderFilters,
            selectedFilter: _filter,
            onFilter: (f) => setState(() => _filter = f),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: Motion.base,
              child: items.isEmpty
                  ? const _NoOrders(key: ValueKey('empty'))
                  : ListView.builder(
                      // Re-keyed per filter so the cards re-enter on change.
                      key: ValueKey(_filter),
                      padding: const EdgeInsets.fromLTRB(25, 20, 25, 24),
                      itemCount: items.length,
                      itemBuilder: (_, i) => Staggered(
                        index: i,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: OrderCard(
                            order: items[i],
                            onDetails: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) =>
                                    OrderDetailsScreen(order: items[i]),
                              ),
                            ),
                          ),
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

class _NoOrders extends StatelessWidget {
  const _NoOrders({super.key});

  @override
  Widget build(BuildContext context) => const Center(
        child: Text('ليس لديك طلبات صيانة',
            style: TextStyle(fontSize: 14, color: AppColors.slate500)),
      );
}
