
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/database/app_database.dart';
import 'transaction_detail_widget.dart';

class TransactionCard extends StatelessWidget {
  final Order order;
  final List<OrderItem> items;
  final VoidCallback? onTap;

  const TransactionCard({
    super.key,
    required this.order,
    required this.items,
    this.onTap,
  });

  String get _formattedDate {
  return '${DateFormat(
    'd MMM yyyy, HH:mm',
    'id_ID',
  ).format(order.createdAt)} WIB';
}

  String get _formattedAmount {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(order.totalAmount);
  }

  bool get _isQris => order.paymentMethod == 'QRIS';

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE8E5DF),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor: Colors.transparent,
          splashColor: Colors.transparent,
          highlightColor: Colors.transparent,
        ),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          childrenPadding: EdgeInsets.zero,
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          iconColor: const Color(0xFF795548),
          collapsedIconColor: const Color(0xFF795548),

          title: Text(
            order.invoiceNumber,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: Color(0xFF795548),
            ),
          ),

          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 5),

              Text(
                _formattedDate,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF777777),
                ),
              ),

              const SizedBox(height: 12),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _formattedAmount,
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E6B45),
                    ),
                  ),

                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: _isQris
                          ? const Color(0xFFF2EFF8)
                          : const Color(0xFFEDF4ED),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: _isQris
                            ? const Color(0xFFDED9EB)
                            : const Color(0xFFD9E6D9),
                      ),
                    ),
                    child: Text(
                      order.paymentMethod,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _isQris
                            ? const Color(0xFF655080)
                            : const Color(0xFF1E6B45),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          children: [
            TransactionDetail(
              items: items,
              totalAmount: order.totalAmount,
            ),
          ],
        ),
      ),
    );
  }
}
