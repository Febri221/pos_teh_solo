import 'package:flutter/material.dart';

import 'cashier_colors_widget.dart';

class ProductSizeFilter extends StatelessWidget {
  const ProductSizeFilter({
    super.key,
    required this.selectedFilter,
    required this.onSelected,
  });

  final String selectedFilter;
  final ValueChanged<String> onSelected;

  static const filters = ['Semua', 'Kecil · 16 oz', 'Sedang · 18 oz', 'Jumbo · 22 oz'];

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.white,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      child: Row(
        children: [
          for (var index = 0; index < filters.length; index++) ...[
            if (index > 0) const SizedBox(width: 6),
            Expanded(
              child: _FilterChip(
                label: filters[index],
                selected: selectedFilter == filters[index],
                onTap: () => onSelected(filters[index]),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final parts = label.split('·');
    return Material(
      color: selected ? CashierColors.green : const Color(0xFFF4F3F0),
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          height: 48,
          child: Center(
            child: label == 'Semua'
                ? Text(
                    label,
                    style: TextStyle(
                      color: selected ? Colors.white : CashierColors.text,
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        parts.first.trim(),
                        style: TextStyle(
                          color: selected ? Colors.white : CashierColors.text,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        parts.length > 1 ? parts.last.trim() : '',
                        style: TextStyle(
                          color: selected ? Colors.white : CashierColors.text,
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}