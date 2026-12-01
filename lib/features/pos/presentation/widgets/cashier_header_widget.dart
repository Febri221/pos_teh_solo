import 'package:flutter/material.dart';

import 'cashier_colors_widget.dart';

class CashierHeader extends StatelessWidget {
  const CashierHeader({super.key, required this.onLogout});

  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(20, 16, 18, 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Mau pesan apa?',
                  style: TextStyle(
                    color: CashierColors.text,
                    fontSize: 20,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.45,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  'Halo, Owner. Semangat jualannya!',
                  style: TextStyle(color: CashierColors.muted, fontSize: 12),
                ),
              ],
            ),
          ),
          // const SizedBox(width: 8),
          // OutlinedButton(
          //   onPressed: onLogout,
          //   style: OutlinedButton.styleFrom(
          //     foregroundColor: CashierColors.text,
          //     side: const BorderSide(color: Color(0xFFE8DED4)),
          //     backgroundColor: const Color(0xFFFCFAF7),
          //     padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          //     minimumSize: const Size(0, 42),
          //     shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          //     textStyle: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          //   ),
          //   child: const Text('Keluar Akun'),
          // ),
        ],
      ),
    );
  }
}