
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DailyRevenueCard extends StatelessWidget {
  final DateTime selectedDate;
  final double totalRevenue;
  final int totalOrders;
  final int totalCups;

  const DailyRevenueCard({
    super.key,
    required this.selectedDate,
    required this.totalRevenue,
    required this.totalOrders,
    required this.totalCups,
  });

  String get _formattedRevenue {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(totalRevenue);
  }

  String get _formattedDate {
    return DateFormat(
      'EEE, d MMMM yyyy',
      'id_ID',
    ).format(selectedDate);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFEDF4ED),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Pendapatan hari ini',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: Color(0xFF47745B),
            ),
          ),

          const SizedBox(height: 2),

          Text(
            _formattedDate,
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF777777),
            ),
          ),

          const SizedBox(height: 6),

          Text(
            _formattedRevenue,
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.w800,
              color: Color(0xFF1E6B45),
            ),
          ),

          const SizedBox(height: 4),

          Text(
            '$totalOrders transaksi · $totalCups cup terjual',
            style: const TextStyle(
              fontSize: 11,
              color: Color(0xFF47745B),
            ),
          ),
        ],
      ),
    );
  }
}
