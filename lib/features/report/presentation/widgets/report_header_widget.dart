
import 'package:flutter/material.dart';

class ReportHeader extends StatelessWidget {
  final VoidCallback onSync;

  const ReportHeader({
    super.key,
    required this.onSync,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(
            color: Color(0xFFF0F0F0),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'PANTAU USAHA',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1,
                  color: Color(0xFF795548),
                ),
              ),
              SizedBox(height: 4),
              Text(
                'Laporan Penjualan',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF3E2723),
                ),
              ),
            ],
          ),

          InkWell(
            onTap: onSync,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFEDF4ED),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFFDCE7DD),
                ),
              ),
              child: const Icon(
                Icons.cloud_upload_outlined,
                color: Color(0xFF1E6B45),
                size: 22,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
