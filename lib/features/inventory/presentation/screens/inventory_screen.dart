import 'package:flutter/material.dart';
import '../../../../core/di/injection.dart';
import '../../../../core/database/app_database.dart';
import '../../data/datasources/inventory_local_data_source.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  final InventoryLocalDataSource _inventoryDataSource =
      sl<InventoryLocalDataSource>();

  // Fungsi ambil data produk inventori
  Future<List<ProductEntityData>> _loadInventory() async {
    return await _inventoryDataSource.getInventoryProducts();
  }

  // Dialog Form untuk Input Opname Fisik
  void _showOpnameDialog(ProductEntityData product) {
    final TextEditingController actualStockController =
        TextEditingController(text: product.stock.toString());
    final TextEditingController reasonController =
        TextEditingController(text: 'Opname Rutin');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Opname Stok: ${product.name} (${product.size})'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Stok Sistem saat ini: ${product.stock}',
                style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 16),
            TextField(
              controller: actualStockController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Jumlah Stok Fisik Riil',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              decoration: const InputDecoration(
                labelText: 'Alasan / Keterangan (Mis: Tumpah, Basi)',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E6B45),
                foregroundColor: Colors.white),
            onPressed: () async {
              final int? actualStock =
                  int.tryParse(actualStockController.text.trim());
              if (actualStock == null) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Masukkan angka stok yang valid!')));
                return;
              }

              try {
                // Eksekusi Opname via DataSource
                await _inventoryDataSource.submitStockOpname(
                  productId: product.id,
                  systemStock: product.stock,
                  actualStock: actualStock,
                  reason: reasonController.text.trim(),
                  cashierName:
                      'Owner / Mamak', // Bisa dinamis sesuai user login nanti
                );

                Navigator.pop(context); // Tutup dialog
                setState(() {}); // Refresh list inventori

                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                      content:
                          Text('Stok berhasil disesuaikan (Opname Sukses)! 📦'),
                      backgroundColor: Colors.green),
                );
              } catch (e) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                      content: Text('Gagal opname: $e'),
                      backgroundColor: Colors.red),
                );
              }
            },
            child: const Text('Simpan Opname'),
          ),
        ],
      ),
    );
  }

  void _showAddProductDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController priceController = TextEditingController();
    final TextEditingController stockController =
        TextEditingController(text: '50');

    // State lokal untuk Dropdown ukuran
    String selectedSize = 'Sedang';
    final List<String> availableSizes = [
      'Kecil',
      'Sedang',
      'Besar',
      'Regular',
      'Jumbo'
    ];

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        // Wajib pakai StatefulBuilder agar dropdown bisa dirender ulang
        builder: (context, setStateDialog) => AlertDialog(
          title: const Text('Tambah Menu Es Teh Baru'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Produk (Contoh: Teh Solo Milo)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 12),

                // DROPDOWN UKURAN GELAS (Mencegah input aneh-aneh)
                InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Ukuran Gelas',
                    border: OutlineInputBorder(),
                    contentPadding:
                        EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: selectedSize,
                      isExpanded: true,
                      items: availableSizes.map((String size) {
                        return DropdownMenuItem<String>(
                          value: size,
                          child: Text(size),
                        );
                      }).toList(),
                      onChanged: (String? newValue) {
                        if (newValue != null) {
                          setStateDialog(() {
                            selectedSize =
                                newValue; // Update pilihan secara lokal di dalam dialog
                          });
                        }
                      },
                    ),
                  ),
                ),

                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Harga Jual (Rp)',
                    border: OutlineInputBorder(),
                    prefixText: 'Rp ',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: stockController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Stok Awal Gudang',
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Batal', style: TextStyle(color: Colors.grey)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E6B45),
                foregroundColor: Colors.white,
              ),
              onPressed: () async {
                final name = nameController.text.trim();
                final price = double.tryParse(priceController.text.trim());
                final stock = int.tryParse(stockController.text.trim());

                if (name.isEmpty || price == null || stock == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Semua kolom wajib diisi dengan benar!')),
                  );
                  return;
                }

                // Eksekusi tambah produk dengan selectedSize dari dropdown
                await _inventoryDataSource.addNewProduct(
                  name: name,
                  size: selectedSize, // <--- Menggunakan nilai dari dropdown
                  price: price,
                  initialStock: stock,
                );

                Navigator.pop(context);
                setState(() {}); // Refresh list inventori

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                        'Menu baru "$name" ($selectedSize) berhasil ditambahkan! 🍵'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text('Simpan Menu'),
            ),
          ],
        ),
      ),
    );
  }

  void _showDeleteConfirmationDialog(ProductEntityData product) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Hapus Menu: ${product.name}?'),
        content: Text(
            'Menu "${product.name} (${product.size})" akan disembunyikan dari halaman kasir dan tidak bisa dijual lagi.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red, foregroundColor: Colors.white),
            onPressed: () async {
              // Eksekusi soft delete
              await _inventoryDataSource.deleteProduct(product.id);

              Navigator.pop(context);
              setState(() {}); // Refresh list inventori

              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                    content: Text('Menu ${product.name} berhasil dihapus!'),
                    backgroundColor: Colors.red),
              );
            },
            child: const Text('Hapus Menu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        title: const Text('Inventori & Stok',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.brown,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF1E6B45),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Tambah Menu Baru'),
        onPressed: () => _showAddProductDialog(),
      ),
      body: FutureBuilder<List<ProductEntityData>>(
        future: _loadInventory(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: Colors.brown));
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('Belum ada produk di inventori.'));
          }

          final products = snapshot.data!;

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: Colors.brown.shade100),
                  boxShadow: [
                    BoxShadow(
                        color: Colors.brown.withOpacity(0.03),
                        blurRadius: 6,
                        offset: const Offset(0, 2)),
                  ],
                ),
                child: ListTile(
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: Colors.brown.shade50,
                    child: const Text('📦'),
                  ),
                  title: Text(
                    product.name,
                    style: const TextStyle(
                        fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                      'Ukuran: ${product.size} | Harga: Rp ${product.price.toStringAsFixed(0)}'),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // Tombol Edit Stok (Opname)
                      IconButton(
                        icon: const Icon(Icons.edit_note,
                            color: Colors.brown, size: 28),
                        tooltip: 'Sesuaikan Stok',
                        onPressed: () => _showOpnameDialog(product),
                      ),

                      // ---> TOMBOL HAPUS / NONAKTIFKAN MENU <---
                      IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.red, size: 24),
                        tooltip: 'Hapus Menu',
                        onPressed: () => _showDeleteConfirmationDialog(product),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
