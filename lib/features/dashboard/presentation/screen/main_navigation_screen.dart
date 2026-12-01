import 'package:flutter/material.dart';
import 'package:teh_solo_pos/features/report/presentation/screen/report_screen.dart';
import 'package:teh_solo_pos/features/shift/presentation/screens/shift_screen.dart';
import '../../../pos/presentation/screens/cashier_screen.dart';
import '../../../inventory/presentation/screens/inventory_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  const MainNavigationScreen({super.key});

  @override
  State<MainNavigationScreen> createState() => _MainNavigationPageState();
}

class _MainNavigationPageState extends State<MainNavigationScreen> {
  // Index aktif untuk Bottom Navigation
  int _currentIndex = 0;

  // Daftar halaman utama aplikasi POS Teh Solo
  // Saat ini CashierPage sudah aktif, sisanya kita buatkan placeholder dulu
  final List<Widget> _pages = [
    const CashierScreen(),
    const InventoryScreen(),
    const ReportScreen(),
    const ShiftScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: IndexedStack(
        index: _currentIndex,
        children: _pages,
      ),

      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: const Border(
            top: BorderSide(
              color: Color(0xFFECEAE7),
              width: 1,
            ),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 8,
        ),
        child: SafeArea(
          top: false,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(
                index: 0,
                icon: Icons.storefront_outlined,
                activeIcon: Icons.storefront,
                label: 'Cashier',
              ),
              _buildNavItem(
                index: 1,
                icon: Icons.inventory_2_outlined,
                activeIcon: Icons.inventory_2_outlined,
                label: 'Inventory',
              ),
              _buildNavItem(
                index: 2,
                icon: Icons.bar_chart_outlined,
                activeIcon: Icons.bar_chart_outlined,
                label: 'Report',
              ),
              _buildNavItem(
                index: 3,
                icon: Icons.access_time_outlined,
                activeIcon: Icons.access_time_outlined,
                label: 'Shift',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required int index,
    required IconData icon,
    required IconData activeIcon,
    required String label,
  }) {
    final bool isActive = _currentIndex == index;

    return Expanded(
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          splashColor: const Color(0xFF1E6B45).withOpacity(0.08),
          highlightColor: Colors.transparent,
          onTap: () {
            if (_currentIndex == index) return;

            setState(() {
              _currentIndex = index;
            });
          },
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 8),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFEDF4ED) : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isActive ? activeIcon : icon,
                  color: isActive
                      ? const Color(0xFF1E6B45)
                      : const Color(0xFF756F69),
                  size: 20,
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                    color: isActive
                        ? const Color(0xFF1E6B45)
                        : const Color(0xFF756F69),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Widget sementara untuk halaman yang belum dibuat (Placeholder)
class PlaceholderPageWidget extends StatelessWidget {
  final String title;
  const PlaceholderPageWidget({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.construction, size: 64, color: Colors.brown),
            const SizedBox(height: 16),
            Text(
              'Halaman $title\nSegera Hadir di Milestone Berikutnya!',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
