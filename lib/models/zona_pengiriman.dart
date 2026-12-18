/// Zona tujuan pengiriman paket.
enum ZonaPengiriman {
  dalamKota('Dalam Kota'),
  luarKota('Luar Kota');

  const ZonaPengiriman(this.label);

  final String label;

  static ZonaPengiriman fromLabel(String value) {
    return ZonaPengiriman.values.firstWhere(
      (z) => z.label == value || z.name == value,
      orElse: () => ZonaPengiriman.dalamKota,
    );
  }
}
