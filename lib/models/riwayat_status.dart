import 'status_paket.dart';

/// Catatan waktu perubahan status paket.
class RiwayatStatus {
  const RiwayatStatus({
    this.id,
    required this.paketId,
    required this.status,
    required this.waktu,
    this.keterangan,
  });

  final int? id;
  final int paketId;
  final StatusPaket status;
  final DateTime waktu;
  final String? keterangan;

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'paket_id': paketId,
      'status': status.label,
      'waktu': waktu.toIso8601String(),
      'keterangan': keterangan,
    };
  }

  factory RiwayatStatus.fromMap(Map<String, dynamic> map) {
    return RiwayatStatus(
      id: map['id'] as int?,
      paketId: map['paket_id'] as int,
      status: StatusPaket.fromLabel(map['status'] as String),
      waktu: DateTime.parse(map['waktu'] as String),
      keterangan: map['keterangan'] as String?,
    );
  }
}
