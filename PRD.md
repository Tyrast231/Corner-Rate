# PRD: CornerRate — Aplikasi Mobile Rating Kuliner Sampit (Local-First Prototype)

## 1. Ringkasan & Tujuan Produk
- **Nama Aplikasi:** CornerRate
- **Platform Target:** Aplikasi Mobile Lintas Platform (**Android HP Fisik** & **Localhost Web Browser / Chrome**) dibangun dari nol menggunakan **Flutter (Dart)**.
- **Arsitektur Sistem:** **Single App (Satu Basis Kode)** untuk dua peran (**Pengguna** dan **Admin**). Tidak ada aplikasi web terpisah untuk Admin; tampilan diarahkan otomatis berdasarkan `peran` akun saat login.
- **Mode Backend:** **100% Local-First Prototype (Tanpa API Key Eksternal)**. Seluruh data akun, tempat makan, ulasan, foto, dan log aktivitas disimpan secara lokal di perangkat/browser menggunakan `shared_preferences` (JSON persistence) yang kompatibel penuh di Android maupun Web Browser.

## 2. Batasan Ruang Lingkup (Strict Scope Lock — Sesuai SKPL)
- **HANYA mengimplementasikan 7 Use Case (`UCA00`–`UCG00`).**
- **DILARANG KERAS MENAMBAHKAN (OUT OF SCOPE):**
  - Fitur simpan tempat makan favorit (*Favorite* / *Bookmark*).
  - Filter atau pengurutan jarak terdekat berbasis sensor GPS perangkat (*Geolocator* / *Nearby*).
  - Fitur pembayaran, pemesanan makanan (*delivery*), keranjang belanja, kasir, atau inventori.
  - Koneksi Firebase, Google Maps API berbayar, atau ImgBB API eksternal.

## 3. Tech Stack & Paket Flutter (Zero API Key, Android + Web Compatible)
- **SDK:** Flutter (Material 3)
- **State Management:** `provider` (`ChangeNotifier`) — ringan, mudah dipahami, tanpa `build_runner`.
- **Penyimpanan Lokal (Database & Session):** `shared_preferences` (menyimpan serialisasi JSON `users`, `tempat_makan`, `ulasan`, `aktivitas`, dan `current_user_id` agar persisten saat aplikasi/browser di-refresh).
- **Peta Interaktif Gratis (Tanpa API Key):** `flutter_map` + `latlong2` dengan tile gratis OpenStreetMap (`https://tile.openstreetmap.org/{z}/{x}/{y}.png`).
  - Default pusat peta: **Kota Sampit** (`LatLng(-2.5312, 112.9496)`).
  - Pada form Tambah Tempat Makan (`UCE00`): pengguna menggeser pin/peta secara interaktif untuk menentukan koordinat `latitude` dan `longitude`.
  - Pada halaman Detail (`UCC00`): menampilkan pin lokasi tempat makan, dengan *fallback* teks alamat jika koneksi tile peta terputus.
- **Picker & Penyimpanan Foto Lokal:** `image_picker` (mendukung galeri Android & file picker Web Browser). Gambar dikompresi/di-resize dan disimpan sebagai string Base64 (`foto_base64`) atau path aset bawaan (`asset:...`) agar tampil mulus di HP fisik maupun localhost browser.

## 4. Desain Visual & Palet Warna (Mengacu Screenshot Referensi)
- **Palet Warna Utama (Brand CornerRate):**
  - `primaryOrange`: `#F58220` (AppBar, tombol utama, aksen judul, FAB)
  - `accentYellow`: `#FFD54F` (Lengkungan senyum pada logo Corner Rate)
  - `softOrangeBg`: `#FFF3E8` (Latar kartu sorotan / banner tindakan Admin)
  - `charcoalText`: `#222222` (Judul tempat makan & teks utama)
  - `mutedGreyText`: `#757575` (Alamat, kategori, subteks)
  - `dividerGrey`: `#EEEEEE` (Garis pemisah daftar)
  - `backgroundWhite`: `#FFFFFF` / `#FAFAFA`
