import 'package:flutter/material.dart';
import 'core/di/injection.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/dashboard/presentation/screen/main_navigation_screen.dart'; // Sesuaikan jika nama file navigasinya MainNavigationScreen
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  await Supabase.initialize(
    url: 'https://pxowbwxxoeyjasixxzns.supabase.co',
    anonKey: 'sb_publishable_2MvJqA0ddU9aa0YqWkxyvA_Z7v7-Flb',
  );

  setupLocator();

  // 1. BACA STATUS SESI LOGIN DARI LOCAL STORAGE SEBELUM APLIKASI DI-RUN
  final prefs = await SharedPreferences.getInstance();
  final isLoggedIn = prefs.getBool('is_logged_in') ?? false;
  final cashierName = prefs.getString('cashier_name') ?? 'Owner';

  runApp(TehSoloApp(isLoggedIn: isLoggedIn, cashierName: cashierName));
}

class TehSoloApp extends StatelessWidget {
  final bool isLoggedIn;
  final String cashierName;
  const TehSoloApp({
    super.key, 
    required this.isLoggedIn, 
    required this.cashierName,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Teh Solo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        useMaterial3: true,
      ),
      // 2. JIKA SUDAH LOGIN, LANGSUNG KE HALAMAN UTAMA. JIKA BELUM, KE LOGIN SCREEN.
      home: isLoggedIn 
          ? MainNavigationScreen(cashierName: cashierName) 
          : const LoginScreen(), 
    );
  }
}