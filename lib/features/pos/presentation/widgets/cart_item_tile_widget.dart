import 'package:flutter/material.dart';

import 'product_card_widget.dart';

class CartItemTile extends StatelessWidget {
  const CartItemTile({
    super.key,
    required this.item,
    required this.onDecrease,
    required this.onIncrease,
  });

  final dynamic item;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  static const _green = Color(0xFF206B49);
  static const _text = Color(0xFF382F2B);
  static const _muted = Color(0xFF89837F);

  @override
  Widget build(BuildContext context) {
    final product = item.product;
    final size = product.size.toString();
    final price = (product.price as num).toDouble();
    final cupColor = _cupColor(size);

    return Container(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      margin: const EdgeInsets.only(bottom: 2),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFFF0EEEB))),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 48,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F1EA),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 54,
                      height: 48,
                      child: TeaCupIllustration(color: cupColor),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 11),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name.toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: _text,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$size · ${_ounce(size)}',
                      style: const TextStyle(color: _muted, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Rp ${price.toStringAsFixed(0)}',
                  style: const TextStyle(
                    color: _green,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              _QuantityButton(
                icon: Icons.remove,
                onPressed: onDecrease,
                isDecrease: true,
              ),
              SizedBox(
                width: 29,
                child: Center(
                  child: Text(
                    '${item.quantity}',
                    style: const TextStyle(
                      color: _text,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              _QuantityButton(icon: Icons.add, onPressed: onIncrease),
            ],
          ),
        ],
      ),
    );
  }

  static String _ounce(String size) {
    final value = size.toLowerCase();
    if (value.contains('jumbo') || value.contains('besar')) return '22 oz';
    if (value.contains('sedang')) return '18 oz';
    return '16 oz';
  }

  static Color _cupColor(String size) {
    final value = size.toLowerCase();
    if (value.contains('jumbo') || value.contains('besar')) {
      return const Color(0xFF9B4F27);
    }
    if (value.contains('sedang')) return const Color(0xFFB87536);
    return const Color(0xFFB87935);
  }
}

class _QuantityButton extends StatelessWidget {
  const _QuantityButton({
    required this.icon,
    required this.onPressed,
    this.isDecrease = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final bool isDecrease;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isDecrease ? Colors.white : const Color(0xFFEAF3ED),
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(9),
        child: Container(
          width: 39,
          height: 39,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(9),
            border: Border.all(
              color: isDecrease
                  ? const Color(0xFFE8E6E3)
                  : const Color(0xFFEAF3ED),
            ),
          ),
          child: Icon(
            icon,
            size: 15,
            color: isDecrease
                ? const Color(0xFF9B928C)
                : const Color(0xFF4D8A69),
          ),
        ),
      ),
    );
  }
}