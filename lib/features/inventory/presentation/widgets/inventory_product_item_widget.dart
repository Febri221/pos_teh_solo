import 'package:flutter/material.dart';

import '../../../../core/database/app_database.dart';
import '../../../pos/presentation/widgets/product_card_widget.dart';

class InventoryProductItem extends StatelessWidget {
  const InventoryProductItem({
    super.key,
    required this.product,
    required this.onOpname,
    required this.onDelete,
  });

  final ProductEntityData product;
  final VoidCallback onOpname;
  final VoidCallback onDelete;

  static const green = Color(0xFF1E6B45);
  static const text = Color(0xFF3E2723);
  static const muted = Color(0xFF777777);

  bool get isLowStock => product.stock <= 8;

  String get formattedPrice {
    final formatted = product.price.toStringAsFixed(0).replaceAllMapped(
          RegExp(r'\B(?=(\d{3})+(?!\d))'),
          (match) => '.',
        );

    return 'Rp $formatted';
  }

  Color get cupColor {
    final size = product.size.toLowerCase();

    if (size.contains('jumbo')) {
      return const Color(0xFF9B4F27);
    }

    if (size.contains('sedang')) {
      return const Color(0xFFB87536);
    }

    return const Color(0xFFB87935);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 11),
      decoration: const BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFEAEAEA),
            width: 0.8,
          ),
        ),
      ),
      child: Row(
        children: [
          // Tea cup illustration
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: const Color(0xFFEEEAE2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: FittedBox(
              fit: BoxFit.contain,
              child: SizedBox(
                width: 160,
                height: 104,
                child: TeaCupIllustration(
                  color: cupColor,
                ),
              ),
            ),
          ),

          const SizedBox(width: 12),

          // Product information
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: text,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${product.size} · $formattedPrice',
                  style: const TextStyle(
                    color: muted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 5),
                Row(
                  children: [
                    Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        color: isLowStock ? const Color(0xFFB65B20) : green,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 5),
                    Flexible(
                      child: Text(
                        '${isLowStock ? 'Stok menipis' : 'Tersedia'} · ${product.stock} cup',
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isLowStock ? const Color(0xFFB65B20) : green,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          // Edit stock
          IconButton(
            onPressed: onOpname,
            tooltip: 'Sesuaikan stok',
            icon: const Icon(
              Icons.edit_outlined,
              size: 17,
              color: Color(0xFF795548),
            ),
            style: IconButton.styleFrom(
              backgroundColor: Colors.white,
              side: const BorderSide(
                color: Color(0xFFE7E7E7),
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(11),
              ),
              fixedSize: const Size(40, 40),
            ),
          ),

          // More actions
          PopupMenuButton<String>(
            padding: EdgeInsets.zero,
            tooltip: 'Menu lainnya',
            offset: const Offset(0, 38),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
            color: const Color(0xFFFFFCF7),
            elevation: 5,
            icon: const Icon(
              Icons.more_vert,
              size: 18,
              color: muted,
            ),
            onSelected: (value) {
              if (value == 'delete') {
                onDelete();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem<String>(
                value: 'delete',
                height: 44,
                child: Row(
                  children: [
                    Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFEEEE),
                        borderRadius: BorderRadius.circular(9),
                      ),
                      child: const Icon(
                        Icons.delete_outline_rounded,
                        color: Color(0xFFD9534F),
                        size: 17,
                      ),
                    ),
                    const SizedBox(width: 10),
                    const Text(
                      'Hapus menu',
                      style: TextStyle(
                        color: Color(0xFFB8423E),
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
