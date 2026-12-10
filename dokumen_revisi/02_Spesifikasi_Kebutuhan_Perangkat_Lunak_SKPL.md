# SPESIFIKASI KEBUTUHAN PERANGKAT LUNAK (SKPL)
## CornerRate — Aplikasi Rating Kuliner Sampit
**Nomor Dokumen:** SKPL-FNC01-CR-2026  
**Revisi:** Draf Final 1.0  
**Tanggal:** November 2026

---

### Tim Penyusun:
| Nama Mahasiswa | NIM | Program Studi |
| :--- | :---: | :---: |
| **Syahtria Akbaruari** | 2457201002388 | Sistem Informasi |
| **Citra Mutia** | 2457201002359 | Sistem Informasi |
| **Marsa Amalia Putri** | 2457201002389 | Sistem Informasi |

**Fakultas Ilmu Komputer — Universitas Darwan Ali (UNDA) Sampit**  
*Copyright © 2026 Jurusan Sistem Informasi UNDA*

---

## Maklumat Versi Dokumen
| Versi Dokumen | Tanggal | Alasan Perubahan | Versi Perangkat Lunak |
| :---: | :---: | :--- | :---: |
| Draf 0.1 | 08/10/2026 | Inisialisasi Kebutuhan dan Ruang Lingkup Sistem | 0.1 |
| Draf 1.0 | 23/11/2026 | Sinkronisasi penuh 7 use case utama (UCA00–UCG00), penghapusan istilah tidak relevan (favorite/GPS/e-commerce), pembaruan sistem rating 3 elemen dan arsitektur responsif single app. | 1.0 |

---

