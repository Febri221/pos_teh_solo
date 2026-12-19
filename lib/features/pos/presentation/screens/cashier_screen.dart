import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:teh_solo_pos/core/di/injection.dart';
import 'package:teh_solo_pos/features/auth/presentation/screens/login_screen.dart';
import 'package:teh_solo_pos/features/product/presentation/bloc/product_bloc.dart';
import 'package:teh_solo_pos/features/product/presentation/bloc/product_event.dart';
import 'package:teh_solo_pos/features/product/presentation/bloc/product_state.dart';

import '../bloc/cart_bloc.dart';
import '../bloc/cart_event.dart';
import '../bloc/cart_state.dart';
import '../widgets/cart_bottom_sheet.dart';

import '../widgets/cart_floating_bar_widget.dart';
import '../widgets/cashier_header_widget.dart';
import '../widgets/product_grid_widget.dart';
import '../widgets/product_section_header_widget.dart';
import '../widgets/product_size_filter_widget.dart';

class PosScreen extends StatefulWidget {
  final String cashierName;
  const PosScreen({super.key, required this.cashierName});

  @override
  State<PosScreen> createState() => _CashierScreenState();
}

class _CashierScreenState extends State<PosScreen> {
  String _selectedFilter = 'Semua';
  final ScrollController _productScrollController = ScrollController();

  @override
  void dispose() {
    _productScrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ProductBloc>(
          create: (_) => sl<ProductBloc>()..add(LoadProducts()),
        ),
        BlocProvider<CartBloc>(create: (_) => sl<CartBloc>()),
      ],
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        body: SafeArea(
          bottom: false,
          child: Column(
            children: [
              CashierHeader(cashierName: widget.cashierName),
              ProductSizeFilter(
                selectedFilter: _selectedFilter,
                onSelected: (value) => setState(() => _selectedFilter = value),
              ),
              Expanded(
                child: BlocBuilder<ProductBloc, ProductState>(
                  builder: (context, state) {
                    if (state is ProductLoading) {
                      return const Center(
                        child: CircularProgressIndicator(),
                      );
                    }
                    if (state is ProductError) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24),
                          child: Text(
                            'Gagal memuat produk: ${state.message}',
                            textAlign: TextAlign.center,
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color:
                                      Theme.of(context).colorScheme.onSurface,
                                ),
                          ),
                        ),
                      );
                    }
                    if (state is ProductLoaded) {
                      // Fungsi helper normalisasi agar selaras dengan ProductCardWidget
                      String normalizeSize(String size) {
                        final normalized = size.toLowerCase();
                        if (normalized.contains('jumbo') ||
                            normalized.contains('besar')) {
                          return 'jumbo';
                        }
                        if (normalized.contains('sedang')) {
                          return 'sedang';
                        }
                        return 'kecil'; // 'regular' atau teks lain otomatis masuk kategori kecil
                      }

                      final targetFilter = _selectedFilter == 'Semua'
                          ? 'semua'
                          : _selectedFilter
                              .split('·')
                              .first
                              .trim()
                              .toLowerCase();

                      final products = _selectedFilter == 'Semua'
                          ? state.products
                          : state.products.where((product) {
                              return normalizeSize(product.size.toString()) ==
                                  targetFilter;
                            }).toList();

                      return LayoutBuilder(
                        builder: (context, constraints) {
                          final isTablet = constraints.maxWidth >= 600;
                          final cartPanelWidth = (constraints.maxWidth * 0.36)
                              .clamp(280.0, 380.0)
                              .toDouble();

                          return BlocBuilder<CartBloc, CartState>(
                            builder: (cartContext, cartState) {
                              final quantities = {
                                for (final item in cartState.items)
                                  item.product.id: item.quantity,
                              };
                              final productGrid = ProductGrid(
                                products: products,
                                productQuantities: quantities,
                                bottomPadding: isTablet ? 16 : 104,
                                controller: _productScrollController,
                                onProductTap: (product) {
                                  cartContext
                                      .read<CartBloc>()
                                      .add(AddToCart(product));
                                },
                              );

                              if (isTablet) {
                                return Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.stretch,
                                  children: [
                                    Expanded(
                                      child: Column(
                                        children: [
                                          ProductSectionHeader(
                                            productCount: products.length,
                                          ),
                                          Expanded(child: productGrid),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 16),
                                    SizedBox(
                                      width: cartPanelWidth,
                                      child: CartBottomSheet(
                                        embedded: true,
                                        onAddMore: _scrollProductsToTop,
                                      ),
                                    ),
                                  ],
                                );
                              }

                              return Column(
                                children: [
                                  ProductSectionHeader(
                                    productCount: products.length,
                                  ),
                                  Expanded(
                                    child: Stack(
                                      children: [
                                        productGrid,
                                        Positioned(
                                          left: 16,
                                          right: 16,
                                          bottom: 12,
                                          child: CartFloatingBar(
                                            itemCount: cartState.totalItemCount,
                                            totalPrice: cartState.totalPrice,
                                            onPressed: () =>
                                                _openCart(cartContext),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      );
                    }
                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _logout() {
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (_) => false,
    );
  }

  void _scrollProductsToTop() {
    if (_productScrollController.hasClients) {
      _productScrollController.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  Future<void> _openCart(BuildContext blocContext) async {
    await showModalBottomSheet<void>(
      context: blocContext,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: blocContext.read<CartBloc>(),
        child: CartBottomSheet(),
      ),
    );
    if (!blocContext.mounted) return;
    blocContext.read<ProductBloc>().add(LoadProducts());
  }
}
