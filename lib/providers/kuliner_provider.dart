import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/tempat_makan_model.dart';
import '../models/ulasan_model.dart';
import '../models/aktivitas_model.dart';
import '../services/local_storage_service.dart';

/// Provider bisnis utama: CRUD tempat makan, pencarian, filter,
/// rekomendasi, ulasan 3 elemen (Rasa, Servis, Harga), verifikasi, dan moderasi admin.
class KulinerProvider extends ChangeNotifier {
  final LocalStorageService _storage;

  List<UserModel> _semuaUser = [];
  List<TempatMakanModel> _semuaTempat = [];
  List<UlasanModel> _semuaUlasan = [];
  List<AktivitasModel> _semuaAktivitas = [];

  String _searchQuery = '';
  String _selectedKategori = 'Semua';
  bool _isLoading = false;

  KulinerProvider(this._storage);

  // ─── GETTERS ────────────────────────────────────────────

  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  String get selectedKategori => _selectedKategori;
  List<UserModel> get semuaUser => _semuaUser;
  List<TempatMakanModel> get semuaTempat => _semuaTempat;
  List<UlasanModel> get semuaUlasan => _semuaUlasan;
  List<AktivitasModel> get semuaAktivitas => _semuaAktivitas;

  /// Daftar kategori chip.
  static const List<String> kategoriList = [
    'Semua',
    'Mie & Bakso',
    'Nasi & Lauk',
    'Kafe & Kopi',
    'Camilan & Dessert',
    'Lainnya',
  ];

  /// Tempat makan yang disetujui saja.
  List<TempatMakanModel> get tempatDisetujui =>
      _semuaTempat.where((t) => t.status == 'disetujui').toList();

  /// Tempat makan menunggu verifikasi.
  List<TempatMakanModel> get tempatMenunggu =>
      _semuaTempat.where((t) => t.status == 'menunggu').toList();

  /// Hasil pencarian & filter (hanya status disetujui).
  List<TempatMakanModel> get filteredTempat {
    var result = tempatDisetujui;

    // Filter kategori
    if (_selectedKategori != 'Semua') {
      result = result.where((t) => t.kategori == _selectedKategori).toList();
    }

    // Filter pencarian teks (nama, kategori, alamat, deskripsi)
    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      result = result.where((t) {
        return t.nama.toLowerCase().contains(q) ||
            t.kategori.toLowerCase().contains(q) ||
            t.alamat.toLowerCase().contains(q) ||
            t.deskripsi.toLowerCase().contains(q);
      }).toList();
    }

