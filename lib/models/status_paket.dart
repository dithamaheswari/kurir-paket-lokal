/// Status perjalanan paket sesuai urutan alur bisnis:
/// Diterima -> Dikirim -> Sampai.
enum StatusPaket {
  diterima('Diterima'),
  dikirim('Dikirim'),
  sampai('Sampai');

  const StatusPaket(this.label);

  final String label;

  static StatusPaket fromLabel(String value) {
    return StatusPaket.values.firstWhere(
      (s) => s.label == value || s.name == value,
      orElse: () => StatusPaket.diterima,
    );
  }
}
