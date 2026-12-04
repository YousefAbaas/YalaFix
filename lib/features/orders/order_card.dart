import 'package:flutter/material.dart';

import '../../motion/pressable.dart';
import '../../theme.dart';
import 'order_models.dart';

/// Order row card (Figma "orders" component): 4pt primary top border, 12pt
/// radius, status pill + bold title, then "عرض التفاصيل" and the date.
class OrderCard extends StatelessWidget {
  final OrderSummary order;
  final VoidCallback onDetails;
  const OrderCard({super.key, required this.order, required this.onDetails});

  @override
  Widget build(BuildContext context) {
    final s = order.status;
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
                          order.title,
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
                          color: s.background,
                          borderRadius: BorderRadius.circular(32),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(s.icon, size: 12, color: s.foreground),
                              const SizedBox(width: 4),
                              Text(
                                s.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  height: 24 / 14,
                                  color: s.foreground,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Text(
                        order.date,
                        style: TextStyle(
                          fontSize: 14,
                          height: 24 / 14,
                          color: s == OrderStatus.dispute
                              ? AppColors.ink
                              : AppColors.slate400,
                        ),
                      ),
                      const Spacer(),
                      Pressable(
                        child: InkWell(
                          onTap: onDetails,
                          borderRadius: BorderRadius.circular(6),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'عرض التفاصيل',
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 20 / 12,
                                  color: AppColors.ink,
                                ),
                              ),
                              SizedBox(width: 4),
                              Icon(Icons.open_in_full,
                                  size: 17, color: AppColors.ink),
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
