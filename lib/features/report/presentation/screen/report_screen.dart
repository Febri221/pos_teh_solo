
import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/sync_service.dart';

import '../widgets/report_header_widget.dart';
import '../widgets/monthly_summary_card_widget.dart';
import '../widgets/transaction_history_section_widget.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final AppDatabase _database = sl<AppDatabase>();

  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  late Stream<Map<String, dynamic>> _reportStream;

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

  List<Map<String, dynamic>> get _monthOptions {
    final now = DateTime.now();

    return List.generate(6, (index) {
      final date = DateTime(now.year, now.month - index, 1);

      return {
        'month': date.month,
        'year': date.year,
        'name': '${_months[date.month - 1]} ${date.year}',
      };
    });
  }

  @override
void initState() {
  super.initState();

  _reportStream = _watchReportData(
    _selectedYear,
    _selectedMonth,
  );
}

  
Stream<Map<String, dynamic>> _watchReportData(
  int year,
  int month,
) {
  final startDate = DateTime(year, month, 1);
  final endDate = DateTime(year, month + 1, 1);

  final ordersQuery = _database.select(_database.orders)
    ..where(
      (t) =>
          t.createdAt.isBiggerOrEqualValue(startDate) &
          t.createdAt.isSmallerThanValue(endDate),
    )
    ..orderBy([
      (t) => OrderingTerm.desc(t.createdAt),
    ]);

  // Dengarkan perubahan tabel orders.
  return ordersQuery.watch().asyncMap((orders) async {
    // Ambil semua item dari order yang ditemukan.
    final orderItems = orders.isEmpty
        ? <OrderItem>[]
        : await (_database.select(_database.orderItems)
              ..where(
                (t) => t.orderId.isIn(
                  orders.map((order) => order.id),
                ),
              ))
            .get();

    final Map<int, List<OrderItem>> itemsByOrder = {};

    for (final item in orderItems) {
      itemsByOrder.putIfAbsent(
        item.orderId,
        () => [],
      ).add(item);
    }

    final totalRevenue = orders.fold<double>(
      0,
      (total, order) => total + order.totalAmount,
    );

    final activeDays = orders
        .map((order) => order.createdAt.day)
        .toSet();

    final totalCups = orderItems.fold<int>(
      0,
      (total, item) => total + item.quantity,
    );

    final now = DateTime.now();

    final lastElapsedDay =
        year == now.year && month == now.month
            ? now.day - 1
            : year < now.year ||
                    (year == now.year && month < now.month)
                ? DateTime(year, month + 1, 0).day
                : 0;

    final firstRecordedDay = activeDays.isEmpty
        ? lastElapsedDay + 1
        : activeDays.reduce(
            (a, b) => a < b ? a : b,
          );

    final offDays = <int>[];

    for (
      int day = firstRecordedDay;
      day <= lastElapsedDay;
      day++
    ) {
      if (!activeDays.contains(day)) {
        offDays.add(day);
      }
    }

    return {
      'orders': orders,
      'itemsByOrder': itemsByOrder,
      'totalRevenue': totalRevenue,
      'activeDaysCount': activeDays.length,
      'totalOrdersCount': orders.length,
      'totalCups': totalCups,
      'offDays': offDays,
    };
  });
}


 void _onMonthChanged(Map<String, dynamic>? value) {
  if (value == null) return;

  setState(() {
    _selectedMonth = value['month'] as int;
    _selectedYear = value['year'] as int;

    _reportStream = _watchReportData(
      _selectedYear,
      _selectedMonth,
    );
  });
}
  Future<void> _handleCloudSync() async {
    try {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sedang menyinkronkan data ke cloud...'),
          duration: Duration(seconds: 1),
        ),
      );

      final syncService = SyncService(_database);
      await syncService.fullSync();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Sinkronisasi berhasil! Data aman di Cloud.'),
          backgroundColor: Color(0xFF1E6B45),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal sinkron: Pastikan internet aktif! ($e)'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFBF7),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ReportHeader(
              onSync: _handleCloudSync,
            ),

            Expanded(
              child: StreamBuilder<Map<String, dynamic>>(
                stream: _reportStream,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: Color(0xFF1E6B45),
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 40,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 12),
                          const Text(
                            'Gagal memuat laporan.',
                          ),
                          TextButton(
                            onPressed: () {
                              setState(() {
  _reportStream = _watchReportData(
    _selectedYear,
    _selectedMonth,
  );
});
                            },
                            child: const Text('Coba lagi'),
                          ),
                        ],
                      ),
                    );
                  }

                  final data = snapshot.data!;

                  final orders = data['orders'] as List<Order>;

                  final itemsByOrder =
                      data['itemsByOrder']
                          as Map<int, List<OrderItem>>;

                  final totalRevenue =
                      data['totalRevenue'] as double;

                  final activeDaysCount =
                      data['activeDaysCount'] as int;

                  final totalOrdersCount =
                      data['totalOrdersCount'] as int;

                  final totalCups =
                      data['totalCups'] as int;

                  final offDays =
                      data['offDays'] as List<int>;

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      16,
                      4,
                      16,
                      100,
                    ),
                    children: [
                      MonthlySummaryCard(
                        monthOptions: _monthOptions,
                        selectedMonth: _selectedMonth,
                        selectedYear: _selectedYear,
                        onMonthChanged: _onMonthChanged,
                        totalRevenue: totalRevenue,
                        activeDaysCount: activeDaysCount,
                        totalOrdersCount: totalOrdersCount,
                        totalCups: totalCups,
                        offDays: offDays,
                      ),

                      const SizedBox(height: 24),

                      TransactionHistorySection(
                        orders: orders,
                        itemsByOrder: itemsByOrder,
                        selectedMonth: _selectedMonth,
                        selectedYear: _selectedYear,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
