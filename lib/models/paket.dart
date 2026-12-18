import 'riwayat_status.dart';
import 'status_paket.dart';
import 'zona_pengiriman.dart';

/// Model data utama untuk paket pengiriman.
class Paket {
  const Paket({
    this.id,
    required this.nomorResi,
    required this.namaPengirim,
    required this.namaPenerima,
    required this.alamatTujuan,
    required this.beratAsli,
    required this.panjang,
    required this.lebar,
    required this.tinggi,
    required this.zona,
    required this.beratVolume,
    required this.beratDitagih,
    required this.ongkosKirim,
    required this.status,
    required this.dibuatPada,
    this.riwayat = const [],
  });

  final int? id;
  final String nomorResi;
  final String namaPengirim;
  final String namaPenerima;
  final String alamatTujuan;
  final double beratAsli;
  final double panjang;
  final double lebar;
  final double tinggi;
  final ZonaPengiriman zona;
  final double beratVolume;
  final int beratDitagih;
  final int ongkosKirim;
  final StatusPaket status;
  final DateTime dibuatPada;
  final List<RiwayatStatus> riwayat;

  Paket copyWith({
    int? id,
    String? nomorResi,
    String? namaPengirim,
    String? namaPenerima,
    String? alamatTujuan,
    double? beratAsli,
    double? panjang,
    double? lebar,
    double? tinggi,
    ZonaPengiriman? zona,
    double? beratVolume,
    int? beratDitagih,
    int? ongkosKirim,
    StatusPaket? status,
    DateTime? dibuatPada,
    List<RiwayatStatus>? riwayat,
  }) {
    return Paket(
      id: id ?? this.id,
      nomorResi: nomorResi ?? this.nomorResi,
      namaPengirim: namaPengirim ?? this.namaPengirim,
      namaPenerima: namaPenerima ?? this.namaPenerima,
      alamatTujuan: alamatTujuan ?? this.alamatTujuan,
      beratAsli: beratAsli ?? this.beratAsli,
      panjang: panjang ?? this.panjang,
      lebar: lebar ?? this.lebar,
      tinggi: tinggi ?? this.tinggi,
      zona: zona ?? this.zona,
      beratVolume: beratVolume ?? this.beratVolume,
      beratDitagih: beratDitagih ?? this.beratDitagih,
      ongkosKirim: ongkosKirim ?? this.ongkosKirim,
      status: status ?? this.status,
      dibuatPada: dibuatPada ?? this.dibuatPada,
      riwayat: riwayat ?? this.riwayat,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      if (id != null) 'id': id,
      'nomor_resi': nomorResi,
      'nama_pengirim': namaPengirim,
      'nama_penerima': namaPenerima,
      'alamat_tujuan': alamatTujuan,
      'berat_asli': beratAsli,
      'panjang': panjang,
      'lebar': lebar,
      'tinggi': tinggi,
      'zona': zona.label,
      'berat_volume': beratVolume,
      'berat_ditagih': beratDitagih,
      'ongkos_kirim': ongkosKirim,
      'status': status.label,
      'dibuat_pada': dibuatPada.toIso8601String(),
    };
  }

  factory Paket.fromMap(
    Map<String, dynamic> map, {
    List<RiwayatStatus> riwayat = const [],
  }) {
    return Paket(
      id: map['id'] as int?,
      nomorResi: map['nomor_resi'] as String,
      namaPengirim: map['nama_pengirim'] as String,
      namaPenerima: map['nama_penerima'] as String,
      alamatTujuan: map['alamat_tujuan'] as String,
      beratAsli: (map['berat_asli'] as num).toDouble(),
      panjang: (map['panjang'] as num).toDouble(),
      lebar: (map['lebar'] as num).toDouble(),
      tinggi: (map['tinggi'] as num).toDouble(),
      zona: ZonaPengiriman.fromLabel(map['zona'] as String),
      beratVolume: (map['berat_volume'] as num).toDouble(),
      beratDitagih: map['berat_ditagih'] as int,
      ongkosKirim: map['ongkos_kirim'] as int,
      status: StatusPaket.fromLabel(map['status'] as String),
      dibuatPada: DateTime.parse(map['dibuat_pada'] as String),
      riwayat: riwayat,
    );
  }
}
