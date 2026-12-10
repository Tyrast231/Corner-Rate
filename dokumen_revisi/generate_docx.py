import docx
from docx.shared import Inches, Pt, RGBColor
from docx.enum.text import WD_ALIGN_PARAGRAPH
from docx.enum.table import WD_TABLE_ALIGNMENT
from docx.oxml import OxmlElement
from docx.oxml.ns import qn

def set_cell_background(cell, hex_color):
    tcPr = cell._element.get_or_add_tcPr()
    shd = OxmlElement('w:shd')
    shd.set(qn('w:val'), 'clear')
    shd.set(qn('w:color'), 'auto')
    shd.set(qn('w:fill'), hex_color)
    tcPr.append(shd)

def set_cell_margins(cell, top=100, bottom=100, left=150, right=150):
    tcPr = cell._element.get_or_add_tcPr()
    tcMar = OxmlElement('w:tcMar')
    for m, val in [('w:top', top), ('w:bottom', bottom), ('w:left', left), ('w:right', right)]:
        node = OxmlElement(m)
        node.set(qn('w:w'), str(val))
        node.set(qn('w:type'), 'dxa')
        tcMar.append(node)
    tcPr.append(tcMar)

def create_styled_table(doc, headers, data, col_widths=None):
    table = doc.add_table(rows=len(data) + 1, cols=len(headers))
    table.alignment = WD_TABLE_ALIGNMENT.CENTER
    table.autofit = False

    # Header Row
    hdr_cells = table.rows[0].cells
    for i, title in enumerate(headers):
        cell = hdr_cells[i]
        cell.text = title
        set_cell_background(cell, "F58220") # Primary Orange
        set_cell_margins(cell, top=120, bottom=120, left=150, right=150)
        p = cell.paragraphs[0]
        p.alignment = WD_ALIGN_PARAGRAPH.CENTER
        for run in p.runs:
            run.font.bold = True
            run.font.color.rgb = RGBColor(255, 255, 255)
            run.font.name = "Arial"
            run.font.size = Pt(10)

    # Data Rows
    for r_idx, row_data in enumerate(data):
        row_cells = table.rows[r_idx + 1].cells
        bg_color = "FFF8F2" if r_idx % 2 == 1 else "FFFFFF"
        for c_idx, val in enumerate(row_data):
            cell = row_cells[c_idx]
            cell.text = str(val)
            set_cell_background(cell, bg_color)
            set_cell_margins(cell, top=100, bottom=100, left=150, right=150)
            p = cell.paragraphs[0]
            for run in p.runs:
                run.font.name = "Arial"
                run.font.size = Pt(9.5)

    if col_widths:
        for row in table.rows:
            for i, w in enumerate(col_widths):
                row.cells[i].width = Inches(w)

    doc.add_paragraph() # Spacing
    return table

def add_heading_1(doc, text):
    h = doc.add_paragraph()
    h.paragraph_format.space_before = Pt(16)
    h.paragraph_format.space_after = Pt(6)
    run = h.add_run(text)
    run.font.bold = True
    run.font.size = Pt(16)
    run.font.color.rgb = RGBColor(245, 130, 32) # #F58220
    run.font.name = "Arial"
    return h

def add_heading_2(doc, text):
    h = doc.add_paragraph()
    h.paragraph_format.space_before = Pt(12)
    h.paragraph_format.space_after = Pt(4)
    run = h.add_run(text)
    run.font.bold = True
    run.font.size = Pt(13)
    run.font.color.rgb = RGBColor(50, 50, 50)
    run.font.name = "Arial"
    return h

def add_heading_3(doc, text):
    h = doc.add_paragraph()
    h.paragraph_format.space_before = Pt(8)
    h.paragraph_format.space_after = Pt(2)
    run = h.add_run(text)
    run.font.bold = True
    run.font.size = Pt(11)
    run.font.color.rgb = RGBColor(70, 70, 70)
    run.font.name = "Arial"
    return h

