import 'package:flutter/foundation.dart';

import '../logic/status_validator.dart';
import '../models/paket.dart';
import '../models/status_paket.dart';
import '../models/zona_pengiriman.dart';
import '../services/database_service.dart';

/// State management utama untuk daftar paket, filter status, dan operasi CRUD.
class PaketProvider extends ChangeNotifier {
  PaketProvider({DatabaseService? db}) : _db = db ?? DatabaseService.instance;

  final DatabaseService _db;

  List<Paket> _items = [];
  bool _isLoading = false;
  String? _errorMessage;
  StatusPaket? _selectedFilter;

  List<Paket> get items => List.unmodifiable(_items);
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  StatusPaket? get selectedFilter => _selectedFilter;

  List<Paket> get filteredItems {
    if (_selectedFilter == null) return items;
    return _items.where((p) => p.status == _selectedFilter).toList();
  }

  int get totalCount => _items.length;
  int get diterimaCount =>
      _items.where((p) => p.status == StatusPaket.diterima).length;
  int get dikirimCount =>
      _items.where((p) => p.status == StatusPaket.dikirim).length;
  int get sampaiCount =>
      _items.where((p) => p.status == StatusPaket.sampai).length;

  void setFilter(StatusPaket? status) {
    _selectedFilter = status;
    notifyListeners();
  }

  Future<void> loadPaket() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await _db.getAllPaket();
    } catch (e) {
      _errorMessage = 'Gagal memuat data paket: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<Paket> createPaket({
    required String namaPengirim,
    required String namaPenerima,
    required String alamatTujuan,
    required double beratAsli,
    required double panjang,
    required double lebar,
    required double tinggi,
    required ZonaPengiriman zona,
  }) async {
    final created = await _db.insertPaket(
      namaPengirim: namaPengirim,
      namaPenerima: namaPenerima,
      alamatTujuan: alamatTujuan,
      beratAsli: beratAsli,
      panjang: panjang,
      lebar: lebar,
      tinggi: tinggi,
      zona: zona,
    );
    _items = [created, ..._items];
    notifyListeners();
    return created;
  }

  Future<Paket> updatePaket(Paket paket) async {
    final updated = await _db.updatePaket(paket);
    final index = _items.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _items[index] = updated;
      notifyListeners();
    }
    return updated;
  }

  Future<Paket> advancePaketStatus(Paket paket) async {
    final next = StatusValidator.nextStatus(paket.status);
    if (next == null) {
      throw StateError('Paket sudah berada pada status akhir (Sampai).');
    }
    final updated = await _db.advanceStatus(paket, next);
    final index = _items.indexWhere((p) => p.id == updated.id);
    if (index != -1) {
      _items[index] = updated;
      notifyListeners();
    }
    return updated;
  }

  Future<void> deletePaket(int id) async {
    await _db.deletePaket(id);
    _items.removeWhere((p) => p.id == id);
    notifyListeners();
  }

  Future<Paket?> findByResi(String nomorResi) async {
    return _db.getPaketByResi(nomorResi);
  }

  Paket? getById(int id) {
    for (final p in _items) {
      if (p.id == id) return p;
    }
    return null;
  }
}
