import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

/// Layar pemindai QR Code nomor resi dengan fallback input manual.
class QrScannerScreen extends StatefulWidget {
  const QrScannerScreen({super.key});

  @override
  State<QrScannerScreen> createState() => _QrScannerScreenState();
}

class _QrScannerScreenState extends State<QrScannerScreen> {
  // 1. Matikan autoStart agar tidak bentrok dengan animasi & pop-up izin
  final MobileScannerController _controller = MobileScannerController(
    autoStart: false,
  );
  final TextEditingController _manualCtrl = TextEditingController();
  bool _handled = false;

  // 2. Jalankan kamera setelah layar benar-benar siap
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (mounted) {
        await _controller.start();
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _manualCtrl.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (_handled) return;
    for (final barcode in capture.barcodes) {
      final raw = barcode.rawValue;
      if (raw != null && raw.trim().isNotEmpty) {
        _handled = true;
        Navigator.of(context).pop(raw.trim());
        return;
      }
    }
  }

  void _submitManual() {
    final text = _manualCtrl.text.trim();
    if (text.isEmpty) return;
    Navigator.of(context).pop(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR Resi')),
      body: Column(
        children: [
          Expanded(
            child: Stack(
              fit: StackFit.expand,
              children: [
                MobileScanner(
                  controller: _controller,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) {
                    final detail = error.errorDetails?.message;
                    return Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'Kamera tidak tersedia (${error.errorCode.name}).'
                          '${detail != null ? '\nDetail: $detail' : ''}\n'
                          'Gunakan input manual di bawah.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    );
                  },
                ),
                Center(
                  child: Container(
                    width: 220,
                    height: 220,
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: Theme.of(context).colorScheme.secondary,
                        width: 3,
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _manualCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Input Manual Resi (Fallback)',
                      hintText: 'KPL-YYYYMMDD-XXXX',
                    ),
                    onSubmitted: (_) => _submitManual(),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton(
                  onPressed: _submitManual,
                  child: const Text('Cari'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