def add_body_p(doc, text, bold_prefix=None, italic=False):
    p = doc.add_paragraph()
    p.paragraph_format.space_after = Pt(4)
    p.paragraph_format.line_spacing = 1.15
    if bold_prefix:
        r_pre = p.add_run(bold_prefix)
        r_pre.font.bold = True
        r_pre.font.name = "Arial"
        r_pre.font.size = Pt(10)
    run = p.add_run(text)
    run.font.name = "Arial"
    run.font.size = Pt(10)
    run.font.italic = italic
    return p

# ==========================================
# GENERATE DOC 1: SYSTEM REQ & FEASIBILITY
# ==========================================
doc1 = docx.Document()
for s in doc1.sections:
    s.top_margin = Inches(1)
    s.bottom_margin = Inches(1)
    s.left_margin = Inches(1)
    s.right_margin = Inches(1)

# Judul Cover
p_title = doc1.add_paragraph()
p_title.alignment = WD_ALIGN_PARAGRAPH.CENTER
p_title.paragraph_format.space_before = Pt(36)
r_t = p_title.add_run("SYSTEM REQUEST & FEASIBILITY ANALYSIS\n")
r_t.font.bold = True
r_t.font.size = Pt(22)
r_t.font.color.rgb = RGBColor(245, 130, 32)
r_t.font.name = "Arial"

r_sub = p_title.add_run("CornerRate — Aplikasi Rating Kuliner Sampit\n")
r_sub.font.bold = True
r_sub.font.size = Pt(14)
r_sub.font.color.rgb = RGBColor(70, 70, 70)
r_sub.font.name = "Arial"

p_auth = doc1.add_paragraph()
p_auth.alignment = WD_ALIGN_PARAGRAPH.CENTER
p_auth.paragraph_format.space_before = Pt(24)
p_auth.paragraph_format.space_after = Pt(36)
p_auth.add_run("Disusun Oleh:\nSyahtria Akbaruari (2457201002388)\nCitra Mutia (2457201002359)\nMarsa Amalia Putri (2457201002389)\n\nProgram Studi Sistem Informasi\nFakultas Ilmu Komputer — Universitas Darwan Ali Sampit\n2026").font.name = "Arial"

doc1.add_page_break()

# Bagian I: System Request
add_heading_1(doc1, "BAGIAN I: SYSTEM REQUEST")

sys_req_data = [
    ["Nama Proyek", "CornerRate — Aplikasi Rating Kuliner Sampit"],
    ["Project Sponsor", "Dinas Pariwisata dan Kebudayaan Kotawaringin Timur, Asosiasi Pengusaha Kuliner Sampit"],
    ["Business Needs", "1. Memperkenalkan dan mempromosikan tempat makan lokal Sampit kepada warga, pendatang, dan wisatawan.\n2. Merekomendasikan tempat makan yang sedang tren, memiliki cita rasa unggul, dan pelayanan prima secara objektif dan tepercaya."],
    ["Business Requirements", "1. Pencarian & Rekomendasi Tempat Makan: Cari berdasarkan nama, kategori, atau alamat. Rekomendasi otomatis berdasarkan rating tertinggi & ulasan terbanyak.\n2. Melihat Detail Tempat Makan: Profil lengkap, deskripsi, alamat, jam buka, foto, rating 3 elemen, ulasan, dan peta interaktif.\n3. Memberi Rating dan Ulasan (Extend): Rating bintang 1–5 pada 3 kriteria (Rasa, Servis, Harga), teks komentar, dan foto ulasan (dibatasi 1 ulasan/user/tempat).\n4. Menambahkan Tempat Makan Baru: Usulkan tempat kuliner baru dengan penentuan titik pin peta Sampit yang otomatis mengisi alamat jalan. Status awal 'menunggu verifikasi'.\n5. Login dan Register: Autentikasi Pengguna & Admin dalam satu aplikasi (Single App Architecture tanpa portal web terpisah).\n6. Mengelola Data & Verifikasi Tempat Makan (Admin): Verifikasi usulan tempat (Setujui/Tolak), edit data tempat makan, pantau pengguna terdaftar, serta moderasi ulasan spam.\n7. Memantau Statistik & Aktivitas Sistem (Admin): 4 kartu metrik, grafik aktivitas mingguan 7 hari terakhir (Sen-Min), kotak peringatan perlu tindakan, dan log aktivitas sistem."],
    ["Business Value (Intangible)", "• Memudahkan masyarakat dan wisatawan menemukan referensi kuliner terbaik di Sampit secara cepat dan akurat.\n• Meningkatkan kepercayaan publik dan reputasi UMKM kuliner Sampit.\n• Menjadi platform promosi digital resmi bagi ekosistem pariwisata daerah."],
    ["Business Value (Tangible)", "• Menghasilkan basis data preferensi konsumen lokal dan tren performa usaha kuliner terbaik di Sampit.\n• Membuka potensi pendapatan melalui promosi berbayar / sorotan rekomendasi bagi pelaku usaha kuliner.\n• Membuka peluang kemitraan strategis dengan layanan pesan antar makanan lokal di masa mendatang."]
]

