import 'package:flutter/material.dart';

import '../models/riwayat_status.dart';
import '../utils/formatters.dart';

/// Timeline riwayat perubahan status paket.
class TrackingTimeline extends StatelessWidget {
  const TrackingTimeline({super.key, required this.riwayat});

  final List<RiwayatStatus> riwayat;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    if (riwayat.isEmpty) {
      return const Text('Belum ada riwayat status.');
    }

    final reversed = riwayat.reversed.toList();

    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: reversed.length,
      itemBuilder: (context, index) {
        final item = reversed[index];
        final isLatest = index == 0;
        final isLast = index == reversed.length - 1;

        return IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 28,
                child: Column(
                  children: [
                    Container(
                      width: 14,
                      height: 14,
                      margin: const EdgeInsets.only(top: 4),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isLatest
                            ? theme.colorScheme.primary
                            : theme.colorScheme.outlineVariant,
                      ),
                    ),
                    if (!isLast)
                      Expanded(
                        child: Container(
                          width: 2,
                          color: theme.colorScheme.outlineVariant,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.status.label,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: isLatest ? theme.colorScheme.primary : null,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        AppFormatters.dateTime(item.waktu),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (item.keterangan != null &&
                          item.keterangan!.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          item.keterangan!,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
