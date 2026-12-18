import '../models/status_paket.dart';

/// Aturan bisnis murni untuk validasi transisi status paket.
/// Urutan wajib: Diterima -> Dikirim -> Sampai.
class StatusValidator {
  const StatusValidator._();

  /// Memeriksa apakah transisi dari [dari] ke [ke] diizinkan.
  static bool canTransition(StatusPaket dari, StatusPaket ke) {
    return switch ((dari, ke)) {
      (StatusPaket.diterima, StatusPaket.dikirim) => true,
      (StatusPaket.dikirim, StatusPaket.sampai) => true,
      _ => false,
    };
  }

  /// Mengembalikan status berikutnya jika masih ada, atau null jika sudah Sampai.
  static StatusPaket? nextStatus(StatusPaket saatIni) {
    return switch (saatIni) {
      StatusPaket.diterima => StatusPaket.dikirim,
      StatusPaket.dikirim => StatusPaket.sampai,
      StatusPaket.sampai => null,
    };
  }

  /// Memvalidasi transisi status dan melempar [ArgumentError] jika tidak valid.
  static void validateTransition(StatusPaket dari, StatusPaket ke) {
    if (!canTransition(dari, ke)) {
      throw ArgumentError(
        'Transisi status tidak valid: ${dari.label} -> ${ke.label}. '
        'Urutan wajib: Diterima -> Dikirim -> Sampai.',
      );
    }
  }
}
