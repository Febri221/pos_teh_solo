import 'package:flutter/material.dart';
import 'core/di/injection.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/date_symbol_data_local.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID', null);

  
  await Supabase.initialize(
    url: 'https://pxowbwxxoeyjasixxzns.supabase.co',
    anonKey: 'sb_publishable_2MvJqA0ddU9aa0YqWkxyvA_Z7v7-Flb'
    );

  setupLocator();

  runApp(const TehSoloApp());
}

class TehSoloApp extends StatelessWidget {
  const TehSoloApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'POS Teh Solo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.brown),
        useMaterial3: true,
      ),
      home: const LoginScreen(), 
    );
  }
}