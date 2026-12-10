# PROJECT_MAP.md — Indeks Struktur Kode CornerRate

> File ini dikelola otomatis oleh skill `codebase-graph`. Baca file ini terlebih dahulu sebelum membuka file `.dart`.

## Status Saat Ini
- **Phase 1 ✅ SELESAI** — Setup proyek, dependencies, theme, logo, dan model data.
- **Phase 2 ✅ SELESAI** — LocalStorageService + seed data Sampit, AuthProvider, Login & Register screen, main.dart dengan AuthWrapper.
- **Phase 3 ✅ SELESAI** — Alur utama pengguna (`UCB00`–`UCE00`): KulinerProvider, UserHomeScreen, DetailTempatScreen, AddTempatScreen, integrasi flutter_map, ulasan (1 user 1 ulasan) & rekalkulasi rating otomatis.
- **Phase 4 ✅ SELESAI** — Fitur Admin (`UCF00` & `UCG00`): AdminMainScreen bertema oranye, responsif tablet landscape (Sidebar NavigationRail) & mobile (BottomNavigationBar), 4 Tab, banner Perlu Tindakan, grafik aktivitas mingguan, moderasi data & ulasan real-time.
- **Phase 5 & Penyesuaian Lanjutan ✅ SELESAI**:
  1. Fitur scroll/gulir layaknya HP/tablet di Web/Desktop via `AppScrollBehavior`.
  2. Responsivitas tablet landscape untuk antarmuka Admin (NavigationRail di samping).
  3. Kumpulan foto dummy kuliner Sampit dan ulasan berkualitas (`DummyImages`).
  4. Penambahan foto/gambar pada ulasan pengunjung.
  5. Pengisian alamat otomatis hanya dengan meletakkan/menggeser pin map (`GeocodingService`).
  6. Sistem rating 3 elemen: Rasa Makanan, Servis, dan Rasio Harga beserta kalkulasi rata-rata keseluruhan dan detail elemennya.
  7. Penambahan deskripsi tempat makan (input, detail, edit admin, dan seed data).

## Peta Modul Aktif (`lib/`)

### Entry Point
- `lib/main.dart` → `CornerRateApp` (dengan `AppScrollBehavior`), `AuthWrapper` (routing login otomatis → `UserHomeScreen` jika peran `'pengguna'`, atau `AdminMainScreen` jika peran `'admin'`)

### Core
- `lib/core/theme/app_theme.dart` → `AppColors` (palet warna brand: `#F58220`, `#FFD54F`, `#FFF3E8`, `#222222`), `AppTheme` (Material 3 theme lengkap)
- `lib/core/theme/app_scroll_behavior.dart` → `AppScrollBehavior` (mengaktifkan drag-to-scroll dengan mouse/touchpad layaknya layar sentuh HP atau tablet)
- `lib/core/utils/dummy_images.dart` → `DummyImages` (kumpulan foto dummy kuliner Sampit & ulasan makanan berkualitas tinggi)

### Models
- `lib/models/user_model.dart` → `UserModel` (uid, nama, email, password, peran, tanggal_daftar) + `toJson()`/`fromJson()`/`copyWith()`
- `lib/models/tempat_makan_model.dart` → `TempatMakanModel` (id, nama, deskripsi, alamat, kategori, jam_operasional, lat/lng, foto_url, status, ratingRataRata, ratingRasaRataRata, ratingServisRataRata, ratingHargaRataRata, jumlah_ulasan)
- `lib/models/ulasan_model.dart` → `UlasanModel` (id, tempat_id, uid, nama_pengguna, ratingRasa, ratingServis, ratingHarga, rating, teks, fotoUrl, tanggal)
- `lib/models/aktivitas_model.dart` → `AktivitasModel` (id, deskripsi, tanggal) + `toJson()`/`fromJson()`