create_styled_table(doc1, ["Komponen", "Uraian Spesifikasi"], sys_req_data, col_widths=[2.0, 4.5])

# Bagian II: Feasibility Analysis
add_heading_1(doc1, "BAGIAN II: FEASIBILITY ANALYSIS (ANALISIS KELAYAKAN)")

add_heading_2(doc1, "1. Kelayakan Teknis (Technical Feasibility)")
tech_data = [
    ["Familiaritas Domain", "Risiko Rendah", "Konsep direktori ulasan kuliner (seperti TripAdvisor, Google Maps, Zomato) sudah umum dan terbukti efektif."],
    ["Familiaritas Teknologi", "Risiko Rendah–Sedang", "Framework Flutter lintas platform (Android & Web) telah stabil. Integrasi peta OpenStreetMap dan local-first storage terbukti handal."],
    ["Ukuran & Kompleksitas", "Risiko Sedang", "Terdiri dari 7 use case utama yang terstruktur, dikelola dalam satu basis kode aplikasi yang terintegrasi."],
    ["Kompatibilitas Sistem", "Risiko Rendah", "Sistem berdiri sendiri (greenfield) tanpa ketergantungan pada sistem lama warisan."]
]
create_styled_table(doc1, ["Faktor Evaluasi", "Penilaian Risiko", "Penjelasan & Mitigasi"], tech_data, col_widths=[1.8, 1.4, 3.3])

add_heading_2(doc1, "2. Kelayakan Ekonomi (Economic Feasibility)")
add_body_p(doc1, "Analisis ekonomi dilakukan dengan horizon waktu 3 tahun dan tingkat diskonto 10%.")

add_heading_3(doc1, "A. Biaya Pengembangan (Tahun 0 — Sekali Bayar)")
cost_dev = [
    ["Analisis dan Desain Sistem", "Rp6.000.000"],
    ["Pengembangan Aplikasi (Mobile & Web Frontend/Backend)", "Rp25.000.000"],
    ["Perancangan UI/UX & Aset Visual", "Rp5.000.000"],
    ["Pengujian Fungsional & Kualitas (Quality Assurance)", "Rp4.000.000"],
    ["Sosialisasi & Pelatihan Pelaku Usaha Kuliner", "Rp5.000.000"],
    ["Deployment, Setup Cloud & Domain Publikasi", "Rp1.000.000"],
    ["Total Biaya Tahun 0", "Rp46.000.000"]
]
create_styled_table(doc1, ["Komponen Biaya", "Estimasi Biaya"], cost_dev, col_widths=[4.5, 2.0])

