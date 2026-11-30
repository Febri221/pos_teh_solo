import 'package:flutter/material.dart';

class CartOrderSummary extends StatelessWidget {
  const CartOrderSummary({
    super.key,
    required this.itemCount,
    required this.totalPrice,
  });

  final int itemCount;
  final num totalPrice;

  static const _text = Color(0xFF382F2B);
  static const _muted = Color(0xFF89837F);

  @override
  Widget build(BuildContext context) {
    final formattedPrice = 'Rp ${totalPrice.toStringAsFixed(0)}';
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
             Text(
              'Subtotal ($itemCount item)',
              style: TextStyle(color: _muted, fontSize: 12),
            ),
            Text(
              formattedPrice,
              style: const TextStyle(color: _muted, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Total pembayaran',
              style: TextStyle(
                color: _text,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
            Text(
              formattedPrice,
              style: const TextStyle(
                color: _text,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    );
  }
}