## DAFTAR ISI
1. [Pendahuluan](#1-pendahuluan)
   - 1.1 [Tujuan](#11-tujuan)
   - 1.2 [Ruang Lingkup Dokumen](#12-ruang-lingkup-dokumen)
   - 1.3 [Target Audience](#13-target-audience)
   - 1.4 [Definisi, Istilah, dan Singkatan](#14-definisi-istilah-dan-singkatan)
   - 1.5 [Sistem Penomoran](#15-sistem-penomoran)
   - 1.6 [Referensi](#16-referensi)
2. [Deskripsi Umum Perangkat Lunak](#2-deskripsi-umum-perangkat-lunak)
   - 2.1 [Identifikasi Produk](#21-identifikasi-produk)
   - 2.2 [Fitur Utama Produk](#22-fitur-utama-produk)
   - 2.3 [Karakteristik dan Hak Akses Pengguna](#23-karakteristik-dan-hak-akses-pengguna)
   - 2.4 [Lingkungan Operasi](#24-lingkungan-operasi)
   - 2.5 [Batasan Desain dan Implementasi](#25-batasan-desain-dan-implementasi)
3. [Kebutuhan Antarmuka Eksternal](#3-kebutuhan-antarmuka-eksternal)
   - 3.1 [Antarmuka Pengguna (UI Layout)](#31-antarmuka-pengguna)
   - 3.2 [Antarmuka Perangkat Keras](#32-antarmuka-perangkat-keras)
   - 3.3 [Antarmuka Perangkat Lunak](#33-antarmuka-perangkat-lunak)
   - 3.4 [Antarmuka Komunikasi](#34-antarmuka-komunikasi)
4. [Kebutuhan Fungsional (Functional Requirements)](#4-kebutuhan-fungsional)
   - 4.1 [Diagram Use Case](#41-diagram-use-case)
   - 4.2 [Tabel Klasifikasi Kebutuhan Use Case](#42-tabel-klasifikasi-kebutuhan-use-case)
   - 4.3 [Spesifikasi Narasi 7 Use Case (UCA00–UCG00)](#43-spesifikasi-narasi-7-use-case)
5. [Kebutuhan Non-Fungsional](#5-kebutuhan-non-fungsional)
   - 5.1 [Kebutuhan Kinerja (Performance)](#51-kebutuhan-kinerja)
   - 5.2 [Kebutuhan Keamanan (Security)](#52-kebutuhan-keamanan)
   - 5.3 [Kebutuhan Portabilitas & Responsivitas](#53-kebutuhan-portabilitas--responsivitas)
6. [Kebutuhan Basis Data Logis](#6-kebutuhan-basis-data-logis)

---

## 1. PENDAHULUAN

### 1.1 Tujuan
Tujuan pembuatan Spesifikasi Kebutuhan Perangkat Lunak (SKPL) ini adalah memberikan spesifikasi formal mengenai kebutuhan fungsional dan non-fungsional aplikasi **CornerRate**, yaitu aplikasi mobile direktori dan rating kuliner Kota Sampit. Dokumen ini menjadi pedoman baku bagi pengembang, penguji sistem, serta pemangku kepentingan (Dinas Pariwisata dan Kebudayaan Kotawaringin Timur serta Asosiasi Pengusaha Kuliner Sampit) dalam memastikan sistem yang dibangun tepat guna, objektif, dan sesuai dengan batasan ruang lingkup yang disepakati.

### 1.2 Ruang Lingkup Dokumen
Cakupan aplikasi dibatasi pada informasi tempat makan di wilayah Kota Sampit yang diwujudkan secara ketat ke dalam **tujuh kebutuhan fungsional utama (`UCA00`–`UCG00`)**, yaitu:
1. Registrasi dan Login akun (Autentikasi).
2. Pencarian tempat makan real-time dan rekomendasi otomatis.
3. Menampilkan detail tempat makan, deskripsi, rincian rating, ulasan, dan peta interaktif.
4. Memberi rating 3 elemen (Rasa Makanan, Pelayanan/Servis, Rasio Harga), ulasan, dan lampiran foto (relasi `«extend»`).
5. Menambahkan/mengusulkan tempat makan baru beserta penentuan titik koordinat peta Sampit yang otomatis mendeteksi alamat jalan.
6. Verifikasi usulan tempat makan baru, pengelolaan data kuliner, dan moderasi ulasan oleh Admin.
7. Pemantauan statistik sistem, grafik aktivitas mingguan, dan riwayat log oleh Admin.

Aplikasi dirancang menggunakan **arsitektur aplikasi tunggal (single app architecture)** untuk peran Pengguna dan peran Admin tanpa memerlukan portal web terpisah.

### 1.3 Target Audience
1. **Dinas Pariwisata dan Kebudayaan Kotawaringin Timur** (Sponsor Proyek & Kebijakan).
2. **Asosiasi Pengusaha Kuliner Sampit** (Mitra Komunitas dan Penyedia Data Awal).
3. **Masyarakat Umum, Pendatang, dan Wisatawan** (Pengguna Akhir).
4. **Tim Pengembang dan Penguji Perangkat Lunak** (Fakultas Ilmu Komputer UNDA).

### 1.4 Definisi, Istilah, dan Singkatan
- **Aktor:** Entitas manusia atau sistem eksternal yang berinteraksi langsung dengan sistem.
- **Local-First Architecture:** Pendekatan arsitektur perangkat lunak yang memprioritaskan penyimpanan dan pemrosesan data lokal di perangkat sehingga aplikasi tetap berjalan cepat dan stabil.
- **Reverse Geocoding:** Proses komputasi mengubah koordinat geografis (latitude dan longitude) menjadi alamat nama jalan dan wilayah yang dapat dibaca manusia.
- **SKPL / SRS:** Spesifikasi Kebutuhan Perangkat Lunak (*Software Requirements Specification*).
- **Single App:** Konsep di mana antarmuka pengguna biasa dan antarmuka administrator terintegrasi dalam satu paket aplikasi, dibedakan secara otomatis berdasarkan hak akses akun.

### 1.5 Sistem Penomoran
- **Tabel Basis Data:** `TBXX` (Contoh: `TB01_users`, `TB02_tempat_makan`, `TB03_ulasan`).
- **Kebutuhan Fungsional / Use Case:** `UCX00` (Contoh: `UCA00`, `UCB00`, dst.).
- **Kebutuhan Non-Fungsional:** `NFR-XX` (Contoh: `NFR-01`, `NFR-02`, dst.).

### 1.6 Referensi
1. IEEE Std. 830-1998, *IEEE Recommended Practice for Software Requirements Specifications*.
2. Dokumen System Request & Feasibility Analysis CornerRate, UNDA Sampit, 2026.

---

## 2. DESKRIPSI UMUM PERANGKAT LUNAK

### 2.1 Identifikasi Produk
- **Nama Produk:** CornerRate
- **Jenis Produk:** Aplikasi Mobile & Web Direktori Rating Kuliner
- **Platform Sasaran:** Android (Smartphone/Tablet) dan Web Browser (Google Chrome)
- **Bahasa & Framework:** Dart / Flutter 3 (Material 3)

### 2.2 Fitur Utama Produk
1. **Untuk Pengguna (User):**
   - Melakukan pendaftaran akun baru (*Register*) dan masuk (*Login*).
   - Mencari tempat kuliner berdasarkan nama, kategori makanan, atau alamat jalan secara langsung.
   - Melihat rekomendasi tempat kuliner dengan rating tertinggi dan ulasan terbanyak di beranda.
   - Melihat informasi detail tempat makan, jam operasional, deskripsi, titik pin peta interaktif, dan rincian nilai rasa, servis, dan harga.
   - Memberikan rating 3 kriteria (1–5 bintang) beserta ulasan dan foto makanan (dibatasi 1 ulasan per akun per tempat).
   - Mengusulkan tempat makan baru lengkap dengan foto dan penempatan titik pin peta Sampit yang otomatis mengonversi alamat jalan.

2. **Untuk Administrator (Admin):**
   - Masuk menggunakan akun admin bawaan sistem pada aplikasi yang sama (tanpa web terpisah).
   - Memverifikasi usulan tempat makan berstatus 'menunggu' (dapat menyetujui atau menolak setelah memeriksa data dan peta).
   - Mengelola dan mengedit data tempat makan yang ada (nama, deskripsi, alamat, jam, kategori).
   - Memantau daftar akun pengguna yang terdaftar di dalam sistem.
   - Memoderasi dan menghapus ulasan palsu, spam, atau kata-kata tidak pantas dengan rekalkulasi rating otomatis.
   - Memantau ringkasan statistik (4 kartu metrik), grafik aktivitas mingguan (Senin–Minggu), dan log audit sistem.

### 2.3 Karakteristik dan Hak Akses Pengguna
| Peran Pengguna | Deskripsi Peran | Hak Akses Utama |
| :--- | :--- | :--- |
| **Pengguna (User)** | Warga lokal, pendatang, atau wisatawan yang mencari informasi kuliner. | Login, Register, Cari Tempat, Lihat Rekomendasi, Buka Detail & Peta, Beri Rating & Ulasan, Usulkan Tempat Kuliner. |
| **Admin** | Pengelola sistem yang ditunjuk oleh dinas atau asosiasi. | Login Admin, Verifikasi Usulan Baru, Kelola Data Tempat Makan, Pantau Pengguna, Moderasi Ulasan, Pantau Statistik & Grafik Aktivitas. |

### 2.4 Lingkungan Operasi
- **Perangkat Klien:** Smartphone Android (Android 8.0 Oreo ke atas), Tablet Android, Komputer/Laptop dengan Web Browser modern (Google Chrome, Mozilla Firefox, Microsoft Edge, Safari).
- **Konektivitas Jaringan:** Terhubung ke jaringan internet (didukung caching data lokal untuk keandalan koneksi).

### 2.5 Batasan Desain dan Implementasi
- Sistem difokuskan murni pada direktori informasi dan ulasan kuliner.
- **Tidak mencakup:** Fitur pemesanan makanan (*food delivery checkout*), sistem kasir (*point of sales*), integrasi payment gateway perbankan, sistem bookmark/favorite, dan pelacak GPS jarak terdekat.

---

## 3. KEBUTUHAN ANTARMUKA EKSTERNAL

### 3.1 Antarmuka Pengguna
- **Identitas Visual:** Mengusung warna utama *Brand CornerRate* berupa oranye cerah (`#F58220`), aksen lengkungan senyum kuning (`#FFD54F`), latar lembut (`#FFF3E8`), dan teks arang (`#222222`).
- **Antarmuka Pengguna:** Dilengkapi AppBar oranye dengan logo "Corner Rate", header hero "Kuliner Sampit", search bar membulat, filter chip horizontal 6 kategori (*Semua, Mie & Bakso, Nasi & Lauk, Kafe & Kopi, Camilan & Dessert, Lainnya*), kartu rekomendasi, daftar kuliner vertikal, dan FAB `+` oranye.
- **Antarmuka Admin (Responsif):**
  - Pada layar smartphone: Menggunakan *Bottom Navigation Bar* 4 tab (*Statistik, Kelola Data, Verifikasi, Keluar*).
  - Pada layar tablet landscape / layar lebar (lebar ≥ 720px): Navigasi berpindah secara otomatis menjadi bilah samping kiri (*NavigationRail Sidebar*) sehingga tampilan tetap rapi, proporsional, dan mudah dikelola.

### 3.2 Antarmuka Perangkat Lunak & Layanan Peta
- Menggunakan widget peta interaktif OpenStreetMap (`flutter_map` dan `latlong2`) yang bebas biaya lisensi dengan default koordinat pusat Kota Sampit (`LatLng(-2.5312, 112.9496)`).
- Menggunakan reverse geocoding untuk pengisian otomatis nama jalan dari koordinat pin peta.

---

## 4. KEBUTUHAN FUNGSIONAL

### 4.1 Diagram Use Case
Sistem CornerRate memodelkan seluruh interaksi sistem ke dalam Use Case Diagram berikut:

```
+-----------------------------------------------------------------------------------+
|                                 SISTEM CORNERRATE                                 |
|                                                                                   |
|      +---------------------------------------------------------------------+      |
|      |                        UCA00: Login dan Register                    |      |
|      +---------------------------------------------------------------------+      |
|               ^                    ^                      ^             ^         |
|               | «include»          | «include»            | «include»   | «include|
|               |                    |                      |             |         |
|      +-----------------+  +------------------+  +-------------+  +---------------+|
|      | UCB00: Mencari  |  | UCC00: Melihat   |  |UCE00: Tambah|  |UCF00: Kelola  ||
|      |  Tempat Makan   |  |  Detail Tempat   |  |Tempat Makan |  |Data & Verif.  ||
|      +-----------------+  +------------------+  +-------------+  +---------------+|
|                                    ^                                     ^        |
|                                    | «extend»                            |        |
|                           +------------------+                   +---------------+|
|                           |  UCD00: Memberi  |                   |UCG00: Pantau  ||
|                           |  Rating & Ulasan |                   |   Statistik   ||
|                           +------------------+                   +---------------+|
|                                                                                   |
+-----------------------------------------------------------------------------------+
       ^                                                                   ^
       |                                                                   |
   (Pengguna)                                                           (Admin)
```

### 4.2 Tabel Klasifikasi Kebutuhan Use Case
| ID Use Case | Nama Use Case | Kategori | Tingkat Kepentingan | Aktor Utama |
| :---: | :--- | :---: | :---: | :---: |
| **UCA00** | Login dan Register Akun | Routine / Security | Primary | Pengguna, Admin |
| **UCB00** | Mencari Tempat Makan & Rekomendasi | Core Business | Primary | Pengguna |
| **UCC00** | Melihat Detail Tempat Makan & Peta | Core Business | Primary | Pengguna |
| **UCD00** | Memberi Rating 3 Kriteria dan Ulasan | Core Business (`«extend»`) | Primary | Pengguna |
| **UCE00** | Menambahkan Tempat Makan Baru | Core Business | Primary | Pengguna |
| **UCF00** | Mengelola Data dan Memverifikasi Tempat | Administrative | Primary | Admin |
| **UCG00** | Memantau Statistik dan Aktivitas Sistem | Administrative | Secondary | Admin |

### 4.3 Spesifikasi Narasi 7 Use Case

#### 1. UCA00 — Login dan Register
- **Aktor:** Pengguna, Admin.
- **Kondisi Awal:** Aplikasi terbuka pada halaman Login.
- **Skenario Normal:**
  1. Pengguna memasukkan email dan kata sandi, lalu menekan tombol Masuk.
  2. Sistem memvalidasi kredensial pengguna.
  3. Sistem memeriksa peran (*role*) akun:
     - Jika peran `'pengguna'`, sistem mengarahkan ke Beranda Pengguna (`UserHomeScreen`).
     - Jika peran `'admin'`, sistem mengarahkan ke Halaman Utama Admin (`AdminMainScreen`).
- **Skenario Alternatif (Registrasi):**
  1. Pengguna memilih tautan "Daftar".
  2. Pengguna mengisi nama lengkap, email, kata sandi, dan konfirmasi kata sandi.
  3. Sistem memvalidasi format data dan memastikan email belum terdaftar sebelumnya.
  4. Sistem membuat akun baru dengan peran `'pengguna'` dan otomatis masuk ke beranda.

#### 2. UCB00 — Mencari Tempat Makan & Rekomendasi
- **Aktor:** Pengguna (terautentikasi).
- **Kondisi Awal:** Pengguna berada di halaman utama beranda.
- **Skenario Normal:**
  1. Sistem menampilkan bilah pencarian, filter kategori horizontal, dan kartu rekomendasi terpopuler (rating dan jumlah ulasan tertinggi).
  2. Pengguna mengetikkan kata kunci (nama, kategori, alamat, atau deskripsi) atau memilih chip kategori makanan.
  3. Sistem memfilter daftar tempat makan berstatus `'disetujui'` secara instan (*real-time*).
  4. Sistem menampilkan daftar tempat makan lengkap dengan foto, nama, alamat, dan bintang rating rata-rata.

#### 3. UCC00 — Melihat Detail Tempat Makan
- **Aktor:** Pengguna (terautentikasi).
- **Kondisi Awal:** Pengguna memilih salah satu kartu tempat makan dari beranda atau hasil pencarian.
- **Skenario Normal:**
  1. Pengguna menekan kartu tempat makan.
  2. Sistem menampilkan halaman detail berisi: foto header besar, nama tempat makan, kategori, alamat, jam operasional, dan bagian *"Tentang Tempat Ini"* (deskripsi).
  3. Sistem merender kartu rincian 3 elemen penilaian: nilai rata-rata Rasa Makanan, Pelayanan/Servis, dan Rasio Harga beserta progress bar visual.
  4. Sistem menampilkan peta interaktif dengan pin marker koordinat tempat kuliner di Kota Sampit.
  5. Sistem menampilkan daftar ulasan yang memuat nama pengulas, rincian rating 3 elemen, foto makanan yang diunggah, dan komentar ulasan.

#### 4. UCD00 — Memberi Rating dan Ulasan (`«extend»` UCC00)
- **Aktor:** Pengguna (terautentikasi).
- **Kondisi Awal:** Pengguna berada di halaman detail tempat makan dan belum pernah mengulas tempat tersebut.
- **Skenario Normal:**
  1. Pengguna menekan tombol "Beri Rating dan Ulasan".
  2. Sistem menampilkan formulir modal bottom sheet penilaian:
     - Rating bintang (1–5) untuk **Rasa Makanan**.
     - Rating bintang (1–5) untuk **Pelayanan & Servis**.
     - Rating bintang (1–5) untuk **Rasio Harga & Porsi**.
     - Tombol pemilihan foto makanan dari galeri (opsional).
     - Kolom teks komentar ulasan (opsional).
  3. Sistem menghitung proyeksi nilai rata-rata ulasan secara langsung di form.
  4. Pengguna menekan tombol "Kirim Ulasan Lengkap".
  5. Sistem memvalidasi data dan memastikan aturan **1 akun pengguna hanya dapat memberikan 1 ulasan per tempat makan**.
  6. Sistem menyimpan ulasan, otomatis menghitung ulang nilai rata-rata keseluruhan dan masing-masing elemen pada tempat makan terkait, mencatat log aktivitas sistem, dan menyegarkan tampilan detail.

#### 5. UCE00 — Menambahkan Tempat Makan Baru
- **Aktor:** Pengguna (terautentikasi).
- **Kondisi Awal:** Pengguna menekan tombol aksi melayang (*Floating Action Button* `+`) pada halaman beranda.
- **Skenario Normal:**
  1. Sistem menampilkan formulir penambahan tempat makan baru.
  2. Pengguna menggeser atau mengetuk titik lokasi pada peta interaktif Sampit.
  3. Sistem secara otomatis mendeteksi nama jalan dan wilayah (*reverse geocoding*) lalu mengisi kolom alamat.
  4. Pengguna mengisi nama tempat makan, deskripsi tempat makan, memilih kategori melalui dropdown, jam operasional, dan memilih foto dari galeri.
  5. Pengguna menekan tombol "Usulkan Tempat Makan".
  6. Sistem menyimpan data tempat kuliner dengan status awal `'menunggu'` (*pending*), mencatat log aktivitas, dan menampilkan dialog konfirmasi bahwa usulan sedang menunggu verifikasi Admin.

#### 6. UCF00 — Mengelola Data dan Memverifikasi Tempat Makan
- **Aktor:** Admin (terautentikasi).
- **Kondisi Awal:** Admin berada pada `AdminMainScreen`.
- **Skenario Normal (Verifikasi):**
  1. Admin membuka tab **Verifikasi** (menampilkan badge jumlah usulan yang menunggu).
  2. Admin memilih salah satu usulan untuk memeriksa kelengkapan data, deskripsi, foto, dan posisi titik koordinat peta.
  3. Admin memilih tindakan:
     - **Setujui:** Status berubah menjadi `'disetujui'`, dan tempat makan seketika muncul di pencarian publik pengguna.
     - **Tolak:** Status berubah menjadi `'ditolak'`.
- **Skenario Normal (Kelola Data):**
  1. Admin membuka tab **Kelola Data**:
     - *Sub-Tab Tempat Makan:* Admin dapat mencari tempat makan via search bar, mengedit informasi (nama, deskripsi, kategori, alamat, jam operasional), atau menghapus tempat makan duplikat/fiktif.
     - *Sub-Tab Pengguna:* Admin dapat memantau daftar akun pengguna yang terdaftar beserta email dan tanggal daftar melalui search bar.
     - *Sub-Tab Moderasi Ulasan:* Admin meninjau ulasan yang masuk (diurutkan dari yang paling baru di paling atas) dan dapat menghapus ulasan spam/palsu. Sistem otomatis menghitung ulang nilai rating tempat makan yang bersangkutan secara real-time.

#### 7. UCG00 — Memantau Statistik dan Aktivitas Sistem
- **Aktor:** Admin (terautentikasi).
- **Kondisi Awal:** Admin membuka tab **Statistik**.
- **Skenario Normal:**
  1. Sistem menampilkan 4 kartu metrik utama: Total Pengguna, Tempat Makan Aktif, Total Ulasan, dan Usulan Menunggu Verifikasi.
  2. Sistem menampilkan kotak peringatan *"Perlu Tindakan"* jika ada tempat makan yang menunggu verifikasi beserta tombol pintas ke tab Verifikasi.
  3. Sistem menampilkan diagram grafik batang oranye aktivitas 7 hari terakhir (Senin–Minggu) yang merefleksikan agregasi pendaftaran akun, usulan tempat, dan ulasan.
  4. Sistem menampilkan daftar riwayat aktivitas sistem terbaru secara kronologis.

---

## 5. KEBUTUHAN NON-FUNGSIONAL

| ID Kebutuhan | Parameter | Spesifikasi Teknis |
| :---: | :--- | :--- |
| **NFR-01** | **Waktu Respon (Performance)** | Pencarian tempat makan, pemfilteran chip, dan perpindahan navigasi antar layar berjalan secara instan (< 1 detik). |
| **NFR-02** | **Integritas Data (Data Integrity)** | Validasi ketat diterapkan pada seluruh form: email wajib valid, kata sandi minimal 6 karakter, rating 3 kriteria wajib diisi (1–5 bintang), dan 1 pengguna hanya boleh memberi 1 ulasan per tempat. |
| **NFR-03** | **Portabilitas & Drag-to-Scroll** | Aplikasi mendukung *drag-to-scroll* dengan mouse di browser Chrome/Desktop sehingga pengguna web dapat menggulir halaman layaknya layar sentuh HP atau tablet. |
| **NFR-04** | **Responsivitas Layar (Tablet Adaptability)** | Antarmuka Admin secara cerdas beralih dari Bottom Navigation Bar menjadi Sidebar NavigationRail saat dibuka pada tablet berorientasi landscape atau layar lebar (≥ 720px). |
| **NFR-05** | **Keandalan Offline (Offline Resilience)** | Data tempat makan, pengguna, dan ulasan disimpan secara persisten di penyimpanan lokal perangkat (*local-first*) sehingga tidak rentan terhadap kegagalan jaringan internet. |

---

## 6. KEBUTUHAN BASIS DATA LOGIS

Model data dirancang dalam 4 entitas terstruktur yang saling berelasi:

```
+---------------------+            +---------------------------+
|     TB01_users      |            |     TB02_tempat_makan     |
+---------------------+            +---------------------------+
| PK uid              |<----+      | PK id                     |<----+
|    nama             |     |      |    nama                   |     |
|    email            |     |      |    deskripsi              |     |
|    password         |     |      |    alamat                 |     |
|    peran            |     |      |    kategori               |     |
|    tanggal_daftar   |     |      |    jam_operasional        |     |
+---------------------+     |      |    latitude, longitude    |     |
                            |      |    foto_url               |     |
                            |      |    status                 |     |
                            |      | FK pengusul_uid ----------+     |
                            |      |    rating_rata_rata       |     |
                            |      |    rating_rasa_rata_rata  |     |
                            |      |    rating_servis_rata_rata|     |
                            |      |    rating_harga_rata_rata |     |
                            |      |    jumlah_ulasan          |     |
                            |      |    created_at             |     |
                            |      +---------------------------+     |
                            |                                        |
                            +--------------------+                   |
                                                 |                   |
                                    +------------+-------------+     |
                                    |        TB03_ulasan       |     |
                                    +--------------------------+     |
                                    | PK id                    |     |
                                    | FK tempat_id ------------+-----+
                                    | FK uid ------------------+
                                    |    nama_pengguna         |
                                    |    rating_rasa           |
                                    |    rating_servis         |
                                    |    rating_harga          |
                                    |    rating (rata-rata)    |
                                    |    teks                  |
                                    |    foto_url              |
                                    |    tanggal               |
                                    +--------------------------+

+---------------------+
|    TB04_aktivitas   |
+---------------------+
| PK id               |
|    deskripsi        |
|    tanggal          |
+---------------------+
```
