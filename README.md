# CornerRate — Aplikasi Rating Kuliner Sampit

**CornerRate** adalah aplikasi mobile & web direktori serta rating kuliner lokal Kota Sampit berbasis **Flutter (Dart)** dengan pendekatan **100% Local-First Prototype** (tanpa API key berbayar). Aplikasi ini menggunakan arsitektur **Single App** untuk dua peran sekaligus (**Pengguna** dan **Admin**).

---

## Fitur Utama (7 Use Case: `UCA00`–`UCG00`)

### Pengguna (`User`)
- **Autentikasi (`UCA00`):** Registrasi akun baru (`pengguna`) dan Login.
- **Pencarian & Rekomendasi (`UCB00`):** Pencarian real-time berdasarkan nama, kategori, alamat, atau deskripsi, filter chip kategori, serta daftar rekomendasi kuliner teratas.
- **Detail Tempat Makan (`UCC00`):** Menampilkan deskripsi, jam operasional, peta interaktif OpenStreetMap dengan pin lokasi, rincian rata-rata 3 elemen (*Rasa Makanan*, *Servis*, *Rasio Harga*), serta daftar ulasan.
- **Rating & Ulasan (`UCD00`):** Memberikan rating 3 elemen (1–5 bintang), komentar opsional, dan lampiran foto ulasan (dibatasi 1 ulasan per akun per tempat makan).
- **Usulkan Tempat Makan (`UCE00`):** Mengusulkan tempat makan baru dengan foto dan geser pin peta Sampit yang otomatis mendeteksi alamat jalan (*reverse geocoding*).

### Administrator (`Admin`)
- **Verifikasi & Kelola Data (`UCF00`):** Menyetujui/menolak usulan tempat makan berstatus `menunggu`, mengubah/menghapus data tempat makan, mencari data tempat/pengguna, serta moderasi ulasan.
- **Statistik & Aktivitas (`UCG00`):** Memantau ringkasan metrik sistem, grafik aktivitas 7 hari terakhir, banner tindakan, dan log aktivitas terbaru dengan tata letak responsif (mendukung mode HP maupun Tablet Landscape).

---

## Tech Stack
- **Framework:** Flutter (Material 3) & Dart (`^3.9.2`)
- **State Management:** `provider` (`ChangeNotifier`)
- **Penyimpanan Lokal:** `shared_preferences` (JSON persistence untuk `users`, `tempat_makan`, `ulasan`, `aktivitas`)
- **Peta & Geocoding:** `flutter_map`, `latlong2`, `http` (OpenStreetMap & Nominatim)
- **Media:** `image_picker` (penyimpanan gambar Base64 lokal)

---

## Akun Demo Bawaan (Seed Data)
- **Pengguna:** `user@cornerrate.id` / `user123`
- **Admin:** `admin@cornerrate.id` / `admin123`

---

## Cara Menjalankan Proyek

```bash
# 1. Unduh dependensi
flutter pub get

# 2. Jalankan analisis & pengujian
flutter analyze
flutter test

# 3. Jalankan aplikasi (Web Chrome / Android)
flutter run -d chrome
```

---

## Tim Penyusun
**Program Studi Sistem Informasi — Fakultas Ilmu Komputer, Universitas Darwan Ali (UNDA) Sampit**
- Syahtria Akbaruari (2457201002388)
- Citra Mutia (2457201002359)
- Marsa Amalia Putri (2457201002389)