add_heading_3(doc1, "B. Biaya Operasional (Per Tahun)")
cost_op = [
    ["Server Hosting & Basis Data", "Rp3.600.000"],
    ["Layanan Penyimpanan Media & Foto", "Rp1.200.000"],
    ["Layanan Peta & API Tile", "Rp1.200.000"],
    ["Pemeliharaan Sistem & Perbaikan Bug", "Rp6.000.000"],
    ["Honor Moderator Data & Verifikasi Admin", "Rp12.000.000"],
    ["Pemasaran & Edukasi Pengguna Baru", "Rp6.000.000"],
    ["Total Biaya Operasional / Tahun", "Rp30.000.000"]
]
create_styled_table(doc1, ["Komponen Operasional", "Estimasi Biaya / Tahun"], cost_op, col_widths=[4.5, 2.0])

add_heading_3(doc1, "C. Arus Kas & Indikator Finansial")
cash_data = [
    ["Total Manfaat", "Rp0", "Rp36.000.000", "Rp84.000.000", "Rp132.000.000"],
    ["Total Biaya", "(Rp46.000.000)", "(Rp30.000.000)", "(Rp30.000.000)", "(Rp30.000.000)"],
    ["Arus Kas Bersih (Net Cash Flow)", "(Rp46.000.000)", "Rp6.000.000", "Rp54.000.000", "Rp102.000.000"],
    ["Arus Kas Kumulatif", "(Rp46.000.000)", "(Rp40.000.000)", "Rp14.000.000", "Rp116.000.000"],
    ["Nilai Sekarang Bersih (PV pada 10%)", "(Rp46.000.000)", "Rp5.454.545", "Rp44.628.099", "Rp76.634.109"]
]
create_styled_table(doc1, ["Indikator Finansial", "Tahun 0", "Tahun 1", "Tahun 2", "Tahun 3"], cash_data, col_widths=[2.5, 1.0, 1.0, 1.0, 1.0])

add_body_p(doc1, "• Net Present Value (NPV): Rp80.716.753 (NPV Positif > 0)")
add_body_p(doc1, "• Return on Investment (ROI): 85,29%")
add_body_p(doc1, "• Break-Even Point (BEP): 1,74 tahun (sekitar 21 bulan)")

add_heading_2(doc1, "3. Kelayakan Organisasi (Organizational Feasibility)")
add_body_p(doc1, "Proyek ini didukung penuh oleh dua sponsor institusional utama: Dinas Pariwisata dan Kebudayaan Kotawaringin Timur dan Asosiasi Pengusaha Kuliner Sampit. Tata kelola moderasi ulasan (batasan 1 akun 1 ulasan) melindungi UMKM dari fitnah atau ulasan palsu, dan kepemilikan akun admin resmi diserahkan kepada pengelola sponsor.")

add_heading_2(doc1, "4. Kesimpulan & Rekomendasi")
add_body_p(doc1, "Proyek CornerRate dinyatakan LAYAK secara Teknis, Ekonomi, dan Organisasi, serta direkomendasikan untuk langsung diimplementasikan mengacu pada 7 Kebutuhan Fungsional SKPL.")

doc1.save(r"E:\Kuliah\PSRS\Antigravity\corner_rate\dokumen_revisi\01_System_Request_dan_Feasibility_Analysis.docx")
print("DOCX 1 Created!")

# ==========================================
# GENERATE DOC 2: SKPL
# ==========================================
doc2 = docx.Document()
for s in doc2.sections:
    s.top_margin = Inches(1)
    s.bottom_margin = Inches(1)
    s.left_margin = Inches(1)
    s.right_margin = Inches(1)

# Cover SKPL
p_title2 = doc2.add_paragraph()
p_title2.alignment = WD_ALIGN_PARAGRAPH.CENTER
p_title2.paragraph_format.space_before = Pt(36)
r_t2 = p_title2.add_run("SPESIFIKASI KEBUTUHAN PERANGKAT LUNAK (SKPL)\n")
r_t2.font.bold = True
r_t2.font.size = Pt(20)
r_t2.font.color.rgb = RGBColor(245, 130, 32)
r_t2.font.name = "Arial"

