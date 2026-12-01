import 'package:flutter/material.dart';

class StockOpnameInput {
  const StockOpnameInput({
    required this.actualStock,
    required this.reason,
  });

  final int actualStock;
  final String reason;
}

class StockOpnameDialog extends StatefulWidget {
  const StockOpnameDialog({
    super.key,
    required this.productName,
    required this.productSize,
    required this.systemStock,
  });

  final String productName;
  final String productSize;
  final int systemStock;

  static Future<StockOpnameInput?> show(
    BuildContext context, {
    required String productName,
    required String productSize,
    required int systemStock,
  }) {
    return showDialog<StockOpnameInput>(
      context: context,
      builder: (_) => StockOpnameDialog(
        productName: productName,
        productSize: productSize,
        systemStock: systemStock,
      ),
    );
  }

  @override
  State<StockOpnameDialog> createState() =>
      _StockOpnameDialogState();
}

class _StockOpnameDialogState extends State<StockOpnameDialog> {
  final actualStockController = TextEditingController();
  final reasonController = TextEditingController(
    text: 'Opname Rutin',
  );

  @override
  void initState() {
    super.initState();
    actualStockController.text = widget.systemStock.toString();
  }

  @override
  void dispose() {
    actualStockController.dispose();
    reasonController.dispose();
    super.dispose();
  }

  void _submit() {
    final stock = int.tryParse(actualStockController.text.trim());

    if (stock == null || stock < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Masukkan jumlah stok yang valid!'),
        ),
      );
      return;
    }

    Navigator.pop(
      context,
      StockOpnameInput(
        actualStock: stock,
        reason: reasonController.text.trim(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(
        'Opname Stok: ${widget.productName} (${widget.productSize})',
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Stok sistem saat ini: ${widget.systemStock}',
            style: const TextStyle(
              color: Colors.grey,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: actualStockController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Jumlah stok fisik',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: reasonController,
            decoration: const InputDecoration(
              labelText: 'Alasan / Keterangan',
              border: OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(
            'Batal',
            style: TextStyle(color: Colors.grey),
          ),
        ),
        ElevatedButton(
          onPressed: _submit,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF1E6B45),
            foregroundColor: Colors.white,
          ),
          child: const Text('Simpan Opname'),
        ),
      ],
    );
  }
}