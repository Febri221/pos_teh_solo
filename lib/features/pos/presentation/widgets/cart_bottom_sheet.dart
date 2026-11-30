import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/di/injection.dart';
import '../../data/repositories/order_repository.dart';
import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';

import 'cart_add_item_widget.dart';
import 'cart_item_tile_widget.dart';
import 'cart_order_summary_widget.dart';
import 'cart_payment_method_selector_widget.dart';

class CartBottomSheet extends StatefulWidget {
  const CartBottomSheet({super.key});

  @override
  State<CartBottomSheet> createState() => _CartBottomSheetState();
}

class _CartBottomSheetState extends State<CartBottomSheet> {
  String _selectedPaymentMethod = 'Tunai';
  bool _isCheckingOut = false;

  static const _green = Color(0xFF206B49);
  static const _text = Color(0xFF382F2B);
  static const _muted = Color(0xFF89837F);

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.sizeOf(context).height;
final state = context.watch<CartBloc>().state;

return AnimatedContainer(
  duration: const Duration(milliseconds: 250),
  curve: Curves.easeInOut,
  height: state.items.isEmpty
      ? screenHeight * 0.68
      : screenHeight * 0.92,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
          bottom: Radius.circular(24),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: SafeArea(
        top: false,
        child: BlocBuilder<CartBloc, CartState>(
          builder: (context, state) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 18, 16, 12),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Detail pesanan',
                              style: TextStyle(
                                color: _text,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Pastikan pesanan pelanggan sudah sesuai',
                              style: TextStyle(color: _muted, fontSize: 11),
                            ),
                          ],
                        ),
                      ),
                      InkWell(
  onTap: () => Navigator.pop(context),
  borderRadius: BorderRadius.circular(6),
  child: const SizedBox(
    width: 32,
    height: 42,
    child: Icon(
      Icons.close,
      color: _muted,
      size: 22,
    ),
  ),
),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    children: [
                      if (state.items.isEmpty)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 48),
                          child: Center(
                            child: Column(
                              children: [
                                Text(
                                  'Belum ada pesanan.',
                                  style: TextStyle(
                                    color: _muted,
                                    fontSize: 13,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Pilih minuman dari menu kasir.',
                                  style: TextStyle(
                                    color: _muted,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        )
                      else
                        ...state.items.map(
                          (item) => CartItemTile(
                            item: item,
                            onDecrease: () => context
                                .read<CartBloc>()
                                .add(RemoveFromCart(item.product)),
                            onIncrease: () => context
                                .read<CartBloc>()
                                .add(AddToCart(item.product)),
                          ),
                        ),
                      const SizedBox(height: 10),
                      CartAddItemButton(
                        onPressed: () => Navigator.pop(context),
                      ),
                      const SizedBox(height: 12),
                    ],
                  ),
                ),
                const Divider(height: 1, color: Color(0xFFECEAE7)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CartOrderSummary(
                        itemCount: state.totalItemCount,
                        totalPrice: state.totalPrice,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Metode pembayaran',
                        style: TextStyle(
                          color: _text,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      CartPaymentMethodSelector(
                        selectedMethod: _selectedPaymentMethod,
                        onChanged: (method) => setState(
                          () => _selectedPaymentMethod = method,
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: state.items.isEmpty || _isCheckingOut
                              ? null
                              : () => _checkout(context, state),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _green,
                            disabledBackgroundColor: _green.withOpacity(0.45),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(11),
                            ),
                          ),
                          child: _isCheckingOut
                              ? const SizedBox(
                                  width: 19,
                                  height: 19,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Selesaikan pembayaran',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                    SizedBox(width: 9),
                                    Icon(Icons.arrow_forward, size: 16),
                                  ],
                                ),
                        ),
                      ),
                      const SizedBox(height: 9),
                      const Center(
                        child: Text(
                          'Tersimpan lokal, bahkan saat offline',
                          style: TextStyle(color: _muted, fontSize: 10),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  
  Future<void> _checkout(BuildContext context, CartState state) async {
    setState(() => _isCheckingOut = true);
    try {
      final orderRepository = sl<OrderRepository>();
      await orderRepository.checkout(
        items: state.items,
        totalAmount: state.totalPrice,
        paymentMethod: _selectedPaymentMethod,
        amountTendered: state.totalPrice,
        cashierName: 'Owner / Kasir',
      );

      if (!mounted) return;
      Navigator.pop(context);
      context.read<CartBloc>().add(ClearCart());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transaksi Berhasil ($_selectedPaymentMethod)! 🎉'),
          backgroundColor: _green,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal transaksi: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => _isCheckingOut = false);
    }
  }
}