r_sub2 = p_title2.add_run("CornerRate — Aplikasi Rating Kuliner Sampit\nNomor Dokumen: SKPL-FNC01-CR-2026\n")
r_sub2.font.bold = True
r_sub2.font.size = Pt(13)
r_sub2.font.color.rgb = RGBColor(70, 70, 70)
r_sub2.font.name = "Arial"

p_auth2 = doc2.add_paragraph()
p_auth2.alignment = WD_ALIGN_PARAGRAPH.CENTER
p_auth2.paragraph_format.space_before = Pt(24)
p_auth2.paragraph_format.space_after = Pt(36)
p_auth2.add_run("Disusun Oleh:\nSyahtria Akbaruari (2457201002388)\nCitra Mutia (2457201002359)\nMarsa Amalia Putri (2457201002389)\n\nFakultas Ilmu Komputer — Universitas Darwan Ali (UNDA) Sampit\nNovember 2026").font.name = "Arial"

doc2.add_page_break()

# Bab 1: Pendahuluan
add_heading_1(doc2, "BAB 1: PENDAHULUAN")

add_heading_2(doc2, "1.1 Tujuan")
add_body_p(doc2, "Tujuan pembuatan Spesifikasi Kebutuhan Perangkat Lunak (SKPL) ini adalah memberikan spesifikasi formal mengenai kebutuhan fungsional dan non-fungsional aplikasi CornerRate, yaitu aplikasi direktori dan rating kuliner Kota Sampit. Dokumen ini menjadi pedoman baku bagi pengembang, penguji sistem, serta pemangku kepentingan (Dinas Pariwisata dan Kebudayaan Kotawaringin Timur serta Asosiasi Pengusaha Kuliner Sampit) dalam memastikan sistem yang dibangun tepat guna, objektif, dan sesuai dengan batasan ruang lingkup yang disepakati.")

add_heading_2(doc2, "1.2 Ruang Lingkup Dokumen")
add_body_p(doc2, "Cakupan aplikasi dibatasi pada informasi tempat makan di wilayah Kota Sampit yang diwujudkan secara ketat ke dalam tujuh kebutuhan fungsional utama (UCA00–UCG00), yaitu: login dan registrasi akun, pencarian dan rekomendasi tempat makan, melihat detail tempat makan beserta lokasi pada peta, pemberian rating 3 kriteria dan ulasan (extend), pengusulan tempat makan baru dengan auto-detect jalan dari pin peta, pengelolaan data dan verifikasi tempat makan oleh Admin, serta pemantauan statistik dan aktivitas sistem. Aplikasi dirancang menggunakan arsitektur aplikasi tunggal (single app architecture) untuk peran Pengguna dan Admin tanpa memerlukan web terpisah.")

add_heading_2(doc2, "1.3 Definisi dan Singkatan")
add_body_p(doc2, "• Actor: Pengguna atau sistem eksternal yang berinteraksi langsung dengan sistem.\n• Local-First: Arsitektur yang memprioritaskan penyimpanan lokal di perangkat agar aplikasi berjalan cepat dan tahan gangguan jaringan.\n• Reverse Geocoding: Proses mengubah koordinat titik peta (lat, lng) menjadi alamat nama jalan secara otomatis.\n• Single App: Konsep antarmuka Pengguna dan Admin berada dalam satu aplikasi yang sama.")

# Bab 2: Deskripsi Umum
add_heading_1(doc2, "BAB 2: DESKRIPSI UMUM PERANGKAT LUNAK")
add_heading_2(doc2, "2.1 Karakteristik dan Hak Akses Pengguna")
users_data = [
    ["Pengguna (User)", "Warga lokal, pendatang, atau wisatawan.", "Login, Register, Cari Tempat, Buka Rekomendasi, Lihat Detail & Peta, Beri Rating 3 Kriteria & Foto Ulasan, Usulkan Tempat Makan."],
    ["Administrator (Admin)", "Pengelola sistem dari dinas / asosiasi.", "Login Admin (akun bawaan), Verifikasi Usulan (Setujui/Tolak), Kelola/Edit/Hapus Data Tempat Makan & Pengguna, Moderasi Ulasan Spam, Pantau Statistik 4 Card & Grafik Mingguan."]
]
create_styled_table(doc2, ["Peran Pengguna", "Karakteristik", "Hak Akses Utama"], users_data, col_widths=[1.8, 1.8, 2.9])

