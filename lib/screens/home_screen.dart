import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/status_paket.dart';
import '../providers/paket_provider.dart';
import '../widgets/paket_card.dart';
import '../widgets/state_views.dart';
import 'paket_detail_screen.dart';
import 'paket_form_screen.dart';
import 'qr_scanner_screen.dart';
import 'tracking_screen.dart';

/// Layar utama: ringkasan statistik, filter status, dan daftar paket.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PaketProvider>().loadPaket();
      }
    });
  }

  Future<void> _openForm() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const PaketFormScreen(),
      ),
    );
  }

  Future<void> _openTracking() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const TrackingScreen(),
      ),
    );
  }

  Future<void> _openScanner() async {
    final resi = await Navigator.of(context).push<String>(
      MaterialPageRoute<String>(
        builder: (_) => const QrScannerScreen(),
      ),
    );
    if (!mounted || resi == null || resi.trim().isEmpty) return;

    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TrackingScreen(initialResi: resi.trim()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PaketProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kurir Paket Lokal'),
        actions: [
          IconButton(
            tooltip: 'Lacak Resi',
            onPressed: _openTracking,
            icon: const Icon(Icons.search),
          ),
          IconButton(
            tooltip: 'Scan QR Resi',
            onPressed: _openScanner,
            icon: const Icon(Icons.qr_code_scanner),
          ),
        ],
      ),
      body: Column(
        children: [
          _StatsSummary(provider: provider),
          _StatusFilterBar(provider: provider),
          Expanded(
            child: _buildBody(provider),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openForm,
        icon: const Icon(Icons.add),
        label: const Text('Terima Paket'),
      ),
    );
  }

  Widget _buildBody(PaketProvider provider) {
    if (provider.isLoading) {
      return const LoadingStateView();
    }

    if (provider.errorMessage != null) {
      return ErrorStateView(
        message: provider.errorMessage!,
        onRetry: provider.loadPaket,
      );
    }

    final list = provider.filteredItems;
    if (list.isEmpty) {
      final isFiltered = provider.selectedFilter != null;
      return EmptyStateView(
        title: isFiltered ? 'Tidak Ada Paket' : 'Belum Ada Paket Terdaftar',
        subtitle: isFiltered
            ? 'Tidak ada paket dengan status ${provider.selectedFilter!.label}.'
            : 'Tekan tombol "Terima Paket" untuk mencatat pengiriman baru.',
        icon: isFiltered ? Icons.filter_list_off : Icons.local_shipping_outlined,
        actionLabel: isFiltered ? null : 'Terima Paket',
        onAction: isFiltered ? null : _openForm,
      );
    }

    return RefreshIndicator(
      onRefresh: provider.loadPaket,
      child: ListView.builder(
        padding: const EdgeInsets.only(top: 4, bottom: 88),
        itemCount: list.length,
        itemBuilder: (context, index) {
          final paket = list[index];
          return PaketCard(
            paket: paket,
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PaketDetailScreen(paketId: paket.id!),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _StatsSummary extends StatelessWidget {
  const _StatsSummary({required this.provider});

  final PaketProvider provider;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Row(
        children: [
          _StatTile(
            label: 'Total',
            count: provider.totalCount,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          _StatTile(
            label: 'Diterima',
            count: provider.diterimaCount,
            color: const Color(0xFF1565C0),
          ),
          const SizedBox(width: 8),
          _StatTile(
            label: 'Dikirim',
            count: provider.dikirimCount,
            color: const Color(0xFFE65100),
          ),
          const SizedBox(width: 8),
          _StatTile(
            label: 'Sampai',
            count: provider.sampaiCount,
            color: const Color(0xFF2E7D32),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({
    required this.label,
    required this.count,
    required this.color,
  });

  final String label;
  final int count;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: color,
                  ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: color,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusFilterBar extends StatelessWidget {
  const _StatusFilterBar({required this.provider});

  final PaketProvider provider;

  @override
  Widget build(BuildContext context) {
    final selected = provider.selectedFilter;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Row(
        children: [
          FilterChip(
            label: const Text('Semua'),
            selected: selected == null,
            onSelected: (_) => provider.setFilter(null),
          ),
          const SizedBox(width: 8),
          for (final status in StatusPaket.values) ...[
            FilterChip(
              label: Text(status.label),
              selected: selected == status,
              onSelected: (_) => provider.setFilter(status),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
