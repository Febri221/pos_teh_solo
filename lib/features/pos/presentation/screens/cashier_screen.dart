import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:teh_solo_pos/features/auth/presentation/screens/login_screen.dart';
import '../bloc/cart_state.dart';
import 'package:teh_solo_pos/features/pos/presentation/bloc/cart_event.dart';
import 'package:teh_solo_pos/features/product/presentation/bloc/product_event.dart';
import 'package:teh_solo_pos/features/product/presentation/bloc/product_state.dart';
import '../../../../core/di/injection.dart';
import '../../../product/presentation/bloc/product_bloc.dart';
import '../bloc/cart_bloc.dart';
import '../widgets/cart_bottom_sheet.dart';

class CashierScreen extends StatefulWidget { // Ubah jadi StatefulWidget
  const CashierScreen({super.key});

  @override
  State<CashierScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<CashierScreen> {
  // State untuk filter ukuran yang sedang aktif
  String selectedFilter = 'Semua';
  final List<String> filterOptions = ['Semua', 'Regular', 'Jumbo', 'Kecil', 'Sedang', 'Besar'];

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductBloc>(
          create: (context) => sl<ProductBloc>()..add(LoadProducts()),
        ),
        BlocProvider<CartBloc>(
          create: (context) => sl<CartBloc>(),
        ),
      ],
      child: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text(
            'POS Teh Solo - Kasir',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          backgroundColor: Colors.brown,
          foregroundColor: Colors.white,
          actions: [
            Builder(
              builder: (context) => IconButton(
                icon: const Icon(Icons.refresh),
                onPressed: () {
                  context.read<ProductBloc>().add(LoadProducts());
                },
              ),
            ),
          ],
        ),
        body: BlocBuilder<ProductBloc, ProductState>(
          builder: (context, state) {
            if (state is ProductLoading) {
              return const Center(child: CircularProgressIndicator());
            } else if (state is ProductLoaded) {
              final allProducts = state.products;
              
              // LOGIKA FILTER BERDASARKAN UKURAN
              final products = selectedFilter == 'Semua'
                  ? allProducts
                  : allProducts.where((p) => p.size.toLowerCase() == selectedFilter.toLowerCase()).toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // --- FILTER CHIPS HORIZONTAL (Alat Filter Ukuran) ---
                  Container(
                    height: 60,
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: filterOptions.length,
                      itemBuilder: (context, index) {
                        final filter = filterOptions[index];
                        final isSelected = selectedFilter == filter;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ChoiceChip( // Atau pakai ChoiceChip / FilterChip kustom
                            label: Text(filter),
                            selected: isSelected,
                            selectedColor: const Color(0xFF1E6B45),
                            labelStyle: TextStyle(
                              color: isSelected ? Colors.white : Colors.black87,
                              fontWeight: FontWeight.bold,
                            ),
                            backgroundColor: Colors.white,
                            onSelected: (bool selected) {
                              setState(() {
                                selectedFilter = filter;
                              });
                            },
                          ),
                        );
                      },
                    ),
                  ),

                  // --- GRID PRODUK YANG SUDAH DIFILTER ---
                  Expanded(
                    child: products.isEmpty
                        ? const Center(child: Text('Tidak ada produk untuk ukuran ini.'))
                        : Stack(
                            children: [
                              GridView.builder(
                                padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
                                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  childAspectRatio: 0.95,
                                  crossAxisSpacing: 12,
                                  mainAxisSpacing: 12,
                                ),
                                itemCount: products.length,
                                itemBuilder: (context, index) {
                                  final product = products[index];
                                  return InkWell(
                                    onTap: () {
                                      context.read<CartBloc>().add(AddToCart(product));
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                          content: Text('+1 ${product.name} (${product.size})'),
                                          duration: const Duration(milliseconds: 400),
                                          backgroundColor: Colors.brown.shade700,
                                        ),
                                      );
                                    },
                                    borderRadius: BorderRadius.circular(16),
                                    child: Container(
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        border: Border.all(color: Colors.brown.shade100),
                                        borderRadius: BorderRadius.circular(16),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.brown.withOpacity(0.04),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ],
                                      ),
                                      padding: const EdgeInsets.all(12),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(8),
                                                decoration: BoxDecoration(
                                                  color: Colors.brown.shade50,
                                                  borderRadius: BorderRadius.circular(10),
                                                ),
                                                child: const Text('🍵', style: TextStyle(fontSize: 20)),
                                              ),
                                              const SizedBox(height: 8),
                                              Text(
                                                product.name,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                  color: Colors.black87,
                                                ),
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                              const SizedBox(height: 2),
                                              Container(
                                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                                decoration: BoxDecoration(
                                                  color: Colors.brown.shade100,
                                                  borderRadius: BorderRadius.circular(4),
                                                ),
                                                child: Text(
                                                  product.size,
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.brown.shade800,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Rp ${product.price.toStringAsFixed(0)}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Color(0xFF1E6B45),
                                                  fontSize: 14,
                                                ),
                                              ),
                                              Text(
                                                'Stok: ${product.stock}',
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color: Colors.grey.shade600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),

                              // --- FLOATING BOTTOM BAR KERANJANG ---
                              Positioned(
                                left: 16,
                                right: 16,
                                bottom: 16,
                                child: BlocBuilder<CartBloc, CartState>(
                                  builder: (context, state) {
                                    if (state.items.isEmpty) {
                                      return const SizedBox.shrink();
                                    }

                                    return ElevatedButton(
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: const Color(0xFF113F29),
                                        foregroundColor: Colors.white,
                                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(16),
                                        ),
                                        elevation: 6,
                                      ),
                                      onPressed: () async {
                                        await showModalBottomSheet(
                                          context: context,
                                          isScrollControlled: true,
                                          backgroundColor: Colors.transparent,
                                          builder: (_) => BlocProvider.value(
                                            value: context.read<CartBloc>(),
                                            child: const CartBottomSheet(),
                                          ),
                                        );
                                      },
                                      child: Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Container(
                                                padding: const EdgeInsets.all(6),
                                                decoration: BoxDecoration(
                                                  color: Colors.white.withOpacity(0.2),
                                                  borderRadius: BorderRadius.circular(8),
                                                ),
                                                child: const Icon(Icons.shopping_cart, size: 20),
                                              ),
                                              const SizedBox(width: 12),
                                              Text(
                                                'Lihat Pesanan (${state.totalItemCount})',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 15,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            'Rp ${state.totalPrice.toStringAsFixed(0)}',
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                  ),
                ],
              );
            } else if (state is ProductError) {
              return Center(child: Text('Error: ${state.message}'));
            }
            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}