add_heading_2(doc2, "2.2 Lingkungan Operasi")
add_body_p(doc2, "Sistem dapat dijalankan pada perangkat smartphone/tablet Android (Android 8.0 ke atas) dan Web Browser modern (Google Chrome, Firefox, Edge, Safari). Mendukung gesture drag-to-scroll layaknya layar sentuh HP pada desktop browser.")

# Bab 3: Kebutuhan Fungsional & Use Case
add_heading_1(doc2, "BAB 3: KEBUTUHAN FUNGSIONAL & SPESIFIKASI USE CASE")

add_heading_2(doc2, "3.1 Tabel Klasifikasi Kebutuhan Use Case")
uc_table = [
    ["UCA00", "Login dan Register Akun", "Routine / Security", "Primary", "Pengguna, Admin"],
    ["UCB00", "Mencari Tempat Makan & Rekomendasi", "Core Business", "Primary", "Pengguna"],
    ["UCC00", "Melihat Detail Tempat Makan & Peta", "Core Business", "Primary", "Pengguna"],
    ["UCD00", "Memberi Rating 3 Kriteria & Ulasan", "Core Business («extend»)", "Primary", "Pengguna"],
    ["UCE00", "Menambahkan Tempat Makan Baru", "Core Business", "Primary", "Pengguna"],
    ["UCF00", "Mengelola Data dan Memverifikasi Usulan", "Administrative", "Primary", "Admin"],
    ["UCG00", "Memantau Statistik dan Aktivitas Sistem", "Administrative", "Secondary", "Admin"]
]
create_styled_table(doc2, ["ID Use Case", "Nama Use Case", "Kategori", "Prioritas", "Aktor"], uc_table, col_widths=[1.0, 2.3, 1.4, 0.9, 0.9])

add_heading_2(doc2, "3.2 Narasi Spesifikasi 7 Use Case")

add_heading_3(doc2, "1. UCA00 — Login dan Register")
add_body_p(doc2, "Pengguna memasukkan email dan password. Sistem memverifikasi kredensial: jika peran 'pengguna' diarahkan ke UserHomeScreen, jika peran 'admin' diarahkan ke AdminMainScreen. Form registrasi hanya membuat akun peran pengguna baru.")

add_heading_3(doc2, "2. UCB00 — Mencari Tempat Makan & Rekomendasi")
add_body_p(doc2, "Pengguna mencari kuliner berdasarkan nama, kategori, atau lokasi via search bar real-time dan chip kategori (Mie & Bakso, Nasi & Lauk, Kafe & Kopi, Camilan & Dessert, Lainnya). Sistem juga menampilkan kartu rekomendasi terpopuler berdasarkan kalkulasi rating tertinggi dan total ulasan terbanyak.")

add_heading_3(doc2, "3. UCC00 — Melihat Detail Tempat Makan")
add_body_p(doc2, "Menampilkan foto kuliner, kategori, alamat, jam operasional, bagian 'Tentang Tempat Ini' (deskripsi), kartu rincian nilai rata-rata 3 kriteria (Rasa Makanan, Pelayanan/Servis, Rasio Harga), pin koordinat peta OpenStreetMap di Sampit, dan daftar ulasan pengunjung.")

add_heading_3(doc2, "4. UCD00 — Memberi Rating dan Ulasan («extend» UCC00)")
add_body_p(doc2, "Pengguna yang telah login menekan tombol 'Beri Rating dan Ulasan'. Pengguna memberikan penilaian bintang (1-5) pada 3 kriteria: Rasa Makanan, Servis, dan Rasio Harga, serta mengunggah foto makanan dan komentar ulasan. Dibatasi ketat 1 ulasan per akun per tempat makan guna mencegah spam. Sistem otomatis menghitung ulang rating rata-rata.")

