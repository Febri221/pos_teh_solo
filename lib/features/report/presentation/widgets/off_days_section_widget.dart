
import 'package:flutter/material.dart';

class OffDaysSection extends StatelessWidget {
  final List<int> offDays;

  const OffDaysSection({
    super.key,
    required this.offDays,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 14,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFFFAF6EE),
        border: Border(
          top: BorderSide(
            color: Color(0xFFEEE5D7),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.access_time,
                size: 16,
                color: Color(0xFF795548),
              ),
              SizedBox(width: 8),
              Text(
                'Tanggal Libur / Off',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFF795548),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            offDays.isEmpty ? '—' : offDays.join(', '),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF3E2723),
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'Estimasi otomatis: hari berlalu tanpa transaksi sejak penjualan pertama bulan ini. Bukan konfirmasi toko tutup.',
            style: TextStyle(
              fontSize: 11,
              height: 1.5,
              color: Color(0xFF777777),
            ),
          ),
        ],
      ),
    );
  }
}
