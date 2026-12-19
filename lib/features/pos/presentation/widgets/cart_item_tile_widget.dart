import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'product_card_widget.dart';
import 'cashier_formatters.dart';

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final product = item.product;
    final size = product.size.toString();
    final price = (product.price as num).toDouble();
    final cupColor = _cupColor(size);

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: const Color(0xFFF5F0E9),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Center(
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: SizedBox(
                      width: 56,
                      height: 52,
                      child: TeaCupIllustration(color: cupColor),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name.toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '$size · ${_ounce(size)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  formatRupiah(price),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              _QuantityButton(
                icon: LucideIcons.minus,
                onPressed: onDecrease,
                isDecrease: true,
              ),
              ConstrainedBox(
                constraints: const BoxConstraints(minWidth: 32, minHeight: 48),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Center(
                    child: Text(
                      '${item.quantity}',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
              _QuantityButton(
                icon: LucideIcons.plus,
                onPressed: onIncrease,
              ),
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
    final theme = Theme.of(context);
    return Material(
      color: isDecrease
          ? theme.colorScheme.surfaceContainerLowest
          : theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(9),
      child: InkWell(
        onTap: onPressed,
        borderRadius: BorderRadius.circular(9),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: isDecrease
                    ? theme.colorScheme.outline
                    : theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            child: Icon(
              icon,
              size: 16,
              color: isDecrease
                  ? theme.colorScheme.secondary
                  : theme.colorScheme.primary,
            ),
          ),
        ),
      ),
    );
  }
}
