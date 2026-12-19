import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class CartPaymentMethodSelector extends StatelessWidget {
  const CartPaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onChanged,
  });

  final String selectedMethod;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _PaymentMethodOption(
            label: 'Tunai (Cash)',
            icon: LucideIcons.banknote,
            selected: selectedMethod == 'Tunai',
            onTap: () => onChanged('Tunai'),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _PaymentMethodOption(
            label: 'QRIS',
            icon: LucideIcons.qrCode,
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
    final theme = Theme.of(context);
    const selectedColor = Color(0xFF1E6B45);
    const selectedBackground = Color(0xFFEDF4ED);
    const unselectedBorder = Color(0xFFE7E5E4);
    const unselectedText = Color(0xFF57534E);
    return Material(
      color: selected
          ? selectedBackground
          : theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(11),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(11),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(11),
              border: Border.all(
                color: selected ? selectedColor : unselectedBorder,
              ),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    icon,
                    size: 16,
                    color: selected ? selectedColor : unselectedText,
                  ),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: selected ? selectedColor : unselectedText,
                        fontWeight:
                            selected ? FontWeight.w700 : FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