- **Antarmuka Pengguna (`UserHomeScreen`):**
  - **AppBar Oranye (`#F58220`):** Logo teks putih tebal **"Corner Rate"** dengan lengkungan senyum kuning di bawah kata *"Rate"* di kiri, serta menu titik tiga (`⋮`) di kanan (berisi info profil & tombol Keluar/Logout).
  - **Header Hero:** Teks tengah tebal **"Kuliner Sampit"** (*"Kuliner"* warna `#222222`, *"Sampit"* warna `#F58220`).
  - **Search Bar:** Kotak input putih membulat (`radius: 8`), border abu-abu tipis, placeholder `"Cari Tempat Makan"`.
  - **Filter Kategori & Rekomendasi:** Chip kategori horizontal (*Semua*, *Mie & Bakso*, *Nasi & Lauk*, *Kafe & Kopi*, *Camilan & Dessert*, *Lainnya*) serta kartu ringkas **Rekomendasi Tempat Makan** (diurutkan berdasarkan `rating_rata_rata` tertinggi & `jumlah_ulasan` terbanyak).
  - **Daftar Tempat Makan (Vertical List):** Setiap baris dipisah garis tipis, berisi:
    - Kiri: Thumbnail foto kotak (`72x72`, `radius: 8`).
    - Tengah: Nama tempat makan tebal + alamat singkat di bawahnya.
    - Kanan: Deretan 5 ikon bintang rating + teks **"Ratings"** di bawahnya.
  - **FAB (`+`):** Tombol persegi membulat oranye (`#F58220`, `radius: 14`) di kanan bawah dengan ikon `+` hitam/gelap untuk membuka form Tambah Tempat Makan (`UCE00`).
- **Antarmuka Admin (`AdminMainScreen` — Tema Oranye Senada):**
  - **AppBar Oranye (`#F58220`):** Logo **"Corner Rate"** + lencana pil putih/oranye muda **"Mode Admin"** di pojok kanan atas.
  - **Bottom Navigation Bar (4 Tab):** `Statistik`, `Kelola Data`, `Verifikasi`, `Keluar`.
  - **Tab Statistik:**
    - 4 Kartu Ringkasan (2x2 grid) dengan aksen oranye: **Pengguna**, **Tempat Makan**, **Ulasan**, **Menunggu Verifikasi**.
    - Grafik batang **Aktivitas 7 Hari Terakhir** (Sen–Min) berwarna oranye (`#F58220`) menghitung gabungan aktivitas harian (pendaftaran, usulan tempat baru, dan ulasan).
    - Kotak **Perlu Tindakan** (`#FFF3E8` dengan border oranye lembut) menampilkan jumlah tempat menunggu verifikasi + tombol oranye **"Tinjau Sekarang"** (pindah ke tab Verifikasi).
    - Daftar **Aktivitas Terbaru** secara kronologis.

## 5. Skema Data Lokal & Seed Data Awal
1. **`UserModel` (`TB01_users`):** `uid`, `nama`, `email`, `password`, `peran` (`'pengguna'` | `'admin'`), `tanggal_daftar`.
   - **Akun Bawaan (Seed):**
     - Admin: `admin@cornerrate.id` / `admin123` (`peran: 'admin'`, `nama: 'Admin CornerRate'`)
     - Pengguna Contoh: `user@cornerrate.id` / `user123` (`peran: 'pengguna'`, `nama: 'Syahtria Akbaruari'`)
