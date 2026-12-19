
import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import 'daily_revenue_card_widget.dart';
import 'report_date_selector_widget.dart';
import 'daily_transaction_history_widget.dart';

class DailyReportWidget extends StatelessWidget {
  final DateTime selectedDate;
  final List<Order> orders;
  final Map<int, List<OrderItem>> itemsByOrder;
  final ValueChanged<DateTime> onDateChanged;
  final ValueChanged<DateTime> onTransactionTap;

  const DailyReportWidget({
    super.key,
    required this.selectedDate,
    required this.orders,
    required this.itemsByOrder,
    required this.onDateChanged,
    required this.onTransactionTap,
  });

  @override
  Widget build(BuildContext context) {
    final totalRevenue = orders.fold<double>(
      0,
      (total, order) => total + order.totalAmount,
    );

    final totalCups = orders.fold<int>(
      0,
      (total, order) {
        final items = itemsByOrder[order.id] ?? [];
        return total +
            items.fold<int>(
              0,
              (sum, item) => sum + item.quantity,
            );
      },
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
      children: [
        DailyRevenueCard(
          selectedDate: selectedDate,
          totalRevenue: totalRevenue,
          totalOrders: orders.length,
          totalCups: totalCups,
        ),

        const SizedBox(height: 12),

        ReportDateSelector(
          selectedDate: selectedDate,
          onDateChanged: onDateChanged,
        ),

        const SizedBox(height: 20),

        DailyTransactionHistory(
          selectedDate: selectedDate,
          orders: orders,
          itemsByOrder: itemsByOrder,
          onTransactionTap: onTransactionTap,
        ),
      ],
    );
  }
}
