import 'package:flutter/material.dart';
import 'product_card_widget.dart';

class ProductGrid extends StatelessWidget {
  const ProductGrid({
    super.key,
    required this.products,
    required this.onProductTap,
    required this.productQuantities,
    this.bottomPadding = 104,
    this.controller,
  });

  final List<dynamic> products;
  final ValueChanged<dynamic> onProductTap;
  final Map<int, int> productQuantities;
  final double bottomPadding;
  final ScrollController? controller;

  @override
  Widget build(BuildContext context) {
    if (products.isEmpty) {
      final theme = Theme.of(context);
      return Center(
        child: Text(
          'Tidak ada menu untuk ukuran ini.',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = (constraints.maxWidth / 168).floor().clamp(2, 4);
        return GridView.builder(
          controller: controller,
          padding: EdgeInsets.fromLTRB(16, 0, 16, bottomPadding),
          physics: const AlwaysScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: columns,
            childAspectRatio: 0.78,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ProductCardWidget(
              product: product,
              quantity: productQuantities[product.id] ?? 0,
              onTap: () => onProductTap(product),
            );
          },
        );
      },
    );
  }
}
