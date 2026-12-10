import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:corner_rate/services/local_storage_service.dart';
import 'package:corner_rate/providers/auth_provider.dart';
import 'package:corner_rate/providers/kuliner_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CornerRate Local-First & Auth Unit Tests', () {
    late LocalStorageService storageService;
    late AuthProvider authProvider;
    late KulinerProvider kulinerProvider;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      storageService = LocalStorageService();
      await storageService.init();

      authProvider = AuthProvider(storageService);
      kulinerProvider = KulinerProvider(storageService);
      await kulinerProvider.loadAll();
    });

    test('Seed Data Kuliner Sampit & Akun Demo dimuat dengan benar', () async {
      final users = await storageService.getUsers();
      expect(users.length, equals(2));
      expect(users.any((u) => u.email == 'admin@cornerrate.id'), isTrue);
      expect(users.any((u) => u.email == 'user@cornerrate.id'), isTrue);

      final tempat = await storageService.getTempatMakan();
      expect(tempat.length, equals(7));

      final disetujui = tempat.where((t) => t.status == 'disetujui').toList();
      final menunggu = tempat.where((t) => t.status == 'menunggu').toList();
      expect(disetujui.length, equals(6));
      expect(menunggu.length, equals(1));

      // Verifikasi deskripsi terisi
      expect(tempat.first.deskripsi.isNotEmpty, isTrue);
    });

    test('Alur Login Pengguna & Admin berhasil', () async {
      final loginUserSuccess = await authProvider.login('user@cornerrate.id', 'user123');
      expect(loginUserSuccess, isTrue);
      expect(authProvider.isLoggedIn, isTrue);
      expect(authProvider.isAdmin, isFalse);
      expect(authProvider.currentUser?.nama, equals('Syahtria Akbaruari'));

      await authProvider.logout();
      expect(authProvider.isLoggedIn, isFalse);

      final loginAdminSuccess = await authProvider.login('admin@cornerrate.id', 'admin123');
      expect(loginAdminSuccess, isTrue);
      expect(authProvider.isAdmin, isTrue);
    });

    test('Alur Verifikasi Admin: Setujui Usulan Tempat Makan', () async {
      final tempatMenungguAwal = kulinerProvider.tempatMenunggu;
      expect(tempatMenungguAwal.length, equals(1));
      final tempatId = tempatMenungguAwal.first.id;

      await kulinerProvider.verifikasiTempat(tempatId, 'disetujui');
      expect(kulinerProvider.tempatMenunggu.length, equals(0));
      expect(kulinerProvider.tempatDisetujui.any((t) => t.id == tempatId), isTrue);
    });

    test('Validasi 1 User 1 Ulasan dengan 3 Elemen Rating & Rekalkulasi', () async {
      const testTempatId = 'tm-001';
      final tempatAwal = kulinerProvider.semuaTempat.firstWhere((t) => t.id == testTempatId);
      final jumlahUlasanAwal = tempatAwal.jumlahUlasan;

      // User yang belum pernah ulas tm-001 dengan 3 elemen rating
      final ulasanSuccess = await kulinerProvider.tambahUlasan(
        tempatId: testTempatId,
        uid: 'user-new-999',
        namaPengguna: 'Pengulas Baru',
        ratingRasa: 5,
        ratingServis: 4,
        ratingHarga: 4,
        teks: 'Rasa mantap, servis ramah, harga bersahabat!',
      );
      expect(ulasanSuccess, isTrue);

      final tempatSetelahUlas = kulinerProvider.semuaTempat.firstWhere((t) => t.id == testTempatId);
      expect(tempatSetelahUlas.jumlahUlasan, equals(jumlahUlasanAwal + 1));
      expect(tempatSetelahUlas.ratingRasaRataRata > 0, isTrue);
      expect(tempatSetelahUlas.ratingServisRataRata > 0, isTrue);
      expect(tempatSetelahUlas.ratingHargaRataRata > 0, isTrue);

      // Coba ulas lagi dengan UID yang sama -> HARUS GAGAL
      final ulasanKedua = await kulinerProvider.tambahUlasan(
        tempatId: testTempatId,
        uid: 'user-new-999',
        namaPengguna: 'Pengulas Baru',
        ratingRasa: 1,
        ratingServis: 1,
        ratingHarga: 1,
        teks: 'Ulasan spam kedua',
      );
      expect(ulasanKedua, isFalse);
    });
  });
}
