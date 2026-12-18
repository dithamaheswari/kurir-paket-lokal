import 'dart:math';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../logic/shipping_calculator.dart';
import '../logic/status_validator.dart';
import '../models/paket.dart';
import '../models/riwayat_status.dart';
import '../models/status_paket.dart';
import '../models/zona_pengiriman.dart';

/// Layanan penyimpanan lokal persisten menggunakan SQLite (`sqflite`).
class DatabaseService {
  DatabaseService._();
  static final DatabaseService instance = DatabaseService._();

  static const _dbName = 'kurir_paket_lokal.db';
  static const _dbVersion = 1;
  static const _tablePaket = 'paket';
  static const _tableRiwayat = 'riwayat_status';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE $_tablePaket (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nomor_resi TEXT NOT NULL UNIQUE,
            nama_pengirim TEXT NOT NULL,
            nama_penerima TEXT NOT NULL,
            alamat_tujuan TEXT NOT NULL,
            berat_asli REAL NOT NULL,
            panjang REAL NOT NULL,
            lebar REAL NOT NULL,
            tinggi REAL NOT NULL,
            zona TEXT NOT NULL,
            berat_volume REAL NOT NULL,
            berat_ditagih INTEGER NOT NULL,
            ongkos_kirim INTEGER NOT NULL,
            status TEXT NOT NULL,
            dibuat_pada TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE $_tableRiwayat (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            paket_id INTEGER NOT NULL,
            status TEXT NOT NULL,
            waktu TEXT NOT NULL,
            keterangan TEXT,
            FOREIGN KEY (paket_id) REFERENCES $_tablePaket (id) ON DELETE CASCADE
          )
        ''');
      },
    );
  }

  /// Menghasilkan nomor resi unik format `KPL-YYYYMMDD-XXXX`.
  String generateNomorResi([DateTime? now]) {
    final date = now ?? DateTime.now();
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = Random();
    final suffix = List.generate(
      4,
      (_) => chars[rand.nextInt(chars.length)],
    ).join();
    return 'KPL-$y$m$d-$suffix';
  }

  Future<List<RiwayatStatus>> _getRiwayatByPaketId(
    Database db,
    int paketId,
  ) async {
    final rows = await db.query(
      _tableRiwayat,
      where: 'paket_id = ?',
      whereArgs: [paketId],
      orderBy: 'waktu ASC',
    );
    return rows.map(RiwayatStatus.fromMap).toList();
  }

  /// Mengambil seluruh paket beserta riwayat statusnya, diurutkan terbaru.
  Future<List<Paket>> getAllPaket() async {
    final db = await database;
    final rows = await db.query(_tablePaket, orderBy: 'dibuat_pada DESC');
    final result = <Paket>[];
    for (final row in rows) {
      final id = row['id'] as int;
      final riwayat = await _getRiwayatByPaketId(db, id);
      result.add(Paket.fromMap(row, riwayat: riwayat));
    }
    return result;
  }

  /// Mencari paket berdasarkan nomor resi (case-insensitive).
  Future<Paket?> getPaketByResi(String nomorResi) async {
    final db = await database;
    final normalized = nomorResi.trim().toUpperCase();
    final rows = await db.query(
      _tablePaket,
      where: 'UPPER(nomor_resi) = ?',
      whereArgs: [normalized],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    final riwayat = await _getRiwayatByPaketId(db, row['id'] as int);
    return Paket.fromMap(row, riwayat: riwayat);
  }

  /// Menambahkan paket baru dengan status awal `Diterima` dan riwayat pertama.
  Future<Paket> insertPaket({
    required String namaPengirim,
    required String namaPenerima,
    required String alamatTujuan,
    required double beratAsli,
    required double panjang,
    required double lebar,
    required double tinggi,
    required ZonaPengiriman zona,
  }) async {
    final db = await database;
    final now = DateTime.now();
    final calc = ShippingCalculator.hitung(
      beratAsli: beratAsli,
      panjang: panjang,
      lebar: lebar,
      tinggi: tinggi,
      zona: zona,
    );

    final paket = Paket(
      nomorResi: generateNomorResi(now),
      namaPengirim: namaPengirim.trim(),
      namaPenerima: namaPenerima.trim(),
      alamatTujuan: alamatTujuan.trim(),
      beratAsli: beratAsli,
      panjang: panjang,
      lebar: lebar,
      tinggi: tinggi,
      zona: zona,
      beratVolume: calc.beratVolume,
      beratDitagih: calc.beratDitagih,
      ongkosKirim: calc.ongkosKirim,
      status: StatusPaket.diterima,
      dibuatPada: now,
    );

    return db.transaction((txn) async {
      final paketId = await txn.insert(_tablePaket, paket.toMap());
      final riwayatPertama = RiwayatStatus(
        paketId: paketId,
        status: StatusPaket.diterima,
        waktu: now,
        keterangan: 'Paket diterima di loket kurir.',
      );
      final riwayatId = await txn.insert(
        _tableRiwayat,
        riwayatPertama.toMap(),
      );
      return paket.copyWith(
        id: paketId,
        riwayat: [
          RiwayatStatus(
            id: riwayatId,
            paketId: paketId,
            status: riwayatPertama.status,
            waktu: riwayatPertama.waktu,
            keterangan: riwayatPertama.keterangan,
          ),
        ],
      );
    });
  }

  /// Memperbarui data paket dan menghitung ulang ongkos kirim.
  Future<Paket> updatePaket(Paket existing) async {
    final db = await database;
    final calc = ShippingCalculator.hitung(
      beratAsli: existing.beratAsli,
      panjang: existing.panjang,
      lebar: existing.lebar,
      tinggi: existing.tinggi,
      zona: existing.zona,
    );

    final updated = existing.copyWith(
      beratVolume: calc.beratVolume,
      beratDitagih: calc.beratDitagih,
      ongkosKirim: calc.ongkosKirim,
    );

    await db.update(
      _tablePaket,
      updated.toMap(),
      where: 'id = ?',
      whereArgs: [updated.id],
    );

    final riwayat = await _getRiwayatByPaketId(db, updated.id!);
    return updated.copyWith(riwayat: riwayat);
  }

  /// Memajukan status paket sesuai aturan bisnis dan mencatat riwayat baru.
  Future<Paket> advanceStatus(Paket paket, StatusPaket nextStatus) async {
    StatusValidator.validateTransition(paket.status, nextStatus);
    final db = await database;
    final now = DateTime.now();

    final keterangan = switch (nextStatus) {
      StatusPaket.dikirim => 'Paket sedang dalam perjalanan menuju penerima.',
      StatusPaket.sampai => 'Paket telah sampai dan diterima oleh penerima.',
      StatusPaket.diterima => 'Paket diterima di loket kurir.',
    };

    return db.transaction((txn) async {
      await txn.update(
        _tablePaket,
        {'status': nextStatus.label},
        where: 'id = ?',
        whereArgs: [paket.id],
      );

      final newRiwayat = RiwayatStatus(
        paketId: paket.id!,
        status: nextStatus,
        waktu: now,
        keterangan: keterangan,
      );
      final riwayatId = await txn.insert(_tableRiwayat, newRiwayat.toMap());
      final savedRiwayat = RiwayatStatus(
        id: riwayatId,
        paketId: paket.id!,
        status: nextStatus,
        waktu: now,
        keterangan: keterangan,
      );

      return paket.copyWith(
        status: nextStatus,
        riwayat: [...paket.riwayat, savedRiwayat],
      );
    });
  }

  /// Menghapus paket beserta riwayatnya (ON DELETE CASCADE).
  Future<void> deletePaket(int id) async {
    final db = await database;
    await db.delete(_tablePaket, where: 'id = ?', whereArgs: [id]);
  }
}
