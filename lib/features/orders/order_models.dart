import 'package:flutter/material.dart';

/// Order lifecycle states with the exact pill colours from Figma.
enum OrderStatus {
  inProgress('قيد التنفيذ', Color(0xFFE2E8F0), Color(0xFF183065), Icons.build_outlined),
  done('تم الإنجاز', Color(0xFFBBF7D0), Color(0xFF08444A), Icons.check_box_outlined),
  awaitingApproval(
      'بانتظار موافقتك', Color(0xFFEFD7B3), Color(0xFF6C4204), Icons.error_outline),
  cancelled('ملغى', Color(0xFFFECACA), Color(0xFFB91C1C), Icons.cancel_outlined),
  diagnosing(
      'جارٍ التشخيص', Color(0xFFFAF2FE), Color(0xFF9031B8), Icons.chat_bubble_outline),
  dispute('اعتراض', Color(0xFFFECACA), Color(0xFFB91C1C), Icons.warning_amber_rounded);

  final String label;
  final Color background;
  final Color foreground;
  final IconData icon;
  const OrderStatus(this.label, this.background, this.foreground, this.icon);
}

class OrderSummary {
  final String title;
  final String date;
  final OrderStatus status;
  const OrderSummary(this.title, this.date, this.status);
}

/// Filter chips of the orders screen and the statuses each one shows.
const kOrderFilters = [
  'الكل',
  'قيد التنفيذ',
  'بانتظار الموافقة',
  'تم الإنجاز',
  'ملغاة',
];

bool orderMatchesFilter(OrderSummary o, String filter) => switch (filter) {
      'قيد التنفيذ' =>
        o.status == OrderStatus.inProgress || o.status == OrderStatus.diagnosing,
      'بانتظار الموافقة' => o.status == OrderStatus.awaitingApproval,
      'تم الإنجاز' => o.status == OrderStatus.done,
      'ملغاة' => o.status == OrderStatus.cancelled,
      _ => true,
    };

/// Placeholder data (the exact rows of the Figma "Orders" frame).
const kDemoOrders = [
  OrderSummary('طلب  #1239 -خلل في المايكرويف  ', '30/5/2026', OrderStatus.done),
  OrderSummary('طلب  #4567 -السخان معطل', '30/5/2026', OrderStatus.inProgress),
  OrderSummary('طلب  #4578 - Redmi not 11s', '30/5/2026', OrderStatus.awaitingApproval),
  OrderSummary('طلب  #5678 -التلفاز لايعمل', '30/5/2026', OrderStatus.cancelled),
  OrderSummary('طلب  #0987 -السيشوار يصدر صوتاً', '30/5/2026', OrderStatus.diagnosing),
  OrderSummary('طلب  #1239 -تسرب غاز', '30/5/2026', OrderStatus.dispute),
];