    return result;
  }

  /// Rekomendasi: urut rating tertinggi, lalu jumlah ulasan terbanyak.
  List<TempatMakanModel> get rekomendasi {
    final list = List<TempatMakanModel>.from(tempatDisetujui);
    list.sort((a, b) {
      final cmp = b.ratingRataRata.compareTo(a.ratingRataRata);
      if (cmp != 0) return cmp;
      return b.jumlahUlasan.compareTo(a.jumlahUlasan);
    });
    return list.take(5).toList();
  }

  // ─── LOAD DATA ──────────────────────────────────────────

  Future<void> loadAll() async {
    _isLoading = true;
    notifyListeners();

    _semuaUser = await _storage.getUsers();
    _semuaTempat = await _storage.getTempatMakan();
    _semuaUlasan = await _storage.getUlasan();
    _semuaAktivitas = await _storage.getAktivitas();

    _isLoading = false;
    notifyListeners();
  }

  // ─── PENCARIAN & FILTER ─────────────────────────────────

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setKategori(String kategori) {
    _selectedKategori = kategori;
    notifyListeners();
  }

  // ─── ULASAN (UCD00) ─────────────────────────────────────

  /// Ambil ulasan untuk satu tempat makan.
  List<UlasanModel> getUlasanByTempat(String tempatId) {
    return _semuaUlasan.where((u) => u.tempatId == tempatId).toList();
  }

  /// Cek apakah user sudah memberi ulasan di tempat ini.
  bool sudahMemberiUlasan(String tempatId, String uid) {
    return _semuaUlasan.any((u) => u.tempatId == tempatId && u.uid == uid);
  }

  /// Tambah ulasan baru dengan sistem rating 3 elemen (Rasa, Servis, Harga).
  /// Validasi ketat: 1 uid hanya boleh memberi 1 ulasan per tempat_id.
  /// Langsung rekalkulasi rating rata-rata dari masing-masing elemen dan total.
  Future<bool> tambahUlasan({
    required String tempatId,
    required String uid,
    required String namaPengguna,
    required int ratingRasa,
    required int ratingServis,
    required int ratingHarga,
    String teks = '',
    String fotoUrl = '',
  }) async {
    if (sudahMemberiUlasan(tempatId, uid)) return false;

    final ulasan = UlasanModel(
      id: 'ul-${DateTime.now().millisecondsSinceEpoch}',
      tempatId: tempatId,
      uid: uid,
      namaPengguna: namaPengguna,
      ratingRasa: ratingRasa,
      ratingServis: ratingServis,
      ratingHarga: ratingHarga,
      teks: teks,
      fotoUrl: fotoUrl,
    );

    _semuaUlasan.add(ulasan);
    await _storage.saveUlasan(_semuaUlasan);

    // Rekalkulasi rating
    _rekalkulasiRating(tempatId);

    // Log aktivitas
    final tempat = _semuaTempat.firstWhere((t) => t.id == tempatId);
    final aktivitas = AktivitasModel(
      id: 'ak-${DateTime.now().millisecondsSinceEpoch}',
      deskripsi: '$namaPengguna memberi ulasan untuk ${tempat.nama}.',
    );
    _semuaAktivitas.add(aktivitas);
    await _storage.saveAktivitas(_semuaAktivitas);

    notifyListeners();
    return true;
  }

  void _rekalkulasiRating(String tempatId) {
    final ulasanTempat = getUlasanByTempat(tempatId);
    final idx = _semuaTempat.indexWhere((t) => t.id == tempatId);
    if (idx == -1) return;

    if (ulasanTempat.isEmpty) {
      _semuaTempat[idx] = _semuaTempat[idx].copyWith(
        ratingRataRata: 0.0,
        ratingRasaRataRata: 0.0,
        ratingServisRataRata: 0.0,
        ratingHargaRataRata: 0.0,
        jumlahUlasan: 0,
      );
    } else {
      final totalRasa = ulasanTempat.fold<int>(0, (s, u) => s + u.ratingRasa);
      final totalServis = ulasanTempat.fold<int>(0, (s, u) => s + u.ratingServis);
      final totalHarga = ulasanTempat.fold<int>(0, (s, u) => s + u.ratingHarga);

      final avgRasa = totalRasa / ulasanTempat.length;
      final avgServis = totalServis / ulasanTempat.length;
      final avgHarga = totalHarga / ulasanTempat.length;
      final avgTotal = (avgRasa + avgServis + avgHarga) / 3.0;

      _semuaTempat[idx] = _semuaTempat[idx].copyWith(
        ratingRasaRataRata: double.parse(avgRasa.toStringAsFixed(1)),
        ratingServisRataRata: double.parse(avgServis.toStringAsFixed(1)),
        ratingHargaRataRata: double.parse(avgHarga.toStringAsFixed(1)),
        ratingRataRata: double.parse(avgTotal.toStringAsFixed(1)),
        jumlahUlasan: ulasanTempat.length,
      );
    }

    _storage.saveTempatMakan(_semuaTempat);
  }

  // ─── TAMBAH TEMPAT MAKAN (UCE00) ───────────────────────

  Future<void> tambahTempatMakan({
    required String nama,
    String deskripsi = '',
    required String alamat,
    required String kategori,
    required String jamOperasional,
    required double latitude,
    required double longitude,
    required String pengusulUid,
    required String pengusulNama,
    String fotoBase64 = '',
  }) async {
    final tempat = TempatMakanModel(
      id: 'tm-${DateTime.now().millisecondsSinceEpoch}',
      nama: nama,
      deskripsi: deskripsi,
      alamat: alamat,
      kategori: kategori,
      jamOperasional: jamOperasional,
      latitude: latitude,
      longitude: longitude,
      fotoUrl: fotoBase64,
      status: 'menunggu',
      pengusulUid: pengusulUid,
    );

    _semuaTempat.add(tempat);
    await _storage.saveTempatMakan(_semuaTempat);

    // Log aktivitas
    final aktivitas = AktivitasModel(
      id: 'ak-${DateTime.now().millisecondsSinceEpoch}',
      deskripsi: '$pengusulNama mengusulkan $nama.',
    );
    _semuaAktivitas.add(aktivitas);
    await _storage.saveAktivitas(_semuaAktivitas);

    notifyListeners();
  }

  // ─── VERIFIKASI ADMIN (UCF00) ──────────────────────────

  Future<void> verifikasiTempat(String tempatId, String status) async {
    final idx = _semuaTempat.indexWhere((t) => t.id == tempatId);
    if (idx == -1) return;

    _semuaTempat[idx] = _semuaTempat[idx].copyWith(status: status);
    await _storage.saveTempatMakan(_semuaTempat);

    final label = status == 'disetujui' ? 'menyetujui' : 'menolak';
    final aktivitas = AktivitasModel(
      id: 'ak-${DateTime.now().millisecondsSinceEpoch}',
      deskripsi: 'Admin $label usulan ${_semuaTempat[idx].nama}.',
    );
    _semuaAktivitas.add(aktivitas);
    await _storage.saveAktivitas(_semuaAktivitas);

    notifyListeners();
  }

  // ─── KELOLA DATA ADMIN (UCF00) ─────────────────────────

  Future<void> updateTempat(TempatMakanModel updated) async {
    final idx = _semuaTempat.indexWhere((t) => t.id == updated.id);
    if (idx == -1) return;
    _semuaTempat[idx] = updated;
    await _storage.saveTempatMakan(_semuaTempat);
    notifyListeners();
  }

  Future<void> hapusTempat(String id) async {
    final idx = _semuaTempat.indexWhere((t) => t.id == id);
    final nama = idx != -1 ? _semuaTempat[idx].nama : 'Tempat';

    _semuaTempat.removeWhere((t) => t.id == id);
    _semuaUlasan.removeWhere((u) => u.tempatId == id);
    await _storage.saveTempatMakan(_semuaTempat);
    await _storage.saveUlasan(_semuaUlasan);

    final aktivitas = AktivitasModel(
      id: 'ak-${DateTime.now().millisecondsSinceEpoch}',
      deskripsi: 'Admin menghapus data $nama.',
    );
    _semuaAktivitas.add(aktivitas);
    await _storage.saveAktivitas(_semuaAktivitas);

    notifyListeners();
  }

  Future<void> hapusUlasan(String ulasanId) async {
    final ulasan = _semuaUlasan.firstWhere((u) => u.id == ulasanId);
    final tempatId = ulasan.tempatId;
    _semuaUlasan.removeWhere((u) => u.id == ulasanId);
    await _storage.saveUlasan(_semuaUlasan);
    _rekalkulasiRating(tempatId);

    final aktivitas = AktivitasModel(
      id: 'ak-${DateTime.now().millisecondsSinceEpoch}',
      deskripsi: 'Admin menghapus ulasan dari ${ulasan.namaPengguna}.',
    );
    _semuaAktivitas.add(aktivitas);
    await _storage.saveAktivitas(_semuaAktivitas);

    notifyListeners();
  }

  // ─── STATISTIK (UCG00) ─────────────────────────────────

  Map<String, int> get statsSync {
    return {
      'pengguna': _semuaUser.length,
      'tempat_makan': tempatDisetujui.length,
      'ulasan': _semuaUlasan.length,
      'menunggu': tempatMenunggu.length,
    };
  }

  /// Hitung aktivitas per hari untuk 7 hari terakhir (Sen-Min).
  Map<String, int> get aktivitas7Hari {
    final now = DateTime.now();
    final result = <String, int>{};
    const days = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];

    for (int i = 6; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayName = days[date.weekday - 1];
      final count = _semuaAktivitas.where((a) {
        return a.tanggal.year == date.year &&
            a.tanggal.month == date.month &&
            a.tanggal.day == date.day;
      }).length;
      result[dayName] = count;
    }

    return result;
  }
}
