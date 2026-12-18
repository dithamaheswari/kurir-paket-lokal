import '../models/zona_pengiriman.dart';

/// Hasil perhitungan ongkos kirim lengkap.
class ShippingCalculationResult {
  const ShippingCalculationResult({
    required this.beratVolume,
    required this.beratDitagih,
    required this.ongkosKirim,
  });

  final double beratVolume;
  final int beratDitagih;
  final int ongkosKirim;
}

/// Aturan bisnis murni untuk perhitungan berat volume, berat ditagih, dan ongkos kirim.
class ShippingCalculator {
  const ShippingCalculator._();

  // Konstanta tarif & pembagi volume (mudah diubah saat live demo).
  static const double pembagiVolume = 6000.0;
  static const int tarifDalamKota = 10000;
  static const int tarifLuarKota = 18000;

  /// Menghitung berat volume (kg) = (panjang * lebar * tinggi) / pembagiVolume.
  static double hitungBeratVolume({
    required double panjang,
    required double lebar,
    required double tinggi,
  }) {
    if (panjang <= 0 || lebar <= 0 || tinggi <= 0) {
      throw ArgumentError('Dimensi panjang, lebar, dan tinggi harus > 0.');
    }
    return (panjang * lebar * tinggi) / pembagiVolume;
  }

  /// Menghitung berat yang ditagih (kg):
  /// Nilai lebih besar antara beratAsli dan beratVolume, dibulatkan ke atas ke 1 kg terdekat.
  static int hitungBeratDitagih({
    required double beratAsli,
    required double beratVolume,
  }) {
    if (beratAsli <= 0) {
      throw ArgumentError('Berat asli harus > 0.');
    }
    final maxBerat = beratAsli > beratVolume ? beratAsli : beratVolume;
    final dibulatkan = maxBerat.ceil();
    return dibulatkan < 1 ? 1 : dibulatkan;
  }

  /// Menghitung total ongkos kirim berdasarkan zona tujuan.
  static int hitungOngkosKirim({
    required int beratDitagih,
    required ZonaPengiriman zona,
  }) {
    if (beratDitagih < 1) {
      throw ArgumentError('Berat ditagih minimal 1 kg.');
    }
    final tarifPerKg = switch (zona) {
      ZonaPengiriman.dalamKota => tarifDalamKota,
      ZonaPengiriman.luarKota => tarifLuarKota,
    };
    return beratDitagih * tarifPerKg;
  }

  /// Menghitung seluruh komponen ongkos kirim sekaligus.
  static ShippingCalculationResult hitung({
    required double beratAsli,
    required double panjang,
    required double lebar,
    required double tinggi,
    required ZonaPengiriman zona,
  }) {
    final beratVolume = hitungBeratVolume(
      panjang: panjang,
      lebar: lebar,
      tinggi: tinggi,
    );
    final beratDitagih = hitungBeratDitagih(
      beratAsli: beratAsli,
      beratVolume: beratVolume,
    );
    final ongkosKirim = hitungOngkosKirim(
      beratDitagih: beratDitagih,
      zona: zona,
    );
    return ShippingCalculationResult(
      beratVolume: beratVolume,
      beratDitagih: beratDitagih,
      ongkosKirim: ongkosKirim,
    );
  }
}
