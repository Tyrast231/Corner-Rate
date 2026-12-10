# SYSTEM REQUEST & FEASIBILITY ANALYSIS
## Aplikasi Rating Kuliner Sampit: CornerRate

**Disusun oleh:**
- Syahtria Akbaruari | NIM: 2457201002388
- Citra Mutia | NIM: 2457201002359
- Marsa Amalia Putri | NIM: 2457201002389

**Program Studi Sistem Informasi**  
**Fakultas Ilmu Komputer Universitas Darwan Ali**  
*November 2026*

---

# BAGIAN I: SYSTEM REQUEST

| Elemen Proyek | Keterangan |
| :--- | :--- |
| **Nama Proyek** | CornerRate — Aplikasi Rating Kuliner Sampit |
| **Project Sponsor** | Dinas Pariwisata dan Kebudayaan Kabupaten Kotawaringin Timur, Asosiasi Pengusaha Kuliner Sampit |
| **Business Needs** | 1. Memperkenalkan dan mempromosikan tempat makan lokal Sampit kepada warga, pendatang, dan wisatawan.<br>2. Merekomendasikan tempat makan yang sedang tren, memiliki cita rasa unggul, dan pelayanan prima secara objektif dan tepercaya. |
| **Business Requirements** | **1. Pencarian & Rekomendasi Tempat Makan:** Pengguna dapat mencari tempat makan berdasarkan nama, kategori, atau lokasi. Halaman utama menampilkan rekomendasi tempat makan terpopuler berdasarkan kalkulasi rating tertinggi dan jumlah ulasan terbanyak.<br>**2. Melihat Detail Tempat Makan:** Pengguna dapat melihat profil lengkap tempat makan mencakup nama, deskripsi, alamat, jam operasional, foto, rating rata-rata, rincian kriteria penilaian, daftar ulasan, dan titik lokasi pada peta interaktif.<br>**3. Memberi Rating dan Ulasan (Extend):** Pengguna yang telah login dapat memberikan penilaian rating bintang (1–5) pada 3 elemen (Rasa Makanan, Pelayanan/Servis, Rasio Harga), menuliskan komentar ulasan, dan melampirkan foto makanan. Dibatasi 1 ulasan per akun per tempat makan guna mencegah spam.<br>**4. Menambahkan Tempat Makan Baru:** Pengguna yang telah login dapat mengusulkan tempat kuliner baru lengkap dengan nama, deskripsi, kategori, jam operasional, foto, dan penentuan titik koordinat peta Sampit yang otomatis mendeteksi alamat jalan. Usulan berstatus awal 'menunggu verifikasi'.<br>**5. Login dan Register:** Pengguna mendaftarkan akun baru melalui fitur Register untuk mendapatkan peran 'pengguna'. Akun Admin tidak disediakan melalui form registrasi umum, melainkan disediakan oleh pengembang dan login ke dalam aplikasi yang sama (Single App Architecture tanpa aplikasi web terpisah).<br>**6. Mengelola Data dan Memverifikasi Usulan (Admin):** Admin memverifikasi usulan tempat kuliner baru (Setujui/Tolak), mengelola dan memperbarui data tempat makan, mengelola data akun pengguna terdaftar, serta memoderasi/menghapus ulasan palsu atau spam.<br>**7. Memantau Statistik dan Aktivitas Sistem (Admin):** Admin dapat memantau 4 kartu metrik utama (Pengguna, Tempat Makan, Total Ulasan, Perlu Verifikasi), grafik batang aktivitas mingguan (Sen–Min), kotak peringatan perlu tindakan, serta riwayat log aktivitas sistem secara kronologis. |
| **Business Value** | **Intangible Value:**<br>• Memudahkan masyarakat dan wisatawan menemukan referensi kuliner terbaik di Sampit secara cepat dan akurat.<br>• Meningkatkan kepercayaan publik dan reputasi UMKM kuliner Sampit.<br>• Menjadi platform promosi digital resmi bagi ekosistem pariwisata daerah.<br><br>**Tangible Value:**<br>• Menghasilkan basis data preferensi konsumen lokal dan tren performa usaha kuliner terbaik di Sampit.<br>• Membuka potensi pendapatan melalui promosi berbayar / sorotan rekomendasi bagi pelaku usaha kuliner.<br>• Membuka peluang kemitraan strategis dengan layanan pesan antar makanan lokal di masa mendatang. |

---

# BAGIAN II: FEASIBILITY ANALYSIS (ANALISIS KELAYAKAN)

