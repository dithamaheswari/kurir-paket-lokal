import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/paket.dart';
import '../providers/paket_provider.dart';
import '../utils/formatters.dart';
import '../widgets/state_views.dart';
import '../widgets/status_badge.dart';
import '../widgets/tracking_timeline.dart';
import 'paket_detail_screen.dart';
import 'qr_scanner_screen.dart';

/// Layar pencarian / pelacakan paket berdasarkan nomor resi.
class TrackingScreen extends StatefulWidget {
  const TrackingScreen({super.key, this.initialResi});

  final String? initialResi;

  @override
  State<TrackingScreen> createState() => _TrackingScreenState();
}

class _TrackingScreenState extends State<TrackingScreen> {
  late final TextEditingController _resiCtrl;
  bool _isSearching = false;
  bool _hasSearched = false;
  Paket? _result;

  @override
  void initState() {
    super.initState();
    _resiCtrl = TextEditingController(text: widget.initialResi ?? '');
    if (widget.initialResi != null && widget.initialResi!.trim().isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _search();
      });
    }
  }

  @override
  void dispose() {
    _resiCtrl.dispose();
    super.dispose();
  }

  Future<void> _search() async {
    final query = _resiCtrl.text.trim();
    if (query.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Masukkan nomor resi terlebih dahulu.')),
      );
      return;
    }

    setState(() {
      _isSearching = true;
      _hasSearched = true;
    });

    try {
      final found = await context.read<PaketProvider>().findByResi(query);
      if (!mounted) return;
      setState(() => _result = found);
    } finally {
      if (mounted) {
        setState(() => _isSearching = false);
      }
    }
  }

  Future<void> _scanQr() async {
    final resi = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const QrScannerScreen(),
      ),
    );
    if (!mounted || resi == null || resi.trim().isEmpty) return;

    _resiCtrl.text = resi.trim();
    await _search();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Lacak Resi')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _resiCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nomor Resi',
                      hintText: 'Contoh: KPL-20261211-AB12',
                      prefixIcon: Icon(Icons.confirmation_number_outlined),
                    ),
                    textInputAction: TextInputAction.search,
                    onSubmitted: (_) => _search(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filledTonal(
                  tooltip: 'Scan QR',
                  onPressed: _scanQr,
                  icon: const Icon(Icons.qr_code_scanner),
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: _isSearching ? null : _search,
                icon: const Icon(Icons.search),
                label: const Text('Lacak Paket'),
              ),
            ),
            const SizedBox(height: 16),
            Expanded(child: _buildResult()),
          ],
        ),
      ),
    );
  }

  Widget _buildResult() {
    if (_isSearching) {
      return const LoadingStateView(message: 'Mencari nomor resi...');
    }

    if (!_hasSearched) {
      return const EmptyStateView(
        title: 'Lacak Pengiriman',
        subtitle:
            'Ketik nomor resi atau pindai QR Code untuk melihat status dan riwayat paket.',
        icon: Icons.manage_search,
      );
    }

    if (_result == null) {
      return const EmptyStateView(
        title: 'Resi Tidak Ditemukan',
        subtitle:
            'Pastikan nomor resi yang dimasukkan sudah benar dan terdaftar di aplikasi.',
        icon: Icons.search_off,
      );
    }

    final paket = _result!;
    final theme = Theme.of(context);

    return ListView(
      children: [
        Card(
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
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      paket.nomorResi,
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    StatusBadge(status: paket.status),
                  ],
                ),
                const SizedBox(height: 8),
                Text('${paket.namaPengirim} → ${paket.namaPenerima}'),
                Text(
                  paket.alamatTujuan,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${paket.zona.label} • ${paket.beratDitagih} kg • ${AppFormatters.rupiah(paket.ongkosKirim)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const Divider(height: 24),
                Text(
                  'Riwayat Perjalanan',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                TrackingTimeline(riwayat: paket.riwayat),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => PaketDetailScreen(paketId: paket.id!),
                        ),
                      );
                    },
                    child: const Text('Buka Detail Lengkap'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
