import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../logic/shipping_calculator.dart';
import '../models/paket.dart';
import '../models/zona_pengiriman.dart';
import '../providers/paket_provider.dart';
import '../utils/formatters.dart';

/// Form untuk menerima paket baru (Create) atau mengubah data paket (Update).
class PaketFormScreen extends StatefulWidget {
  const PaketFormScreen({super.key, this.existingPaket});

  final Paket? existingPaket;

  @override
  State<PaketFormScreen> createState() => _PaketFormScreenState();
}

class _PaketFormScreenState extends State<PaketFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _pengirimCtrl;
  late final TextEditingController _penerimaCtrl;
  late final TextEditingController _alamatCtrl;
  late final TextEditingController _beratCtrl;
  late final TextEditingController _panjangCtrl;
  late final TextEditingController _lebarCtrl;
  late final TextEditingController _tinggiCtrl;

  late ZonaPengiriman _zona;
  bool _isSaving = false;

  bool get _isEdit => widget.existingPaket != null;

  @override
  void initState() {
    super.initState();
    final p = widget.existingPaket;
    _pengirimCtrl = TextEditingController(text: p?.namaPengirim ?? '');
    _penerimaCtrl = TextEditingController(text: p?.namaPenerima ?? '');
    _alamatCtrl = TextEditingController(text: p?.alamatTujuan ?? '');
    _beratCtrl = TextEditingController(
      text: p != null ? p.beratAsli.toString() : '',
    );
    _panjangCtrl = TextEditingController(
      text: p != null ? p.panjang.toString() : '',
    );
    _lebarCtrl = TextEditingController(
      text: p != null ? p.lebar.toString() : '',
    );
    _tinggiCtrl = TextEditingController(
      text: p != null ? p.tinggi.toString() : '',
    );
    _zona = p?.zona ?? ZonaPengiriman.dalamKota;
  }

  @override
  void dispose() {
    _pengirimCtrl.dispose();
    _penerimaCtrl.dispose();
    _alamatCtrl.dispose();
    _beratCtrl.dispose();
    _panjangCtrl.dispose();
    _lebarCtrl.dispose();
    _tinggiCtrl.dispose();
    super.dispose();
  }

  double? _parsePositive(String text) {
    final val = double.tryParse(text.trim().replaceAll(',', '.'));
    if (val == null || val <= 0) return null;
    return val;
  }

  ShippingCalculationResult? _calculatePreview() {
    final berat = _parsePositive(_beratCtrl.text);
    final panjang = _parsePositive(_panjangCtrl.text);
    final lebar = _parsePositive(_lebarCtrl.text);
    final tinggi = _parsePositive(_tinggiCtrl.text);

    if (berat == null || panjang == null || lebar == null || tinggi == null) {
      return null;
    }

    return ShippingCalculator.hitung(
      beratAsli: berat,
      panjang: panjang,
      lebar: lebar,
      tinggi: tinggi,
      zona: _zona,
    );
  }

  String? _requiredTextValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    return null;
  }

  String? _positiveNumberValidator(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label wajib diisi';
    }
    if (_parsePositive(value) == null) {
      return '$label harus angka > 0';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSaving = true);
    try {
      final provider = context.read<PaketProvider>();
      final berat = _parsePositive(_beratCtrl.text)!;
      final panjang = _parsePositive(_panjangCtrl.text)!;
      final lebar = _parsePositive(_lebarCtrl.text)!;
      final tinggi = _parsePositive(_tinggiCtrl.text)!;

      if (_isEdit) {
        final updated = widget.existingPaket!.copyWith(
          namaPengirim: _pengirimCtrl.text.trim(),
          namaPenerima: _penerimaCtrl.text.trim(),
          alamatTujuan: _alamatCtrl.text.trim(),
          beratAsli: berat,
          panjang: panjang,
          lebar: lebar,
          tinggi: tinggi,
          zona: _zona,
        );
        await provider.updatePaket(updated);
      } else {
        await provider.createPaket(
          namaPengirim: _pengirimCtrl.text.trim(),
          namaPenerima: _penerimaCtrl.text.trim(),
          alamatTujuan: _alamatCtrl.text.trim(),
          beratAsli: berat,
          panjang: panjang,
          lebar: lebar,
          tinggi: tinggi,
          zona: _zona,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEdit
                ? 'Data paket berhasil diperbarui.'
                : 'Paket baru berhasil disimpan.',
          ),
        ),
      );
      Navigator.of(context).pop();
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan paket: $e')),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final preview = _calculatePreview();

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit Paket' : 'Terima Paket Baru'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _pengirimCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Pengirim',
                prefixIcon: Icon(Icons.person_outline),
              ),
              textInputAction: TextInputAction.next,
              validator: (v) => _requiredTextValidator(v, 'Nama pengirim'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _penerimaCtrl,
              decoration: const InputDecoration(
                labelText: 'Nama Penerima',
                prefixIcon: Icon(Icons.person_pin_outlined),
              ),
              textInputAction: TextInputAction.next,
              validator: (v) => _requiredTextValidator(v, 'Nama penerima'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _alamatCtrl,
              decoration: const InputDecoration(
                labelText: 'Alamat Tujuan',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              maxLines: 2,
              textInputAction: TextInputAction.next,
              validator: (v) => _requiredTextValidator(v, 'Alamat tujuan'),
            ),
            const SizedBox(height: 16),
            Text(
              'Berat & Dimensi Paket',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _beratCtrl,
              decoration: const InputDecoration(
                labelText: 'Berat Asli (kg)',
                prefixIcon: Icon(Icons.scale_outlined),
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              onChanged: (_) => setState(() {}),
              validator: (v) => _positiveNumberValidator(v, 'Berat asli'),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _panjangCtrl,
                    decoration: const InputDecoration(labelText: 'Panjang (cm)'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    validator: (v) => _positiveNumberValidator(v, 'Panjang'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _lebarCtrl,
                    decoration: const InputDecoration(labelText: 'Lebar (cm)'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    validator: (v) => _positiveNumberValidator(v, 'Lebar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextFormField(
                    controller: _tinggiCtrl,
                    decoration: const InputDecoration(labelText: 'Tinggi (cm)'),
                    keyboardType:
                        const TextInputType.numberWithOptions(decimal: true),
                    onChanged: (_) => setState(() {}),
                    validator: (v) => _positiveNumberValidator(v, 'Tinggi'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            DropdownButtonFormField<ZonaPengiriman>(
              initialValue: _zona,
              decoration: const InputDecoration(
                labelText: 'Zona Tujuan',
                prefixIcon: Icon(Icons.map_outlined),
              ),
              items: ZonaPengiriman.values
                  .map(
                    (z) => DropdownMenuItem(
                      value: z,
                      child: Text(z.label),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _zona = value);
                }
              },
            ),
            const SizedBox(height: 20),
            _ShippingPreviewCard(preview: preview, zona: _zona),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _isSaving ? null : _submit,
              icon: _isSaving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_isEdit ? 'Simpan Perubahan' : 'Simpan Paket'),
            ),
          ],
        ),
      ),
    );
  }
}

class _ShippingPreviewCard extends StatelessWidget {
  const _ShippingPreviewCard({
    required this.preview,
    required this.zona,
  });

  final ShippingCalculationResult? preview;
  final ZonaPengiriman zona;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      elevation: 0,
      color: theme.colorScheme.primaryContainer.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(
          color: theme.colorScheme.primary.withValues(alpha: 0.25),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Preview Ongkos Kirim',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: 8),
            if (preview == null)
              Text(
                'Isi berat dan dimensi (> 0) untuk melihat estimasi ongkos kirim.',
                style: theme.textTheme.bodySmall,
              )
            else ...[
              _PreviewRow(
                label: 'Berat Volume',
                value: '${preview!.beratVolume.toStringAsFixed(2)} kg',
              ),
              _PreviewRow(
                label: 'Berat Ditagih (dibulatkan)',
                value: '${preview!.beratDitagih} kg',
              ),
              _PreviewRow(
                label: 'Zona Tujuan',
                value: zona.label,
              ),
              const Divider(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total Ongkir',
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    AppFormatters.rupiah(preview!.ongkosKirim),
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.bodySmall),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