## 1. Pendahuluan
Feasibility Analysis adalah tahap evaluasi mendalam setelah System Request disusun. Tujuannya adalah menilai kelayakan pengembangan CornerRate ditinjau dari tiga dimensi utama: kelayakan teknis (*Technical Feasibility*), kelayakan ekonomi (*Economic Feasibility*), dan kelayakan organisasi (*Organizational Feasibility*). Hasil analisis ini menjadi dasar pertimbangan bagi pihak sponsor untuk melanjutkan implementasi perangkat lunak.

## 2. Kelayakan Teknis (Technical Feasibility)
Kelayakan teknis menilai ketersediaan teknologi, keahlian tim pengembang, dan infrastruktur pendukung untuk membangun CornerRate.

| Faktor Evaluasi | Penilaian Risiko | Penjelasan & Mitigasi |
| :--- | :---: | :--- |
| **Familiaritas Domain** | Risiko Rendah | Konsep direktori ulasan kuliner (seperti TripAdvisor, Google Maps, Zomato) sudah mapan dan mudah dipahami alur kerjanya oleh pengguna. |
| **Familiaritas Teknologi** | Risiko Rendah–Sedang | Framework Flutter lintas platform (Android & Web) telah teruji stabil. Integrasi peta digital OpenStreetMap (`flutter_map`) dan penyimpanan lokal/cloud terdokumentasi dengan baik. |
| **Ukuran & Kompleksitas Proyek** | Risiko Sedang | Terdiri dari 7 use case utama yang terstruktur. Fitur moderasi ulasan dan verifikasi usulan admin dikelola dalam satu basis kode (single codebase). |
| **Kompatibilitas Sistem** | Risiko Rendah | Berdiri sendiri (*greenfield application*), tidak bergantung pada sistem lama warisan (*legacy system*). |

**Faktor Spesifik Wilayah Sampit:**
Kualitas koneksi internet di beberapa titik wilayah Kotawaringin Timur dapat bervariasi. Solusi mitigasinya adalah menerapkan antarmuka yang ringan (*clean architecture*), kompresi foto lokal sebelum disimpan/diunggah, serta mekanisme *caching* data offline (*local-first architecture*) sehingga aplikasi tetap responsif saat jaringan lambat.

## 3. Kelayakan Ekonomi (Economic Feasibility)
Kelayakan ekonomi membandingkan proyeksi biaya pengembangan dan operasional dengan estimasi manfaat finansial dalam horizon waktu 3 tahun (tingkat diskonto 10%).

### A. Biaya Pengembangan (Tahun 0 — Sekali Bayar)
| Komponen Biaya | Estimasi Biaya (Rp) |
| :--- | :---: |
| Analisis dan Desain Sistem | Rp6.000.000 |
| Pengembangan Aplikasi (Mobile & Web Frontend/Backend) | Rp25.000.000 |
| Perancangan UI/UX & Aset Visual | Rp5.000.000 |
| Pengujian Fungsional & Kualitas (*Quality Assurance*) | Rp4.000.000 |
| Sosialisasi & Pelatihan Pelaku Usaha Kuliner | Rp5.000.000 |
| Deployment, Setup Cloud & Domain Publikasi | Rp1.000.000 |
| **Total Biaya Tahun 0** | **Rp46.000.000** |

### B. Biaya Operasional (Per Tahun)
| Komponen Operasional | Estimasi Biaya (Rp) |
| :--- | :---: |
| Server Hosting & Basis Data | Rp3.600.000 |
| Layanan Penyimpanan Media & Foto | Rp1.200.000 |
| Layanan Peta & API Tile | Rp1.200.000 |
| Pemeliharaan Sistem & Perbaikan Bug | Rp6.000.000 |
| Honor Moderator Data & Verifikasi Admin | Rp12.000.000 |
| Pemasaran & Edukasi Pengguna Baru | Rp6.000.000 |
| **Total Biaya Operasional / Tahun** | **Rp30.000.000** |

### C. Manfaat Berwujud (Tangible Benefits)
Manfaat berwujud bersumber dari biaya kemitraan promosi berbayar bagi pelaku usaha kuliner di Sampit (misal: badge rekomendasi atau penempatan prioritas) dengan tarif Rp150.000/bulan, serta komisi kemitraan layanan pesan antar lokal yang dimulai pada Tahun ke-2.

| Sumber Pendapatan | Tahun 1 (Rp) | Tahun 2 (Rp) | Tahun 3 (Rp) |
| :--- | :---: | :---: | :---: |
| Promosi Berbayar Pelaku Usaha | Rp36.000.000 | Rp72.000.000 | Rp108.000.000 |
| Kemitraan Pesan Antar Makanan | Rp0 | Rp12.000.000 | Rp24.000.000 |
| **Total Manfaat Finansial** | **Rp36.000.000** | **Rp84.000.000** | **Rp132.000.000** |

