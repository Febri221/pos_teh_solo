import 'package:flutter/material.dart';

class CartPaymentMethodSelector extends StatelessWidget {
  const CartPaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onChanged,
  });

  final String selectedMethod;
  final ValueChanged<String> onChanged;

  static const _green = Color(0xFF39805A);

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PaymentMethodOption(
            label: 'Tunai (Cash)',
            icon: Icons.payments,
            selected: selectedMethod == 'Tunai',
            onTap: () => onChanged('Tunai'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PaymentMethodOption(
            label: 'QRIS',
            icon: Icons.qr_code_2,
            selected: selectedMethod == 'QRIS',
            onTap: () => onChanged('QRIS'),
          ),
        ),
      ],
    );
  }
}

class _PaymentMethodOption extends StatelessWidget {
  const _PaymentMethodOption({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? const Color(0xFFEDF4EF) : Colors.white,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: Container(
          height: 42,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(11),
            border: Border.all(
              color: selected
                  ? const Color(0xFF6DA685)
                  : const Color(0xFFE9E7E4),
              width: selected ? 1.3 : 1,
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 13,
                color: selected ? const Color(0xFF39805A) : const Color(0xFF77716D),
              ),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  color: selected ? const Color(0xFF39805A) : const Color(0xFF77716D),
                  fontSize: 11,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}