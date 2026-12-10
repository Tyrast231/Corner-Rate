import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user_model.dart';
import '../models/tempat_makan_model.dart';
import '../models/ulasan_model.dart';
import '../models/aktivitas_model.dart';
import '../core/utils/dummy_images.dart';

/// Service penyimpanan lokal menggunakan SharedPreferences.
/// Menyimpan seluruh data sebagai JSON string.
class LocalStorageService {
  static const String _keyUsers = 'cr_users';
  static const String _keyTempatMakan = 'cr_tempat_makan';
  static const String _keyUlasan = 'cr_ulasan';
  static const String _keyAktivitas = 'cr_aktivitas';
  static const String _keyCurrentUserId = 'cr_current_user_id';
  static const String _keySeededVersion = 'cr_seeded_v2';

  late SharedPreferences _prefs;

  /// Inisialisasi service dan jalankan seed data jika pertama kali.
  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    final alreadySeeded = _prefs.getBool(_keySeededVersion) ?? false;
    if (!alreadySeeded) {
      await _seedData();
      await _prefs.setBool(_keySeededVersion, true);
    }
  }

  // ─── USERS ──────────────────────────────────────────────

  Future<List<UserModel>> getUsers() async {
    final jsonStr = _prefs.getString(_keyUsers);
    if (jsonStr == null) return [];
    final List<dynamic> list = json.decode(jsonStr);
    return list.map((e) => UserModel.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<void> saveUsers(List<UserModel> users) async {
    final jsonStr = json.encode(users.map((e) => e.toJson()).toList());
    await _prefs.setString(_keyUsers, jsonStr);
  }

  Future<UserModel?> getUserByEmail(String email) async {
    final users = await getUsers();
    try {
      return users.firstWhere((u) => u.email.toLowerCase() == email.toLowerCase());
    } catch (_) {
      return null;
    }
  }

  Future<UserModel?> getUserByUid(String uid) async {
    final users = await getUsers();
    try {
      return users.firstWhere((u) => u.uid == uid);
    } catch (_) {
      return null;
    }
  }

  Future<void> addUser(UserModel user) async {
    final users = await getUsers();
    users.add(user);
    await saveUsers(users);
  }

  // ─── TEMPAT MAKAN ──────────────────────────────────────

  Future<List<TempatMakanModel>> getTempatMakan() async {
    final jsonStr = _prefs.getString(_keyTempatMakan);
    if (jsonStr == null) return [];
    final List<dynamic> list = json.decode(jsonStr);
    return list
        .map((e) => TempatMakanModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveTempatMakan(List<TempatMakanModel> data) async {
    final jsonStr = json.encode(data.map((e) => e.toJson()).toList());
    await _prefs.setString(_keyTempatMakan, jsonStr);
  }

  Future<void> addTempatMakan(TempatMakanModel tempat) async {
    final data = await getTempatMakan();
    data.add(tempat);
    await saveTempatMakan(data);
  }

  Future<void> updateTempatMakan(TempatMakanModel updated) async {
    final data = await getTempatMakan();
    final idx = data.indexWhere((t) => t.id == updated.id);
    if (idx != -1) {
      data[idx] = updated;
      await saveTempatMakan(data);
    }
  }

  Future<void> deleteTempatMakan(String id) async {
    final data = await getTempatMakan();
    data.removeWhere((t) => t.id == id);
    await saveTempatMakan(data);
  }

  // ─── ULASAN ─────────────────────────────────────────────

  Future<List<UlasanModel>> getUlasan() async {
    final jsonStr = _prefs.getString(_keyUlasan);
    if (jsonStr == null) return [];
    final List<dynamic> list = json.decode(jsonStr);
    return list
        .map((e) => UlasanModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveUlasan(List<UlasanModel> data) async {
    final jsonStr = json.encode(data.map((e) => e.toJson()).toList());
    await _prefs.setString(_keyUlasan, jsonStr);
  }

  Future<void> addUlasan(UlasanModel ulasan) async {
    final data = await getUlasan();
    data.add(ulasan);
    await saveUlasan(data);
  }

  Future<void> deleteUlasan(String id) async {
    final data = await getUlasan();
    data.removeWhere((u) => u.id == id);
    await saveUlasan(data);
  }

  // ─── AKTIVITAS ──────────────────────────────────────────

  Future<List<AktivitasModel>> getAktivitas() async {
    final jsonStr = _prefs.getString(_keyAktivitas);
    if (jsonStr == null) return [];
    final List<dynamic> list = json.decode(jsonStr);
    return list
        .map((e) => AktivitasModel.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveAktivitas(List<AktivitasModel> data) async {
    final jsonStr = json.encode(data.map((e) => e.toJson()).toList());
    await _prefs.setString(_keyAktivitas, jsonStr);
  }

  Future<void> addAktivitas(AktivitasModel aktivitas) async {
    final data = await getAktivitas();
    data.add(aktivitas);
    await saveAktivitas(data);
  }

  // ─── SESI LOGIN ─────────────────────────────────────────

  Future<void> setCurrentUserId(String? uid) async {
    if (uid == null) {
      await _prefs.remove(_keyCurrentUserId);
    } else {
      await _prefs.setString(_keyCurrentUserId, uid);
    }
  }

  Future<String?> getCurrentUserId() async {
    return _prefs.getString(_keyCurrentUserId);
  }

  // ─── SEED DATA ──────────────────────────────────────────

  Future<void> _seedData() async {
    final now = DateTime.now();

    // ── Akun bawaan ──
    final users = [
      UserModel(
        uid: 'admin-001',
        nama: 'Admin CornerRate',
        email: 'admin@cornerrate.id',
        password: 'admin123',
        peran: 'admin',
        tanggalDaftar: now.subtract(const Duration(days: 30)),
      ),
      UserModel(
        uid: 'user-001',
        nama: 'Syahtria Akbaruari',
        email: 'user@cornerrate.id',
        password: 'user123',
        peran: 'pengguna',
        tanggalDaftar: now.subtract(const Duration(days: 14)),
      ),
    ];
    await saveUsers(users);

    // ── 7 Tempat Makan Kuliner Sampit ──
    final tempatMakan = [
      TempatMakanModel(
        id: 'tm-001',
        nama: 'YouNeed',
        deskripsi:
            'Kedai mie dan bakso kekinian di Sampit dengan porsi melimpah, kuah kaldu sapi gurih, dan aneka pilihan topping bakso urat.',
        alamat: 'Jl. H.M. Arsyad, Samping Doremi',
        kategori: 'Mie & Bakso',
        jamOperasional: '10:00 - 22:00',
        latitude: -2.5345,
        longitude: 112.9510,
        fotoUrl: DummyImages.youNeedBakso,
        status: 'disetujui',
        pengusulUid: 'admin-001',
        ratingRataRata: 4.5,
        ratingRasaRataRata: 4.5,
        ratingServisRataRata: 4.5,
        ratingHargaRataRata: 4.5,
        jumlahUlasan: 2,
        createdAt: now.subtract(const Duration(days: 20)),
      ),
      TempatMakanModel(
        id: 'tm-002',
        nama: 'Macaron Ku',
        deskripsi:
            'Toko camilan manis dan aneka pastry warna-warni favorit anak muda Sampit. Menyediakan dessert box, cake, dan macaron renyah manis.',
        alamat: 'Batu Pirus, Mentawa Baru Hilir',
        kategori: 'Camilan & Dessert',
        jamOperasional: '09:00 - 21:00',
        latitude: -2.5290,
        longitude: 112.9470,
        fotoUrl: DummyImages.macaronKu,
        status: 'disetujui',
        pengusulUid: 'admin-001',
        ratingRataRata: 4.0,
        ratingRasaRataRata: 4.0,
        ratingServisRataRata: 4.0,
        ratingHargaRataRata: 4.0,
        jumlahUlasan: 1,
        createdAt: now.subtract(const Duration(days: 18)),
      ),
      TempatMakanModel(
        id: 'tm-003',
        nama: 'Pecel Lele Bu Wijo',
        deskripsi:
            'Warung tenda pecel lele legendaris dengan sambal terasi ulek segar, lalapan komplit, dan lele goreng renyah bumbu kuning.',
        alamat: 'Baamang Tengah 1, Sampit',
        kategori: 'Nasi & Lauk',
        jamOperasional: '11:00 - 21:00',
        latitude: -2.5260,
        longitude: 112.9550,
        fotoUrl: DummyImages.pecelLeleBuWijo,
        status: 'disetujui',
        pengusulUid: 'user-001',
        ratingRataRata: 4.2,
        ratingRasaRataRata: 4.5,
        ratingServisRataRata: 4.0,
        ratingHargaRataRata: 4.0,
        jumlahUlasan: 2,
        createdAt: now.subtract(const Duration(days: 15)),
      ),
      TempatMakanModel(
        id: 'tm-004',
        nama: 'Bubur Ayam Lydia',
        deskripsi:
            'Sarapan wajib warga Sampit di sekitar Taman Kota. Bubur kental gurih disajikan dengan suwiran ayam melimpah, cakwe, dan kerupuk renyah.',
        alamat: 'Taman Kota Sampit, Jl. S. Parman',
        kategori: 'Nasi & Lauk',
        jamOperasional: '06:00 - 12:00',
        latitude: -2.5330,
        longitude: 112.9480,
        fotoUrl: DummyImages.buburAyamLydia,
        status: 'disetujui',
        pengusulUid: 'admin-001',
        ratingRataRata: 4.8,
        ratingRasaRataRata: 5.0,
        ratingServisRataRata: 4.7,
        ratingHargaRataRata: 4.7,
        jumlahUlasan: 3,
        createdAt: now.subtract(const Duration(days: 12)),
      ),
      TempatMakanModel(
        id: 'tm-005',
        nama: 'Nanas Maduku',
        deskripsi:
            'Gerai olahan nanas madu segar khas Kotim. Menyajikan rujak manis, jus nanas dingin, dan es buah pelepas dahaga di tengah cuaca panas Sampit.',
        alamat: 'Depan STIE Sampit, Jl. Walter Condrat',
        kategori: 'Camilan & Dessert',
        jamOperasional: '10:00 - 20:00',
        latitude: -2.5380,
        longitude: 112.9420,
        fotoUrl: DummyImages.nanasMaduku,
        status: 'disetujui',
        pengusulUid: 'user-001',
        ratingRataRata: 3.5,
        ratingRasaRataRata: 3.5,
        ratingServisRataRata: 3.5,
        ratingHargaRataRata: 3.5,
        jumlahUlasan: 2,
        createdAt: now.subtract(const Duration(days: 10)),
      ),
      TempatMakanModel(
        id: 'tm-006',
        nama: 'Kopi & Roti Corner',
        deskripsi:
            'Kafe santai bernuansa hangat dengan sajian kopi seduh manual, roti bakar aneka selai, dan fasilitas WiFi nyaman untuk bercengkerama.',
        alamat: 'Jl. Kapten Mulyono No. 21, Sampit',
        kategori: 'Kafe & Kopi',
        jamOperasional: '08:00 - 23:00',
        latitude: -2.5300,
        longitude: 112.9530,
        fotoUrl: DummyImages.kopiRotiCorner,
        status: 'disetujui',
        pengusulUid: 'admin-001',
        ratingRataRata: 4.3,
        ratingRasaRataRata: 4.5,
        ratingServisRataRata: 4.0,
        ratingHargaRataRata: 4.5,
        jumlahUlasan: 2,
        createdAt: now.subtract(const Duration(days: 8)),
      ),
      TempatMakanModel(
        id: 'tm-007',
        nama: 'Warung Ikan Bakar Mentaya',
        deskripsi:
            'Spesialis ikan bakar sungai khas bantaran Sungai Mentaya dengan lumuran bumbu kecap pedas manis dan sambal terasi bakar.',
        alamat: 'Jl. Iskandar, Mentawa Baru Hilir, Sampit',
        kategori: 'Nasi & Lauk',
        jamOperasional: '11:00 - 22:00',
        latitude: -2.5320,
        longitude: 112.9460,
        fotoUrl: DummyImages.ikanBakarMentaya,
        status: 'menunggu',
        pengusulUid: 'user-001',
        ratingRataRata: 0.0,
        ratingRasaRataRata: 0.0,
        ratingServisRataRata: 0.0,
        ratingHargaRataRata: 0.0,
        jumlahUlasan: 0,
        createdAt: now.subtract(const Duration(days: 2)),
      ),
    ];
    await saveTempatMakan(tempatMakan);

    // ── Ulasan awal lengkap dengan 3 elemen rating & foto dummy ──
    final ulasan = [
      UlasanModel(
        id: 'ul-001',
        tempatId: 'tm-001',
        uid: 'user-001',
        namaPengguna: 'Syahtria Akbaruari',
        ratingRasa: 5,
        ratingServis: 5,
        ratingHarga: 5,
        teks: 'Mie baksonya enak banget, porsi besar dan kuah kaldunya gurih!',
        fotoUrl: DummyImages.reviewBakso,
        tanggal: now.subtract(const Duration(days: 13)),
      ),
      UlasanModel(
        id: 'ul-002',
        tempatId: 'tm-001',
        uid: 'admin-001',
        namaPengguna: 'Admin CornerRate',
        ratingRasa: 4,
        ratingServis: 4,
        ratingHarga: 4,
        teks: 'Kuahnya gurih, tempatnya bersih dan pelayanannya cepat.',
        fotoUrl: '',
        tanggal: now.subtract(const Duration(days: 11)),
      ),
      UlasanModel(
        id: 'ul-003',
        tempatId: 'tm-002',
        uid: 'user-001',
        namaPengguna: 'Syahtria Akbaruari',
        ratingRasa: 4,
        ratingServis: 4,
        ratingHarga: 4,
        teks: 'Macaron-nya lembut dan renyah, manisnya pas serta harga bersahabat.',
        fotoUrl: DummyImages.reviewMacaron,
        tanggal: now.subtract(const Duration(days: 10)),
      ),
      UlasanModel(
        id: 'ul-004',
        tempatId: 'tm-003',
        uid: 'user-001',
        namaPengguna: 'Syahtria Akbaruari',
        ratingRasa: 5,
        ratingServis: 4,
        ratingHarga: 4,
        teks: 'Pecel lelenya renyah luar dalam, sambel terasinya juara!',
        fotoUrl: DummyImages.reviewPecel,
        tanggal: now.subtract(const Duration(days: 9)),
      ),
      UlasanModel(
        id: 'ul-005',
        tempatId: 'tm-003',
        uid: 'admin-001',
        namaPengguna: 'Admin CornerRate',
        ratingRasa: 4,
        ratingServis: 4,
        ratingHarga: 4,
        teks: 'Porsi nasi banyak dan lalapan segar. Tempat makan malam favorit.',
        fotoUrl: '',
        tanggal: now.subtract(const Duration(days: 8)),
      ),
      UlasanModel(
        id: 'ul-006',
        tempatId: 'tm-004',
        uid: 'user-001',
        namaPengguna: 'Syahtria Akbaruari',
        ratingRasa: 5,
        ratingServis: 5,
        ratingHarga: 5,
        teks: 'Bubur ayamnya paling nikmat se-Sampit! Cakwe melimpah.',
        fotoUrl: DummyImages.reviewBubur,
        tanggal: now.subtract(const Duration(days: 7)),
      ),
      UlasanModel(
        id: 'ul-007',
        tempatId: 'tm-004',
        uid: 'admin-001',
        namaPengguna: 'Admin CornerRate',
        ratingRasa: 5,
        ratingServis: 4,
        ratingHarga: 5,
        teks: 'Topping lengkap, kuah kuning gurih kental khas.',
        fotoUrl: '',
        tanggal: now.subtract(const Duration(days: 6)),
      ),
      UlasanModel(
        id: 'ul-008',
        tempatId: 'tm-004',
        uid: 'user-002',
        namaPengguna: 'Warga Sampit',
        ratingRasa: 5,
        ratingServis: 5,
        ratingHarga: 4,
        teks: 'Pelayanan cepat walau antrean pagi ramai.',
        fotoUrl: '',
        tanggal: now.subtract(const Duration(days: 5)),
      ),
      UlasanModel(
        id: 'ul-009',
        tempatId: 'tm-005',
        uid: 'user-001',
        namaPengguna: 'Syahtria Akbaruari',
        ratingRasa: 3,
        ratingServis: 4,
        ratingHarga: 4,
        teks: 'Olahan nanas segar dan unik, pas untuk udara panas siang hari.',
        fotoUrl: '',
        tanggal: now.subtract(const Duration(days: 4)),
      ),
      UlasanModel(
        id: 'ul-010',
        tempatId: 'tm-005',
        uid: 'admin-001',
        namaPengguna: 'Admin CornerRate',
        ratingRasa: 4,
        ratingServis: 3,
        ratingHarga: 3,
        teks: 'Rujak manisnya segar dan porsinya lumayan.',
        fotoUrl: '',
        tanggal: now.subtract(const Duration(days: 3)),
      ),
      UlasanModel(
        id: 'ul-011',
        tempatId: 'tm-006',
        uid: 'user-001',
        namaPengguna: 'Syahtria Akbaruari',
        ratingRasa: 4,
        ratingServis: 4,
        ratingHarga: 4,
        teks: 'Kopinya mantap, suasananya tenang dan cocok buat santai.',
        fotoUrl: DummyImages.reviewKopi,
        tanggal: now.subtract(const Duration(days: 2)),
      ),
      UlasanModel(
        id: 'ul-012',
        tempatId: 'tm-006',
        uid: 'admin-001',
        namaPengguna: 'Admin CornerRate',
        ratingRasa: 5,
        ratingServis: 4,
        ratingHarga: 5,
        teks: 'Roti bakarnya lezat dan harganya ramah kantong.',
        fotoUrl: '',
        tanggal: now.subtract(const Duration(days: 1)),
      ),
    ];
    await saveUlasan(ulasan);

    // ── Aktivitas awal ──
    final aktivitas = [
      AktivitasModel(
        id: 'ak-001',
        deskripsi: 'Admin CornerRate mendaftarkan akun admin.',
        tanggal: now.subtract(const Duration(days: 30)),
      ),
      AktivitasModel(
        id: 'ak-002',
        deskripsi: 'Syahtria Akbaruari mendaftar sebagai pengguna baru.',
        tanggal: now.subtract(const Duration(days: 14)),
      ),
      AktivitasModel(
        id: 'ak-003',
        deskripsi: 'Syahtria Akbaruari mengusulkan Warung Ikan Bakar Mentaya.',
        tanggal: now.subtract(const Duration(days: 2)),
      ),
      AktivitasModel(
        id: 'ak-004',
        deskripsi: 'Syahtria Akbaruari memberi ulasan untuk Kopi & Roti Corner.',
        tanggal: now.subtract(const Duration(days: 2)),
      ),
    ];
    await saveAktivitas(aktivitas);
  }
}