add_heading_3(doc2, "5. UCE00 — Menambahkan Tempat Makan Baru")
add_body_p(doc2, "Pengguna menekan tombol FAB (+), meletakkan titik pin pada peta Sampit yang secara otomatis mendeteksi nama jalan (reverse geocoding), mengisi nama, deskripsi, kategori, jam buka, dan foto. Usulan tersimpan dengan status 'menunggu' untuk diverifikasi Admin.")

add_heading_3(doc2, "6. UCF00 — Mengelola Data dan Memverifikasi Tempat Makan")
add_body_p(doc2, "Admin memeriksa usulan status menunggu dan memilih tindakan Setujui atau Tolak. Di tab Kelola Data, Admin dapat mencari data via search bar, mengedit/menghapus tempat makan, memantau daftar pengguna, serta menghapus ulasan spam (otomatis rekalkulasi rating).")

add_heading_3(doc2, "7. UCG00 — Memantau Statistik dan Aktivitas Sistem")
add_body_p(doc2, "Admin memantau 4 kartu metrik (Pengguna, Tempat Makan, Total Ulasan, Perlu Verifikasi), kotak banner perlu tindakan dengan tombol pintas ke verifikasi, grafik batang aktivitas 7 hari terakhir (Sen-Min), dan log kronologis aktivitas sistem.")

# Bab 4: Kebutuhan Non-Fungsional
add_heading_1(doc2, "BAB 4: KEBUTUHAN NON-FUNGSIONAL")
nfr_table = [
    ["NFR-01", "Waktu Respon (Performance)", "Pencarian, pemfilteran chip, dan perpindahan navigasi berlangsung instan (< 1 detik)."],
    ["NFR-02", "Integritas Data", "Validasi form ketat: rating 3 kriteria wajib (1-5 bintang), 1 user hanya boleh 1 ulasan per tempat."],
    ["NFR-03", "Portabilitas Drag-to-Scroll", "Mendukung drag-to-scroll dengan mouse pada web desktop layaknya layar sentuh HP/tablet."],
    ["NFR-04", "Responsivitas Tablet Landscape", "Antarmuka Admin otomatis beralih menjadi Sidebar NavigationRail pada tablet landscape (lebar >= 720px)."],
    ["NFR-05", "Keandalan Offline (Local-First)", "Data tersimpan persisten secara lokal sehingga tetap dapat diakses tanpa koneksi internet yang stabil."]
]
create_styled_table(doc2, ["Kode NFR", "Parameter", "Spesifikasi Teknis"], nfr_table, col_widths=[1.0, 2.2, 3.3])

# Bab 5: Model Data
add_heading_1(doc2, "BAB 5: MODEL BASIS DATA LOGIK")
add_body_p(doc2, "Model data dirancang dalam 4 entitas terstruktur:")
add_body_p(doc2, "1. TB01_users: uid (PK), nama, email, password, peran ('pengguna' | 'admin'), tanggal_daftar.")
add_body_p(doc2, "2. TB02_tempat_makan: id (PK), nama, deskripsi, alamat, kategori, jam_operasional, latitude, longitude, foto_url, status ('menunggu' | 'disetujui' | 'ditolak'), pengusul_uid (FK), rating_rata_rata, rating_rasa_rata_rata, rating_servis_rata_rata, rating_harga_rata_rata, jumlah_ulasan, created_at.")
add_body_p(doc2, "3. TB03_ulasan: id (PK), tempat_id (FK), uid (FK), nama_pengguna, rating_rasa, rating_servis, rating_harga, rating, teks, foto_url, tanggal.")
add_body_p(doc2, "4. TB04_aktivitas: id (PK), deskripsi, tanggal.")

doc2.save(r"E:\Kuliah\PSRS\Antigravity\corner_rate\dokumen_revisi\02_Spesifikasi_Kebutuhan_Perangkat_Lunak_SKPL.docx")
print("DOCX 2 Created!")
