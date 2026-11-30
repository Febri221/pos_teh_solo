import 'package:flutter/material.dart';

import 'cashier_colors_widget.dart';

class ProductSectionHeader extends StatelessWidget {
  const ProductSectionHeader({super.key, required this.productCount});

  final int productCount;

  @override
  Widget build(BuildContext context) {
    return Container(
      color: CashierColors.canvas,
      padding: const EdgeInsets.fromLTRB(20, 13, 20, 10),
      child: Row(
        children: [
          const Text(
            'Menu minuman',
            style: TextStyle(
              color: CashierColors.text,
              fontSize: 14,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Spacer(),
          Text(
            '$productCount menu tersedia',
            style: const TextStyle(color: CashierColors.muted, fontSize: 11),
          ),
        ],
      ),
    );
  }
}