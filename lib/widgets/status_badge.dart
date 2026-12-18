import 'package:flutter/material.dart';

import '../models/status_paket.dart';

/// Badge visual untuk menampilkan status paket.
class StatusBadge extends StatelessWidget {
  const StatusBadge({super.key, required this.status});

  final StatusPaket status;

  @override
  Widget build(BuildContext context) {
    final (bg, fg, icon) = switch (status) {
      StatusPaket.diterima => (
          const Color(0xFFE3F2FD),
          const Color(0xFF1565C0),
          Icons.inventory_2_outlined,
        ),
      StatusPaket.dikirim => (
          const Color(0xFFFFF3E0),
          const Color(0xFFE65100),
          Icons.local_shipping_outlined,
        ),
      StatusPaket.sampai => (
          const Color(0xFFE8F5E9),
          const Color(0xFF2E7D32),
          Icons.check_circle_outline,
        ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: fg),
          const SizedBox(width: 5),
          Text(
            status.label,
            style: TextStyle(
              color: fg,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
