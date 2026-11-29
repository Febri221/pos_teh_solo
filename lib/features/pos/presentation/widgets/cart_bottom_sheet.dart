import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:teh_solo_pos/features/pos/presentation/bloc/cart_event.dart';
import '../bloc/cart_bloc.dart';
import '../../data/repositories/order_repository.dart';
import '../../../../core/di/injection.dart';
import '../bloc/cart_state.dart';

class CartBottomSheet extends StatefulWidget {
  const CartBottomSheet({super.key});

  @override
  State<CartBottomSheet> createState() => _CartBottomSheetState();
}

class _CartBottomSheetState extends State<CartBottomSheet> {
  // State lokal untuk pilihan metode pembayaran ('Tunai' atau 'QRIS')
  String selectedPaymentMethod = 'Tunai';

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: BlocBuilder<CartBloc, CartState>(
        builder: (context, state) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Keranjang & Tombol Close
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'KERANJANG',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey,
                        ),
                      ),
                      Text(
                        'Pesanan saat ini',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.brown,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 20),

              // List Item di Keranjang
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 220),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: state.items.length,
                  itemBuilder: (context, index) {
                    final cartItem = state.items[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.brown.shade50.withOpacity(0.5),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  cartItem.product.name,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${cartItem.product.size} - Rp ${cartItem.product.price.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: Colors.grey.shade700,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Row(
                            children: [
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                icon: const Icon(Icons.remove_circle_outline, color: Colors.brown, size: 20),
                                onPressed: () {
                                  context.read<CartBloc>().add(RemoveFromCart(cartItem.product));
                                },
                              ),
                              Text(
                                '${cartItem.quantity}',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              IconButton(
                                constraints: const BoxConstraints(),
                                padding: const EdgeInsets.symmetric(horizontal: 8),
                                icon: const Icon(Icons.add_circle_outline, color: Colors.brown, size: 20),
                                onPressed: () {
                                  context.read<CartBloc>().add(AddToCart(cartItem.product));
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              const Divider(height: 20),

              // Pilihan Metode Pembayaran (Tunai / QRIS)
              const Text(
                'Metode Pembayaran:',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.brown),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Tunai (Cash)')),
                      selected: selectedPaymentMethod == 'Tunai',
                      selectedColor: Colors.brown.shade100,
                      labelStyle: TextStyle(
                        color: selectedPaymentMethod == 'Tunai' ? Colors.brown.shade900 : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          selectedPaymentMethod = 'Tunai';
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('QRIS (Barcode)')),
                      selected: selectedPaymentMethod == 'QRIS',
                      selectedColor: Colors.green.shade100,
                      labelStyle: TextStyle(
                        color: selectedPaymentMethod == 'QRIS' ? Colors.green.shade900 : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                      onSelected: (selected) {
                        setState(() {
                          selectedPaymentMethod = 'QRIS';
                        });
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),


              const Divider(height: 16),

              // Rincian Total
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Pembayaran',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    'Rp ${state.totalPrice.toStringAsFixed(0)}',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E6B45),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Tombol Proses Pembayaran
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E6B45),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: state.items.isEmpty
                      ? null
                      : () async {
                          try {
                            final orderRepo = sl<OrderRepository>();
                            
                            // Eksekusi checkout dengan metode pembayaran dinamis (Tunai / QRIS)
                            await orderRepo.checkout(
                              items: state.items,
                              totalAmount: state.totalPrice,
                              paymentMethod: selectedPaymentMethod, // <--- Dinamis sesuai pilihan!
                              amountTendered: state.totalPrice,
                              cashierName: 'Owner / Kasir',
                            );

                            if (!context.mounted) return;

                            Navigator.pop(context);
                            context.read<CartBloc>().add(ClearCart());

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Transaksi Berhasil ($selectedPaymentMethod)! 🎉'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          } catch (e) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Gagal Transaksi: $e'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Proses Pembayaran',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                      ),
                      SizedBox(width: 8),
                      Icon(Icons.arrow_forward, size: 18),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}