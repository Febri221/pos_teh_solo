import 'package:flutter/material.dart';

import 'cashier_colors_widget.dart';

class CashierHeader extends StatelessWidget {
  const CashierHeader({super.key});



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
          
        ],
      ),
    );
  }
}