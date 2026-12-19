import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import 'transaction_card_widget.dart';

class DailyTransactionHistory extends StatelessWidget {
  final DateTime selectedDate;
  final List<Order> orders;
  final Map<int, List<OrderItem>> itemsByOrder;
  final ValueChanged<DateTime>? onTransactionTap;

  const DailyTransactionHistory({
    super.key,
    required this.selectedDate,
    required this.orders,
    required this.itemsByOrder,
    this.onTransactionTap,
  });

  String get _dateLabel {
    return DateFormat(
      'EEE, d MMMM yyyy',
      'id_ID',
    ).format(selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Riwayat Transaksi',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$_dateLabel · Terbaru lebih dulu',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF777777),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 6,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE9EEE7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${orders.length}',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E6B45),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (orders.isEmpty)
          _buildEmptyState()
        else
          ...orders.map(
            (order) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: TransactionCard(
                  order: order,
                  items: itemsByOrder[order.id] ?? [],
                  onTap: () {
                    onTransactionTap?.call(order.createdAt);
                  },
                )),
          ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE8E5DF),
        ),
      ),
      child: const Column(
        children: [
          Icon(
            Icons.receipt_long_outlined,
            size: 36,
            color: Color(0xFFB5A99B),
          ),
          SizedBox(height: 10),
          Text(
            'Belum ada transaksi',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3E2723),
            ),
          ),
          SizedBox(height: 5),
          Text(
            'Belum ada penjualan pada tanggal ini.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: Color(0xFF777777),
            ),
          ),
        ],
      ),
    );
  }
}
