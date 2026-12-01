import 'package:flutter/material.dart';
import 'inventory_notification_widget.dart';

class AddProductInput {
  const AddProductInput({
    required this.name,
    required this.size,
    required this.price,
  });

  final String name;
  final String size;
  final double price;
}

class AddProductBottomSheet extends StatefulWidget {
  const AddProductBottomSheet({super.key});

  static Future<AddProductInput?> show(BuildContext context) {
    return showModalBottomSheet<AddProductInput>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AddProductBottomSheet(),
    );
  }

  @override
  State<AddProductBottomSheet> createState() =>
      _AddProductBottomSheetState();
}

class _AddProductBottomSheetState
    extends State<AddProductBottomSheet> {
  static const green = Color(0xFF1E6B45);
  static const text = Color(0xFF3E2723);

  final nameController = TextEditingController();
  final priceController = TextEditingController(text: '5000');

  String selectedSize = 'Kecil';

  final availableSizes = ['Kecil', 'Sedang', 'Jumbo'];

  @override
  void dispose() {
    nameController.dispose();
    priceController.dispose();
    super.dispose();
  }

  InputDecoration _decoration({String? hint}) {
    return InputDecoration(
      hintText: hint,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE5E5E5),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE5E5E5),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: green),
      ),
    );
  }

  Widget _label(String value) {
    return Text(
      value,
      style: const TextStyle(
        color: text,
        fontSize: 13,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  void _submit() {
  final name = nameController.text.trim();
  final price = double.tryParse(priceController.text.trim());

  if (name.isEmpty || price == null || price <= 0) {
    InventoryNotification.show(
      context,
      message: 'Lengkapi nama dan harga dengan benar!',
      type: NotificationType.warning,
    );
    return;
  }

  Navigator.pop(
    context,
    AddProductInput(
      name: name,
      size: selectedSize,
      price: price,
    ),
  );
}

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.85,
      ),
      padding: EdgeInsets.fromLTRB(
        22,
        24,
        22,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(26),
        ),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Tambah menu baru',
                    style: TextStyle(
                      color: text,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),

            const SizedBox(height: 18),

            _label('Nama minuman'),
            const SizedBox(height: 8),
            TextField(
              controller: nameController,
              decoration: _decoration(
                hint: 'Contoh: Peach Tea',
              ),
            ),

            const SizedBox(height: 20),

            _label('Ukuran cup'),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              value: selectedSize,
              isExpanded: true,
              decoration: _decoration(),
              items: availableSizes.map((size) {
                return DropdownMenuItem(
                  value: size,
                  child: Text(size),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedSize = value;
                  });
                }
              },
            ),

            const SizedBox(height: 20),

            _label('Harga (Rp)'),
            const SizedBox(height: 8),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: _decoration(),
            ),

            const SizedBox(height: 12),

            const Text(
              'Stok awal 10 cup · Harga sesuai ukuran yang dipilih',
              style: TextStyle(
                color: Color(0xFF777777),
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: green,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Simpan menu',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}