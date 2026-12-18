import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../logic/status_validator.dart';
import '../models/paket.dart';
import '../models/status_paket.dart';
import '../providers/paket_provider.dart';
import '../utils/formatters.dart';
import '../widgets/status_badge.dart';
import '../widgets/tracking_timeline.dart';
import 'paket_form_screen.dart';

/// Layar detail paket, QR Code resi, pembaruan status, edit, dan hapus.
class PaketDetailScreen extends StatelessWidget {
  const PaketDetailScreen({super.key, required this.paketId});

  final int paketId;

  Future<void> _confirmDelete(BuildContext context, Paket paket) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Paket?'),
        content: Text(
          'Paket dengan resi ${paket.nomorResi} akan dihapus permanen.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(ctx).colorScheme.error,
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    await context.read<PaketProvider>().deletePaket(paket.id!);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Paket berhasil dihapus.')),
    );
    Navigator.of(context).pop();
  }

  Future<void> _advanceStatus(BuildContext context, Paket paket) async {
    try {
      final updated = await context.read<PaketProvider>().advancePaketStatus(
            paket,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Status diperbarui menjadi ${updated.status.label}.'),
        ),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal memperbarui status: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final paket = context.watch<PaketProvider>().getById(paketId);

    if (paket == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Paket')),
        body: const Center(child: Text('Data paket tidak ditemukan.')),
      );
    }

    final nextStatus = StatusValidator.nextStatus(paket.status);
    final nextButtonLabel = switch (nextStatus) {
      StatusPaket.dikirim => 'Kirim Paket',
      StatusPaket.sampai => 'Selesaikan / Sampai',
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Paket'),
        actions: [
          IconButton(
            tooltip: 'Edit Paket',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PaketFormScreen(existingPaket: paket),
                ),
              );
            },
          ),
          IconButton(
            tooltip: 'Hapus Paket',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, paket),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _HeaderCard(paket: paket),
          const SizedBox(height: 16),
          _DetailInfoCard(paket: paket),
          const SizedBox(height: 16),
          _HistoryCard(paket: paket),
          const SizedBox(height: 24),
          if (nextButtonLabel != null)
            FilledButton.icon(
              onPressed: () => _advanceStatus(context, paket),
              icon: Icon(
                nextStatus == StatusPaket.dikirim
                    ? Icons.local_shipping_outlined
                    : Icons.check_circle_outline,
              ),
              label: Text(nextButtonLabel),
            ),
        ],
      ),
    );
  }
}

class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.paket});

  final Paket paket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Nomor Resi',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        paket.nomorResi,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                StatusBadge(status: paket.status),
              ],
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: theme.colorScheme.outlineVariant),
              ),
              child: QrImageView(
                data: paket.nomorResi,
                size: 140,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Scan QR ini pada menu Lacak Resi',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailInfoCard extends StatelessWidget {
  const _DetailInfoCard({required this.paket});

  final Paket paket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Informasi Pengiriman',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 20),
            _InfoRow(label: 'Pengirim', value: paket.namaPengirim),
            _InfoRow(label: 'Penerima', value: paket.namaPenerima),
            _InfoRow(label: 'Alamat Tujuan', value: paket.alamatTujuan),
            _InfoRow(label: 'Zona', value: paket.zona.label),
            _InfoRow(
              label: 'Dimensi (P×L×T)',
              value:
                  '${paket.panjang.toStringAsFixed(1)} × ${paket.lebar.toStringAsFixed(1)} × ${paket.tinggi.toStringAsFixed(1)} cm',
            ),
            _InfoRow(
              label: 'Berat Asli',
              value: '${paket.beratAsli.toStringAsFixed(2)} kg',
            ),
            _InfoRow(
              label: 'Berat Volume',
              value: '${paket.beratVolume.toStringAsFixed(2)} kg',
            ),
            _InfoRow(label: 'Berat Ditagih', value: '${paket.beratDitagih} kg'),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Total Ongkos Kirim',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  AppFormatters.rupiah(paket.ongkosKirim),
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  const _HistoryCard({required this.paket});

  final Paket paket;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: theme.colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Riwayat Status',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            TrackingTimeline(riwayat: paket.riwayat),
          ],
        ),
      ),
    );
  }
}