### D. Analisis Arus Kas & Indikator Kelayakan Finansial
| Indikator Finansial | Tahun 0 | Tahun 1 | Tahun 2 | Tahun 3 |
| :--- | :---: | :---: | :---: | :---: |
| Total Manfaat | Rp0 | Rp36.000.000 | Rp84.000.000 | Rp132.000.000 |
| Total Biaya | (Rp46.000.000) | (Rp30.000.000) | (Rp30.000.000) | (Rp30.000.000) |
| Arus Kas Bersih (*Net Cash Flow*) | (Rp46.000.000) | Rp6.000.000 | Rp54.000.000 | Rp102.000.000 |
| Arus Kas Kumulatif | (Rp46.000.000) | (Rp40.000.000) | Rp14.000.000 | Rp116.000.000 |
| Nilai Sekarang Bersih (PV pada 10%) | (Rp46.000.000) | Rp5.454.545 | Rp44.628.099 | Rp76.634.109 |

**Hasil Kalkulasi Finansial:**
- **Net Present Value (NPV):** Rp5.454.545 + Rp44.628.099 + Rp76.634.109 − Rp46.000.000 ≈ **Rp80.716.753** (NPV bernilai Positif > 0).
- **Return on Investment (ROI):** (Total Manfaat 3 Tahun − Total Biaya 3 Tahun) / Total Biaya = (Rp252.000.000 − Rp136.000.000) / Rp136.000.000 ≈ **85,29%**.
- **Break-Even Point (BEP):** Dicapai pada **Tahun ke-1 bulan ke-9 (sekitar 1,74 tahun)**.

**Kesimpulan Kelayakan Ekonomi:** Investasi pengembangan proyek CornerRate layak secara ekonomi dengan tingkat pengembalian yang sehat.

## 4. Kelayakan Organisasi (Organizational Feasibility)
Kelayakan organisasi mengukur sejauh mana sistem akan diterima, diadopsi, dan didukung oleh pemangku kepentingan.

### A. Analisis Pemangku Kepentingan (Stakeholder Analysis)
1. **Dinas Pariwisata dan Kebudayaan Kotim:** Berperan sebagai *project champion* dan sponsor utama yang berkepentingan memperkuat promosi potensi wisata daerah Sampit.
2. **Asosiasi Pengusaha Kuliner Sampit:** Mendukung keikutsertaan anggotanya agar memperoleh paparan digital yang lebih luas dan masukan evaluasi pelayanan secara terbuka.
3. **Pelaku Usaha Kuliner (Pedagang/Restoran):** Mendapatkan media promosi terpusat tanpa harus membangun aplikasi sendiri dari nol.
4. **Masyarakat & Wisatawan:** Memperoleh panduan referensi kuliner yang objektif, lengkap dengan informasi jalan, peta, dan ulasan terverifikasi.
5. **Pengelola Sistem / Admin:** Menjaga kebersihan data dari ulasan spam, ujaran kebencian, dan tempat makan fiktif.

### B. Faktor Penentu Keberhasilan Organisasi
- **Tata Kelola Moderasi:** Kebijakan verifikasi akun dan batasan 1 akun 1 ulasan melindungi pemilik usaha dari ulasan palsu atau persaingan tidak sehat.
- **Kemudahan Akses Single App:** Admin tidak perlu berpindah perangkat komputer; fungsi verifikasi dapat dilakukan langsung melalui ponsel atau tablet saat berada di lapangan.
- **Serah Terima Akun Admin:** Akun master Admin diserahkan kepada pihak pengelola resmi yang ditunjuk oleh sponsor setelah masa pengujian selesai.

## 5. Kesimpulan dan Rekomendasi Kelayakan
1. **Kelayakan Teknis:** **LAYAK** (Didukung teknologi Flutter modern, peta OpenStreetMap, dan arsitektur responsif).
2. **Kelayakan Ekonomi:** **LAYAK** (NPV Positif Rp80,7 juta, ROI 85%, BEP 1,74 tahun).
3. **Kelayakan Organisasi:** **LAYAK** (Kemitraan kuat antara instansi pemerintah daerah dan asosiasi pelaku usaha).

**Rekomendasi:** Proyek CornerRate disetujui untuk diimplementasikan secara penuh dengan mengunci ruang lingkup pada 7 Kebutuhan Fungsional Utama (`UCA00`–`UCG00`) sebagaimana dituangkan dalam dokumen SKPL.
