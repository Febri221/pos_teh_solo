
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class DailyRevenueBreakdownSection extends StatefulWidget {
  final int selectedMonth;
  final int selectedYear;
  final Map<int, double> dailyRevenueByDay;
  final ValueChanged<DateTime> onDateTap;

  const DailyRevenueBreakdownSection({
    super.key,
    required this.selectedMonth,
    required this.selectedYear,
    required this.dailyRevenueByDay,
    required this.onDateTap,
  });

  @override
  State<DailyRevenueBreakdownSection> createState() =>
      _DailyRevenueBreakdownSectionState();
}

class _DailyRevenueBreakdownSectionState
    extends State<DailyRevenueBreakdownSection> {
  bool _isExpanded = false;

  String _formatCurrency(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    final days = widget.dailyRevenueByDay.keys.toList()
      ..sort((a, b) => b.compareTo(a));

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          top: BorderSide(color: Color(0xFFE2E7DF)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // HEADER YANG BISA DIKETUK
          InkWell(
            onTap: () {
              setState(() {
                _isExpanded = !_isExpanded;
              });
            },
            child: Row(
              children: [
                Icon(
                  _isExpanded
                      ? Icons.arrow_drop_up
                      : Icons.arrow_drop_down,
                  color: const Color(0xFF795548),
                ),
                const SizedBox(width: 4),
                const Expanded(
                  child: Text(
                    'Rincian pendapatan per hari',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF795548),
                    ),
                  ),
                ),
                
              ],
            ),
          ),

          // ISI RINCIAN
          if (_isExpanded) ...[
            const SizedBox(height: 12),

            if (days.isEmpty)
              const Text(
                'Belum ada transaksi bulan ini.',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF777777),
                ),
              )
            else
              ...days.map((day) {
                final date = DateTime(
                  widget.selectedYear,
                  widget.selectedMonth,
                  day,
                );

                final formattedDate = DateFormat(
                  'EEE, d MMMM',
                  'id_ID',
                ).format(date);

                return Padding(
  padding: const EdgeInsets.only(bottom: 12),
  child: InkWell(
    onTap: () {
      widget.onDateTap(date);
    },
    borderRadius: BorderRadius.circular(8),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            formattedDate,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: Color(0xFF3E2723),
            ),
          ),
          Row(
            children: [
              Text(
                _formatCurrency(
                  widget.dailyRevenueByDay[day]!,
                ),
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E6B45),
                ),
              ),
              const SizedBox(width: 6),
              const Icon(
                Icons.arrow_forward_ios,
                size: 11,
                color: Color(0xFF1E6B45),
              ),
            ],
          ),
        ],
      ),
    ),
  ),
);
              }),
          ],
        ],
      ),
    );
  }
}