### Services
- `lib/services/geocoding_service.dart` → `GeocodingService` (mengubah titik koordinat peta lat/lng menjadi nama jalan dan alamat Kota Sampit secara otomatis)
- `lib/services/local_storage_service.dart` → `LocalStorageService` — CRUD JSON via SharedPreferences, seed data otomatis:
  - 2 akun demo bawaan: `admin@cornerrate.id` / `admin123` (Admin), `user@cornerrate.id` / `user123` (Pengguna)
  - 7 tempat makan Sampit dengan foto dummy, deskripsi lengkap, dan rating 3 elemen (6 disetujui + 1 menunggu)
  - 12 ulasan awal lengkap dengan rincian rating 3 elemen & foto ulasan dummy
  - 4 log aktivitas awal

### Providers
- `lib/providers/auth_provider.dart` → `AuthProvider` (login, register pengguna, logout, cek sesi aktif, error handling)
- `lib/providers/kuliner_provider.dart` → `KulinerProvider` (CRUD tempat makan, pencarian nama/alamat/kategori/deskripsi, filter kategori, rekomendasi, tambah ulasan 3 elemen rating + foto + rekalkulasi rata-rata otomatis, usulan tempat baru berstatus menunggu, verifikasi setujui/tolak admin, edit/hapus tempat, moderasi ulasan, dan statistik 7 hari)

### Widgets
- `lib/widgets/corner_rate_logo.dart` → `CornerRateLogo` (teks "Corner Rate" + lengkungan senyum kuning via CustomPainter)
- `lib/widgets/star_rating_widget.dart` → `StarRatingDisplay` (read-only 5 bintang), `StarRatingInput` (interaktif 1–5 bintang)
- `lib/widgets/tempat_makan_card.dart` → `TempatMakanListItem` (baris vertikal daftar tempat makan), `RekomendasiCard` (kartu horizontal rekomendasi)

### Screens — Autentikasi (`UCA00`)
- `lib/screens/auth/login_screen.dart` → `LoginScreen` (form email & password, validasi, tombol bantuan isi cepat demo Pengguna/Admin)
- `lib/screens/auth/register_screen.dart` → `RegisterScreen` (form registrasi pengguna baru + auto-login)

### Screens — Pengguna (`UCB00`–`UCE00`)
- `lib/screens/user/user_home_screen.dart` → `UserHomeScreen` (AppBar oranye + logo & menu logout, judul hero "Kuliner Sampit", search bar real-time, filter chip kategori horizontal, kartu rekomendasi, daftar tempat makan vertikal, FAB `+`)
- `lib/screens/user/detail_tempat_screen.dart` → `DetailTempatScreen` (foto tempat, deskripsi tempat makan, kartu rincian 3 elemen rating: Rasa Makanan, Servis, Rasio Harga, peta `flutter_map` dengan pin marker Sampit, daftar ulasan dengan foto dan rincian bintang, modal bottom sheet rating 3 elemen + upload foto ulasan)
- `lib/screens/user/add_tempat_screen.dart` → `AddTempatScreen` (peta interaktif geser/tap pin koordinat Sampit yang otomatis mengisi alamat jalan via reverse geocoding, form nama, deskripsi tempat makan, dropdown kategori, jam operasional, picker foto galeri / dummy otomatis)

### Screens — Admin (`UCF00` & `UCG00`)
- `lib/screens/admin/admin_main_screen.dart` → `AdminMainScreen` (Responsif: Sidebar `NavigationRail` saat diakses pada tablet landscape >= 720px, dan `BottomNavigationBar` pada mobile portrait)
- `lib/screens/admin/tabs/admin_statistik_tab.dart` → `AdminStatistikTab` (4 kartu metrik 2x2, banner Perlu Tindakan dengan tombol pintas, grafik batang aktivitas mingguan Sen-Min, riwayat aktivitas terbaru)
- `lib/screens/admin/tabs/admin_verifikasi_tab.dart` → `AdminVerifikasiTab` (daftar usulan status 'menunggu', dialog detail foto & peta pin lokasi, tombol Setujui & Tolak yang berfungsi nyata)
- `lib/screens/admin/tabs/admin_kelola_data_tab.dart` → `AdminKelolaDataTab` (3 sub-tab: Edit/Hapus Tempat Makan termasuk deskripsi, Daftar Pengguna Terdaftar, dan Moderasi Hapus Ulasan Spam dengan rekalkulasi rating otomatis dan pratinjau foto ulasan)
