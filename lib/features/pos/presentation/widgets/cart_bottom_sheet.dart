import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
  const CartBottomSheet({
    super.key,
    this.embedded = false,
    this.onAddMore,
  }) : assert(!embedded || onAddMore != null);

  final bool embedded;
  final VoidCallback? onAddMore;

  @override
  State<CartBottomSheet> createState() => _CartBottomSheetState();
}

class _CartBottomSheetState extends State<CartBottomSheet> {
  String _selectedPaymentMethod = 'Tunai';
  bool _isCheckingOut = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final screenHeight = MediaQuery.sizeOf(context).height;
    final state = context.watch<CartBloc>().state;

    final panelContent = SafeArea(
      top: false,
      child: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 16, 16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Detail pesanan',
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: theme.colorScheme.onSurface,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Pastikan pesanan pelanggan sudah sesuai',
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!widget.embedded)
                      IconButton(
                        onPressed: () => Navigator.pop(context),
                        tooltip: 'Tutup pesanan',
                        icon: Icon(
                          LucideIcons.x,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 48,
                          minHeight: 48,
                        ),
                      ),
                  ],
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: [
                    if (state.items.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 48),
                        child: Center(
                          child: Column(
                            children: [
                              Text(
                                'Belum ada pesanan.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Pilih minuman dari menu kasir.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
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
                    const SizedBox(height: 12),
                    CartAddItemButton(
                      onPressed: widget.embedded
                          ? widget.onAddMore!
                          : () => Navigator.pop(context),
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              ),
              Divider(height: 1, color: theme.colorScheme.outlineVariant),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    CartOrderSummary(
                      itemCount: state.totalItemCount,
                      totalPrice: state.totalPrice,
                    ),
                    const SizedBox(height: 20),
                    Text(
                      'Metode pembayaran',
                      style: theme.textTheme.titleSmall?.copyWith(
                        color: theme.colorScheme.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 12),
                    CartPaymentMethodSelector(
                      selectedMethod: _selectedPaymentMethod,
                      onChanged: (method) => setState(
                        () => _selectedPaymentMethod = method,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 48),
                      child: SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: state.items.isEmpty || _isCheckingOut
                              ? null
                              : () => _checkout(context, state),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: theme.colorScheme.primary,
                            disabledBackgroundColor: const Color(0xFF78716C),
                            foregroundColor: theme.colorScheme.onPrimary,
                            disabledForegroundColor:
                                theme.colorScheme.onPrimary,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 14,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: _isCheckingOut
                              ? SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: theme.colorScheme.onPrimary,
                                  ),
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Flexible(
                                      child: Text(
                                        'Selesaikan pembayaran',
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                          fontWeight: FontWeight.w700,
                                          color: theme.colorScheme.onPrimary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 9),
                                    Icon(
                                      LucideIcons.arrowRight,
                                      size: 18,
                                      color: theme.colorScheme.onPrimary,
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Center(
                      child: Text(
                        'Tersimpan lokal, bahkan saat offline',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );

    final decoration = BoxDecoration(
      color: theme.colorScheme.surfaceContainerLowest,
      borderRadius: widget.embedded
          ? BorderRadius.circular(16)
          : const BorderRadius.vertical(
              top: Radius.circular(24),
            ),
    );

    if (widget.embedded) {
      return Container(
        decoration: decoration,
        clipBehavior: Clip.antiAlias,
        child: panelContent,
      );
    }

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      height: state.items.isEmpty ? screenHeight * 0.68 : screenHeight * 0.92,
      decoration: decoration,
      clipBehavior: Clip.antiAlias,
      child: panelContent,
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
      if (!widget.embedded) Navigator.pop(context);
      context.read<CartBloc>().add(ClearCart());
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Transaksi Berhasil ($_selectedPaymentMethod)! 🎉'),
          backgroundColor: Theme.of(context).colorScheme.primary,
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal transaksi: $error'),
          backgroundColor: Theme.of(context).colorScheme.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _isCheckingOut = false);
    }
  }
}
