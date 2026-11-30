import 'package:flutter/material.dart';

import 'cashier_colors_widget.dart';

class ProductCardWidget extends StatelessWidget {
  const ProductCardWidget({super.key, required this.product, required this.onTap});

  final dynamic product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final name = product.name.toString();
    final size = product.size.toString();
    final price = (product.price as num).toDouble();
    final stock = product.stock.toString();
    final cupColor = _cupColor(size);

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: CashierColors.border, width: 0.8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                flex: 5,
                child: Stack(
                  children: [
                    const Positioned.fill(child: ColoredBox(color: CashierColors.cream)),
                    Positioned.fill(child: Center(child: TeaCupIllustration(color: cupColor))),
                    Positioned(
                      top: 8,
                      left: 8,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.96),
                          borderRadius: BorderRadius.circular(5),
                        ),
                        child: Text(
                          '${_sizeName(size)} · ${_ounce(size)}',
                          style: const TextStyle(
                            color: Color(0xFF9A725B),
                            fontSize: 9,
                            height: 1,
                            fontWeight: FontWeight.w600,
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
                        style: const TextStyle(
                          color: CashierColors.text,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Rp ${price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: CashierColors.green,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Stok: $stock',
                              style: const TextStyle(color: CashierColors.muted, fontSize: 10),
                            ),
                          ),
                          Container(
                            width: 23,
                            height: 23,
                            decoration: BoxDecoration(
                              color: CashierColors.paleGreen,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Icon(Icons.add, color: CashierColors.green, size: 16),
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
    if (normalized.contains('jumbo') || normalized.contains('besar')) return 'Jumbo';
    if (normalized.contains('sedang')) return 'Sedang';
    return 'Kecil';
  }

  static String _ounce(String size) {
    final normalized = size.toLowerCase();
    if (normalized.contains('jumbo') || normalized.contains('besar')) return '22 oz';
    if (normalized.contains('sedang')) return '18 oz';
    return '16 oz';
  }

  static Color _cupColor(String size) {
    final normalized = size.toLowerCase();
    if (normalized.contains('jumbo') || normalized.contains('besar')) return const Color(0xFF9B4F27);
    if (normalized.contains('sedang')) return const Color(0xFFB87536);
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
    final scale = size.width < size.height ? size.width / 160 : size.height / 110;
    canvas.save();
    canvas.translate((size.width - 160 * scale) / 2, (size.height - 110 * scale) / 2);
    canvas.scale(scale);

    final shadow = Paint()..color = const Color(0xFF5B4938).withOpacity(0.10);
    canvas.drawOval(Rect.fromCenter(center: const Offset(80, 101), width: 70, height: 10), shadow);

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

    final shine = Paint()..color = Colors.white.withOpacity(0.20);
    canvas.drawPath(
      Path()
        ..moveTo(62, 39)
        ..lineTo(69, 88)
        ..quadraticBezierTo(76, 94, 81, 93)
        ..lineTo(76, 39)
        ..close(),
      shine,
    );

    canvas.drawOval(const Rect.fromLTWH(57, 20, 48, 12), Paint()..color = const Color(0xFFE8D0AA));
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
        style: TextStyle(color: Color(0xFF49352A), fontSize: 7, fontWeight: FontWeight.w900),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    textPainter.paint(canvas, Offset(81 - textPainter.width / 2, 68));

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
  bool shouldRepaint(covariant _TeaCupPainter oldDelegate) => oldDelegate.color != color;
}