import 'off_days_section_widget.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'daily_revenue_breakdown_section_widget.dart';

class MonthlySummaryCard extends StatelessWidget {
  final List<Map<String, dynamic>> monthOptions;
  final int selectedMonth;
  final int selectedYear;
  final ValueChanged<Map<String, dynamic>?> onMonthChanged;
  final ValueChanged<DateTime> onDateTap;

  final double totalRevenue;
  final int activeDaysCount;
  final int totalOrdersCount;
  final int totalCups;
  final List<int> offDays;
  final Map<int, double> dailyRevenueByDay;

  const MonthlySummaryCard({
    super.key,
    required this.monthOptions,
    required this.selectedMonth,
    required this.selectedYear,
    required this.onMonthChanged,
    required this.totalRevenue,
    required this.activeDaysCount,
    required this.totalOrdersCount,
    required this.totalCups,
    required this.offDays,
    required this.dailyRevenueByDay,
    required this.onDateTap,
  });

  String get _formattedRevenue {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(totalRevenue);
  }

  @override
  Widget build(BuildContext context) {
    final selectedOption = monthOptions.firstWhere(
      (item) => item['month'] == selectedMonth && item['year'] == selectedYear,
    );

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: const Color(0xFFE2E7DF),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.brown.withOpacity(0.03),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEDF4ED),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.bar_chart,
                        color: Color(0xFF1E6B45),
                        size: 20,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                      decoration: BoxDecoration(
                        border: Border.all(
                          color: const Color(0xFFE6E2DC),
                        ),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<Map<String, dynamic>>(
                          value: selectedOption,
                          isDense: true,
                          icon: const Icon(
                            Icons.keyboard_arrow_down,
                            color: Color(0xFF795548),
                          ),
                          items: monthOptions.map((item) {
                            return DropdownMenuItem(
                              value: item,
                              child: Text(
                                item['name'],
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF795548),
                                ),
                              ),
                            );
                          }).toList(),
                          onChanged: onMonthChanged,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                const Text(
                  'Total pendapatan bulan ini',
                  style: TextStyle(
                    fontSize: 13,
                    color: Color(0xFF777777),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _formattedRevenue,
                  style: const TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF1E6B45),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8F9F6),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: _StatisticItem(
                          value: '$activeDaysCount hari',
                          label: 'Aktif berjualan',
                        ),
                      ),
                      Container(
                        width: 1,
                        height: 42,
                        color: const Color(0xFFE5E5E5),
                      ),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(left: 12),
                          child: _StatisticItem(
                            value: '$totalOrdersCount order',
                            label: '$totalCups cup terjual',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          OffDaysSection(
            offDays: offDays,
          ),
          DailyRevenueBreakdownSection(
            selectedMonth: selectedMonth,
            selectedYear: selectedYear,
            dailyRevenueByDay: dailyRevenueByDay,
            onDateTap: onDateTap,
          ),
        ],
      ),
    );
  }
}

class _StatisticItem extends StatelessWidget {
  final String value;
  final String label;

  const _StatisticItem({
    required this.value,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: Color(0xFF3E2723),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF777777),
          ),
        ),
      ],
    );
  }
}