2. **`TempatMakanModel` (`TB02_tempat_makan`):** `id`, `nama`, `alamat`, `kategori`, `jam_operasional`, `latitude`, `longitude`, `foto_url` (mendukung URL/Asset/Base64), `status` (`'menunggu'` | `'disetujui'` | `'ditolak'`), `pengusul_uid`, `rating_rata_rata`, `jumlah_ulasan`, `created_at`.
   - **Seed Data Kuliner Sampit (Minimal 6 tempat berstatus `'disetujui'` + 1 `'menunggu'`):**
     1. *YouNeed* — Jl. H.M. Arsyad, Samping Doremi (Kategori: *Mie & Bakso*, status: `'disetujui'`)
     2. *Macaron Ku* — Batu Pirus (Kategori: *Camilan & Dessert*, status: `'disetujui'`)
     3. *Pecel Lele Bu Wijo* — Baamang Tengah 1 (Kategori: *Nasi & Lauk*, status: `'disetujui'`)
     4. *Bubur Ayam Lydia* — Taman Kota Sampit (Kategori: *Nasi & Lauk*, status: `'disetujui'`)
     5. *Nanas Maduku* — Depan STIE Sampit (Kategori: *Camilan & Dessert*, status: `'disetujui'`)
     6. *Kopi & Roti Corner* — Jl. Kapten Mulyono No. 21 (Kategori: *Kafe & Kopi*, status: `'disetujui'`)
     7. *Warung Ikan Bakar Mentaya* — Jl. Iskandar, Sampit (Kategori: *Nasi & Lauk*, status: `'menunggu'` — untuk langsung menguji fitur Verifikasi Admin).
3. **`UlasanModel` (`TB03_ulasan`):** `id`, `tempat_id`, `uid`, `nama_pengguna`, `rating` (`1..5`), `teks` (opsional), `tanggal`.
4. **`AktivitasModel`:** `id`, `deskripsi`, `tanggal`.

## 6. Spesifikasi 7 Use Case (`UCA00`–`UCG00`)
- **`UCA00` Login & Register:** Validasi input, cek akun lokal. Register membuat akun `peran: 'pengguna'`. Admin hanya bisa login (tidak ada opsi register Admin).
- **`UCB00` Mencari Tempat Makan & Rekomendasi:** Filter real-time berdasarkan teks (`nama`, `kategori`, `alamat`) dan chip kategori. Hanya menampilkan `status == 'disetujui'`. Rekomendasi diurutkan dari `rating_rata_rata` tertinggi lalu `jumlah_ulasan` terbanyak.
- **`UCC00` Melihat Detail Tempat Makan:** Menampilkan detail lengkap, peta `flutter_map` pin koordinat tempat makan (dengan fallback teks alamat jika tile offline/gagal), daftar ulasan menampilkan `nama_pengguna`, bintang, komentar, dan tanggal, serta tombol **Beri Rating dan Ulasan**.
- **`UCD00` Memberi Rating dan Ulasan (`<<extend>>` Detail):** Rating bintang `1..5` wajib, teks ulasan opsional. Validasi ketat: **1 `uid` hanya boleh memberi 1 ulasan per `tempat_id`**. Menyimpan ulasan langsung menghitung ulang `rating_rata_rata` dan `jumlah_ulasan` pada `TempatMakanModel` serta mencatat log aktivitas.
- **`UCE00` Menambahkan Tempat Makan Baru:** Form `nama`, `alamat`, `kategori`, `jam_operasional`, pemilih foto lokal (`image_picker`), dan **peta interaktif geser pin (`flutter_map`)** untuk mengambil `latitude` & `longitude`. Disimpan dengan `status = 'menunggu'` dan menampilkan dialog/snackbar konfirmasi menunggu verifikasi Admin.
- **`UCF00` Mengelola Data dan Memverifikasi Tempat Makan (Admin):**
  - *Verifikasi:* Melihat detail tempat berstatus `'menunggu'` (termasuk foto & pin peta), lalu klik **Setujui** (`'disetujui'`) atau **Tolak** (`'ditolak'`).
  - *Kelola Data:* Mengubah data tempat makan (nama, alamat, kategori, jam operasional), menghapus tempat makan duplikat/tidak valid, melihat daftar pengguna terdaftar, serta menghapus ulasan spam/palsu (otomatis menghitung ulang rating rata-rata tempat makan terkait).
- **`UCG00` Memantau Statistik dan Aktivitas Sistem (Admin):** Menampilkan 4 angka metrik langsung dari state lokal, grafik batang 7 hari terakhir, banner tindakan, dan log aktivitas terbaru.
