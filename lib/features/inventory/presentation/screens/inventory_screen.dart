import 'package:flutter/material.dart';

import '../../../../core/di/injection.dart';
import '../../../../core/database/app_database.dart';
import '../../data/datasources/inventory_local_data_source.dart';
import '../widgets/inventory_notification_widget.dart';
import '../widgets/inventory_header_widget.dart';
import '../widgets/low_stock_banner_widget.dart';
import '../widgets/inventory_product_item_widget.dart';
import '../widgets/add_product_bottom_sheet_widget.dart';
import '../widgets/stock_opname_dialog_widget.dart';
import '../widgets/delete_product_dialog_widget.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final InventoryLocalDataSource _inventoryDataSource =
      sl<InventoryLocalDataSource>();

  late Future<List<ProductEntityData>> _inventoryFuture;

  static const Color _green = Color(0xFF1E6B45);
  static const Color _background = Color(0xFFF8F9FA);

  @override
  void initState() {
    super.initState();
    _refreshInventory();
  }

  // =========================
  // DATA
  // =========================

  void _refreshInventory() {
    _inventoryFuture = _inventoryDataSource.getInventoryProducts();
  }

  void _reload() {
    setState(() {
      _refreshInventory();
    });
  }

  int _countLowStock(List<ProductEntityData> products) {
    return products.where((product) => product.stock <= 8).length;
  }

  void _showMessage(
  String message, {
  NotificationType type = NotificationType.success,
}) {
  InventoryNotification.show(
    context,
    message: message,
    type: type,
  );
}

  // =========================
  // ADD PRODUCT
  // =========================

  Future<void> _addProduct() async {
    final input = await AddProductBottomSheet.show(context);

    if (!mounted || input == null) return;

    try {
      await _inventoryDataSource.addNewProduct(
        name: input.name,
        size: input.size,
        price: input.price,
        initialStock: 10,
      );

      if (!mounted) return;

      _reload();
      _showMessage(
  'Menu berhasil ditambahkan!',
  type: NotificationType.success,
);
    } catch (e) {
      if (!mounted) return;
      _showMessage(
  'Gagal menambahkan menu!',
  type: NotificationType.error,
);
    }
  }

  // =========================
  // STOCK OPNAME
  // =========================

  Future<void> _opnameProduct(ProductEntityData product) async {
    final input = await StockOpnameDialog.show(
      context,
      productName: product.name,
      productSize: product.size,
      systemStock: product.stock,
    );

    if (!mounted || input == null) return;

    try {
      await _inventoryDataSource.submitStockOpname(
        productId: product.id,
        systemStock: product.stock,
        actualStock: input.actualStock,
        reason: input.reason,
        cashierName: 'Owner / Mamak',
      );

      if (!mounted) return;

      _reload();
      _showMessage('Stok berhasil disesuaikan!');
    } catch (e) {
      if (!mounted) return;
      _showMessage(
        'Gagal opname: $e',
        type: NotificationType.error,
      );
    }
  }

  // =========================
  // DELETE PRODUCT
  // =========================

  Future<void> _deleteProduct(ProductEntityData product) async {
    final confirmed = await DeleteProductDialog.show(
      context,
      productName: product.name,
      productSize: product.size,
    );

    if (!mounted || confirmed != true) return;

    try {
      await _inventoryDataSource.deleteProduct(product.id);

      if (!mounted) return;

      _reload();
      _showMessage(
        'Menu ${product.name} berhasil dihapus!',
        type: NotificationType.success,
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage(
        'Gagal menghapus menu: $e',
        type: NotificationType.error,
      );
    }
  }

  // =========================
  // INVENTORY CONTENT
  // =========================

  Widget _buildInventoryContent(List<ProductEntityData> products) {
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            children: [
              LowStockBanner(
                count: _countLowStock(products),
              ),

              const SizedBox(height: 22),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Semua menu',
                    style: TextStyle(
                      color: Color(0xFF3E2723),
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${products.length} produk',
                    style: const TextStyle(
                      color: Color(0xFF777777),
                      fontSize: 11,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 7),

              ...products.map(
                (product) => InventoryProductItem(
                  product: product,
                  onOpname: () => _opnameProduct(product),
                  onDelete: () => _deleteProduct(product),
                ),
              ),
            ],
          ),
        ),

        // Add menu button
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: SizedBox(
            width: double.infinity,
            height: 46,
            child: ElevatedButton.icon(
              onPressed: _addProduct,
              icon: const Icon(Icons.add, size: 18),
              label: const Text(
                'Tambah Menu Baru',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 13,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: _green,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  // =========================
  // BUILD
  // =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _background,
      body: SafeArea(
        child: Column(
          children: [
            InventoryHeader(
              onRefresh: _reload,
            ),

            Expanded(
              child: FutureBuilder<List<ProductEntityData>>(
                future: _inventoryFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: _green,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return Center(
                      child: Text(
                        'Terjadi kesalahan: ${snapshot.error}',
                      ),
                    );
                  }

                  final products = snapshot.data ?? [];

                  if (products.isEmpty) {
                    return const Center(
                      child: Text(
                        'Belum ada produk di inventori.',
                        style: TextStyle(
                          color: Color(0xFF777777),
                        ),
                      ),
                    );
                  }

                  return _buildInventoryContent(products);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}