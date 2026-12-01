
import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import 'transaction_card_widget.dart';

class TransactionHistorySection extends StatelessWidget {
  final List<Order> orders;
  final Map<int, List<OrderItem>> itemsByOrder;
  final int selectedMonth;
  final int selectedYear;

  const TransactionHistorySection({
    super.key,
    required this.orders,
    required this.itemsByOrder,
    required this.selectedMonth,
    required this.selectedYear,
  });

  static const List<String> _months = [
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  @override
  Widget build(BuildContext context) {
    final monthLabel =
        '${_months[selectedMonth - 1]} $selectedYear';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Riwayat Transaksi',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF3E2723),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$monthLabel · Terbaru lebih dulu',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF777777),
                    ),
                  ),
                ],
              ),
            ),

            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: const Color(0xFFE9EEE7),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${orders.length}',
                style: const TextStyle(
                  fontSize: 12,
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
              ),
            ),
          ),

        const SizedBox(height: 12),

        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.lock_outline,
              size: 14,
              color: Color(0xFF888888),
            ),
            SizedBox(width: 6),
            Text(
              'Laporan lokal · Tersimpan di perangkat ini',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF777777),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 32,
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
            size: 40,
            color: Color(0xFFB5A99B),
          ),
          SizedBox(height: 12),
          Text(
            'Belum ada transaksi bulan ini',
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xFF3E2723),
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Pilih bulan lain atau selesaikan pesanan di kasir untuk mulai mencatat penjualan.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              height: 1.5,
              color: Color(0xFF777777),
            ),
          ),
        ],
      ),
    );
  }
}
