import 'package:drift/drift.dart' hide Column;
import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/services/sync_service.dart';

import '../widgets/report_header_widget.dart';
import '../widgets/monthly_summary_card_widget.dart';
import '../widgets/transaction_history_section_widget.dart';
import '../widgets/daily_report_widget.dart';

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  final AppDatabase _database = sl<AppDatabase>();

  int _selectedMonth = DateTime.now().month;
  int _selectedYear = DateTime.now().year;

  DateTime _selectedDate = DateTime.now();
  bool _isDailyReport = true;

  late Stream<Map<String, dynamic>> _reportStream;
  late Stream<Map<String, dynamic>> _dailyReportStream;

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

    _dailyReportStream = _watchDailyReportData(
      _selectedDate,
    );
  }

  // =========================================================
  // MONTHLY REPORT - LOGIC LAMA DIPERTAHANKAN
  // =========================================================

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

    return ordersQuery.watch().asyncMap((orders) async {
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
        itemsByOrder.putIfAbsent(item.orderId, () => []).add(item);
      }

      final totalRevenue = orders.fold<double>(
        0,
        (total, order) => total + order.totalAmount,
      );

      final Map<int, double> dailyRevenueByDay = {};

      for (final order in orders) {
        final day = order.createdAt.day;

        dailyRevenueByDay[day] =
            (dailyRevenueByDay[day] ?? 0) + order.totalAmount;
      }

      final activeDays = orders.map((order) => order.createdAt.day).toSet();

      final totalCups = orderItems.fold<int>(
        0,
        (total, item) => total + item.quantity,
      );

      final now = DateTime.now();

      final lastElapsedDay = year == now.year && month == now.month
          ? now.day - 1
          : year < now.year || (year == now.year && month < now.month)
              ? DateTime(year, month + 1, 0).day
              : 0;

      final firstRecordedDay = activeDays.isEmpty
          ? lastElapsedDay + 1
          : activeDays.reduce((a, b) => a < b ? a : b);

      final offDays = <int>[];

      for (int day = firstRecordedDay; day <= lastElapsedDay; day++) {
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
        'dailyRevenueByDay': dailyRevenueByDay,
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

  // =========================================================
  // DAILY REPORT - STREAM BARU
  // =========================================================

  Stream<Map<String, dynamic>> _watchDailyReportData(
    DateTime date,
  ) {
    final startDate = DateTime(
      date.year,
      date.month,
      date.day,
    );

    final endDate = startDate.add(
      const Duration(days: 1),
    );

    final ordersQuery = _database.select(_database.orders)
      ..where(
        (t) =>
            t.createdAt.isBiggerOrEqualValue(startDate) &
            t.createdAt.isSmallerThanValue(endDate),
      )
      ..orderBy([
        (t) => OrderingTerm.desc(t.createdAt),
      ]);

    return ordersQuery.watch().asyncMap((orders) async {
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
        itemsByOrder.putIfAbsent(item.orderId, () => []).add(item);
      }

      final totalRevenue = orders.fold<double>(
        0,
        (total, order) => total + order.totalAmount,
      );

      final totalCups = orderItems.fold<int>(
        0,
        (total, item) => total + item.quantity,
      );

      return {
        'orders': orders,
        'itemsByOrder': itemsByOrder,
        'totalRevenue': totalRevenue,
        'totalCups': totalCups,
      };
    });
  }

  void _onDateChanged(DateTime date) {
    setState(() {
      _selectedDate = DateTime(
        date.year,
        date.month,
        date.day,
      );

      _dailyReportStream = _watchDailyReportData(
        _selectedDate,
      );
    });
  }

  // =========================================================
  // PERIOD TABS
  // =========================================================

  Widget _buildPeriodTabs() {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFFE8E5DF),
        ),
      ),
      child: Row(
        children: [
          _buildPeriodTab(
            label: 'Harian',
            selected: _isDailyReport,
            onTap: () {
              if (!_isDailyReport) {
                setState(() => _isDailyReport = true);
              }
            },
          ),
          _buildPeriodTab(
            label: 'Bulanan',
            selected: !_isDailyReport,
            onTap: () {
              if (_isDailyReport) {
                setState(() => _isDailyReport = false);
              }
            },
          ),
        ],
      ),
    );
  }

  Widget _buildPeriodTab({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          height: 34,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF087B57) : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: selected ? Colors.white : const Color(0xFF795548),
            ),
          ),
        ),
      ),
    );
  }

  // =========================================================
  // DAILY CONTENT
  // =========================================================

  Widget _buildDailyContent() {
    return StreamBuilder<Map<String, dynamic>>(
      stream: _dailyReportStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF1E6B45),
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildErrorState(
            onRetry: () {
              setState(() {
                _dailyReportStream = _watchDailyReportData(
                  _selectedDate,
                );
              });
            },
          );
        }

        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final data = snapshot.data!;

        return DailyReportWidget(
          selectedDate: _selectedDate,
          orders: data['orders'] as List<Order>,
          itemsByOrder: data['itemsByOrder'] as Map<int, List<OrderItem>>,
          onDateChanged: _onDateChanged,
          onTransactionTap: _openDailyReport,
        );
      },
    );
  }


  void _openDailyReport(DateTime date) {
  setState(() {
    _selectedDate = DateTime(date.year, date.month, date.day);
    _isDailyReport = true;
    _dailyReportStream = _watchDailyReportData(_selectedDate);
  });
}
  // =========================================================
  // MONTHLY CONTENT - WIDGET LAMA DIPERTAHANKAN
  // =========================================================

  Widget _buildMonthlyContent() {
    return StreamBuilder<Map<String, dynamic>>(
      stream: _reportStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting &&
            !snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(
              color: Color(0xFF1E6B45),
            ),
          );
        }

        if (snapshot.hasError) {
          return _buildErrorState(
            onRetry: () {
              setState(() {
                _reportStream = _watchReportData(
                  _selectedYear,
                  _selectedMonth,
                );
              });
            },
          );
        }

        if (!snapshot.hasData) {
          return const SizedBox.shrink();
        }

        final data = snapshot.data!;

        // EKSTRAKSI AMAN DARI POTENSI NULL ATAU SALAH TIPE
        final orders = (data['orders'] as List?)?.cast<Order>() ?? [];
        final itemsByOrder =
            (data['itemsByOrder'] as Map?)?.cast<int, List<OrderItem>>() ?? {};

        // Menggunakan num? agar aman jika mengembalikan int ataupun double
        final totalRevenue = (data['totalRevenue'] as num?)?.toDouble() ?? 0.0;
        final activeDaysCount = (data['activeDaysCount'] as num?)?.toInt() ?? 0;
        final totalOrdersCount =
            (data['totalOrdersCount'] as num?)?.toInt() ?? 0;
        final totalCups = (data['totalCups'] as num?)?.toInt() ?? 0;

        final offDays = (data['offDays'] as List?)?.cast<int>() ?? [];

        final dailyRevenueByDay =
    (data['dailyRevenueByDay'] as Map?)?.map(
          (key, value) => MapEntry(
            (key as num).toInt(),
            (value as num).toDouble(),
          ),
        ) ??
        <int, double>{};

        

        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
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
              dailyRevenueByDay: dailyRevenueByDay,
              onDateTap: _openDailyReport,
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
    );
  }

  // =========================================================
  // SHARED ERROR STATE
  // =========================================================

  Widget _buildErrorState({
    required VoidCallback onRetry,
  }) {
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
          const Text('Gagal memuat laporan.'),
          TextButton(
            onPressed: onRetry,
            child: const Text('Coba lagi'),
          ),
        ],
      ),
    );
  }

  // =========================================================
  // CLOUD SYNC
  // =========================================================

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
          content: Text(
            'Sinkronisasi berhasil! Data aman di Cloud.',
          ),
          backgroundColor: Color(0xFF1E6B45),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Gagal sinkron: Pastikan internet aktif! ($e)',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }
  

  // =========================================================
  // BUILD
  // =========================================================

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
            _buildPeriodTabs(),
            Expanded(
              child: _isDailyReport
                  ? _buildDailyContent()
                  : _buildMonthlyContent(),
            ),
          ],
        ),
      ),
    );
  }
}
