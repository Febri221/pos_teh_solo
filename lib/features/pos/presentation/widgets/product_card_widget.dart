import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'cashier_formatters.dart';

class ProductCardWidget extends StatelessWidget {
  const ProductCardWidget({
    super.key,
    required this.product,
    required this.quantity,
    required this.onTap,
  });

  final dynamic product;
  final int quantity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final name = product.name.toString();
    final size = product.size.toString();
    final price = (product.price as num).toDouble();
    final stockCount = (product.stock as num).toInt();
    final stock = stockCount.toString();
    final cupColor = _cupColor(size);

    return Material(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: theme.colorScheme.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: ColoredBox(
                        color: theme.colorScheme.surfaceContainer,
                      ),
                    ),
                    Positioned.fill(
                      child: Center(
                        child: TeaCupIllustration(color: cupColor),
                      ),
                    ),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 140),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 4),
                        decoration: BoxDecoration(
                          color: theme.colorScheme.surfaceContainerLowest,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '${_sizeName(size)} · ${_ounce(size)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.secondary,
                            fontSize: 10,
                            height: 1,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ),
                    if (quantity > 0)
                      Positioned(
                        right: 8,
                        bottom: 8,
                        child: Container(
                          constraints: const BoxConstraints(
                            minWidth: 28,
                            minHeight: 28,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary,
                            shape: BoxShape.circle,
                          ),
                          child: Text(
                            '$quantity',
                            style: theme.textTheme.labelSmall?.copyWith(
                              color: theme.colorScheme.onPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                flex: 4,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(10, 9, 9, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        formatRupiah(price),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Stok: $stock',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: stockCount <= 8
                                    ? const Color(0xFF92400E)
                                    : theme.colorScheme.onSurfaceVariant,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: theme.colorScheme.surfaceContainerHighest,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(5),
                              child: Icon(
                                LucideIcons.plus,
                                color: theme.colorScheme.primary,
                                size: 16,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  static String _sizeName(String size) {
    final normalized = size.toLowerCase();
    if (normalized.contains('jumbo') || normalized.contains('besar')) {
      return 'Jumbo';
    }
    if (normalized.contains('sedang')) {
      return 'Sedang';
    }
    return 'Kecil';
  }

  static String _ounce(String size) {
    final normalized = size.toLowerCase();
    if (normalized.contains('jumbo') || normalized.contains('besar')) {
      return '22 oz';
    }
    if (normalized.contains('sedang')) {
      return '18 oz';
    }
    return '16 oz';
  }

  static Color _cupColor(String size) {
    final normalized = size.toLowerCase();
    if (normalized.contains('jumbo') || normalized.contains('besar')) {
      return const Color(0xFF9B4F27);
    }
    if (normalized.contains('sedang')) {
      return const Color(0xFFB87536);
    }
    return const Color(0xFFB87935);
  }
}

class TeaCupIllustration extends StatelessWidget {
  const TeaCupIllustration({super.key, required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: const Size(160, 104),
        painter: _TeaCupPainter(color),
      );
}

class _TeaCupPainter extends CustomPainter {
  _TeaCupPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale =
        size.width < size.height ? size.width / 160 : size.height / 110;
    canvas.save();
    canvas.translate(
        (size.width - 160 * scale) / 2, (size.height - 110 * scale) / 2);
    canvas.scale(scale);

    final shadow = Paint()
      ..color = const Color(0xFF422D1C).withValues(alpha: 0.09);
    canvas.drawOval(
        Rect.fromCenter(center: const Offset(80, 101), width: 70, height: 10),
        shadow);

    final straw = Paint()
      ..color = const Color(0xFF394937)
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(87, 27), const Offset(96, 0), straw);

    final cup = Path()
      ..moveTo(56, 25)
      ..lineTo(65, 93)
      ..quadraticBezierTo(80, 102, 96, 93)
      ..lineTo(105, 25)
      ..close();
    canvas.drawPath(cup, Paint()..color = color);

    final ice = Paint()..color = Colors.white.withValues(alpha: 0.48);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(66, 42, 14, 14),
        const Radius.circular(2),
      ),
      ice,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(84, 55, 14, 13),
        const Radius.circular(2),
      ),
      ice,
    );

    final shine = Paint()..color = Colors.white.withValues(alpha: 0.12);
    canvas.drawPath(
      Path()
        ..moveTo(62, 39)
        ..lineTo(69, 88)
        ..quadraticBezierTo(76, 94, 81, 93)
        ..lineTo(76, 39)
        ..close(),
      shine,
    );

    canvas.drawOval(const Rect.fromLTWH(57, 20, 48, 12),
        Paint()..color = const Color(0xFFE8D0AA));
    canvas.drawOval(Rect.fromLTWH(61, 22, 40, 6), Paint()..color = color);

    final label = Path()
      ..moveTo(65, 61)
      ..quadraticBezierTo(81, 55, 97, 61)
      ..lineTo(94, 82)
      ..quadraticBezierTo(81, 89, 68, 82)
      ..close();
    canvas.drawPath(label, Paint()..color = const Color(0xFFFFF8E8));

    final textPainter = TextPainter(
      text: const TextSpan(
        text: 'TEH SOLO',
        style: TextStyle(
          color: Color(0xFF3E2723),
          fontSize: 6,
          fontWeight: FontWeight.w800,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(81 - textPainter.width / 2, 68));
    final labelAccent = Paint()
      ..color = const Color(0xFF795548)
      ..strokeWidth = 1;
    canvas.drawLine(const Offset(77, 77), const Offset(85, 77), labelAccent);
    canvas.drawLine(const Offset(79, 80), const Offset(83, 80), labelAccent);

    final leafPaint = Paint()..color = const Color(0xFF557653);
    final leafOne = Path()
      ..moveTo(106, 84)
      ..quadraticBezierTo(126, 62, 139, 75)
      ..quadraticBezierTo(132, 91, 106, 84)
      ..close();
    final leafTwo = Path()
      ..moveTo(103, 88)
      ..quadraticBezierTo(91, 70, 84, 79)
      ..quadraticBezierTo(89, 94, 103, 88)
      ..close();
    canvas.drawPath(leafOne, leafPaint);
    canvas.drawPath(leafTwo, leafPaint);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TeaCupPainter oldDelegate) =>
      oldDelegate.color != color;
}
