import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/tempat_makan_model.dart';
import '../../../models/ulasan_model.dart';
import '../../../providers/kuliner_provider.dart';
import '../../../widgets/star_rating_widget.dart';

class AdminKelolaDataTab extends StatefulWidget {
  const AdminKelolaDataTab({super.key});

  @override
  State<AdminKelolaDataTab> createState() => _AdminKelolaDataTabState();
}

class _AdminKelolaDataTabState extends State<AdminKelolaDataTab>
    with SingleTickerProviderStateMixin {
  late TabController _subTabController;
  final TextEditingController _searchTempatCtrl = TextEditingController();
  String _searchTempatQuery = '';
  final TextEditingController _searchPenggunaCtrl = TextEditingController();
  String _searchPenggunaQuery = '';

  @override
  void initState() {
    super.initState();
    _subTabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _subTabController.dispose();
    _searchTempatCtrl.dispose();
    _searchPenggunaCtrl.dispose();
    super.dispose();
  }

  // ─── EDIT TEMPAT MAKAN ──────────────────────────────────

  void _showEditTempatDialog(BuildContext context, TempatMakanModel tempat) {
    final namaCtrl = TextEditingController(text: tempat.nama);
    final deskripsiCtrl = TextEditingController(text: tempat.deskripsi);
    final alamatCtrl = TextEditingController(text: tempat.alamat);
    final jamCtrl = TextEditingController(text: tempat.jamOperasional);
    String kategori = tempat.kategori;

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Edit Tempat Makan'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: namaCtrl,
                  decoration: const InputDecoration(labelText: 'Nama Tempat Makan'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: deskripsiCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<String>(
                  initialValue: kategori,
                  decoration: const InputDecoration(labelText: 'Kategori'),
                  items: KulinerProvider.kategoriList
                      .where((k) => k != 'Semua')
                      .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                      .toList(),
                  onChanged: (val) {
                    if (val != null) setDialogState(() => kategori = val);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: alamatCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'Alamat'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: jamCtrl,
                  decoration: const InputDecoration(labelText: 'Jam Operasional'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (namaCtrl.text.trim().isEmpty || alamatCtrl.text.trim().isEmpty) {
                  return;
                }

                final updated = tempat.copyWith(
                  nama: namaCtrl.text.trim(),
                  deskripsi: deskripsiCtrl.text.trim(),
                  kategori: kategori,
                  alamat: alamatCtrl.text.trim(),
                  jamOperasional: jamCtrl.text.trim(),
                );

                await context.read<KulinerProvider>().updateTempat(updated);
                if (!ctx.mounted) return;
                Navigator.pop(ctx);
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Data tempat makan berhasil diperbarui.'),
                    backgroundColor: AppColors.successGreen,
                  ),
                );
              },
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }

  // ─── HAPUS TEMPAT MAKAN ─────────────────────────────────

  void _showHapusTempatDialog(BuildContext context, TempatMakanModel tempat) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Tempat Makan'),
        content: Text(
          'Apakah Anda yakin ingin menghapus "${tempat.nama}"? Seluruh data ulasan tempat ini juga akan dihapus.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorRed),
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<KulinerProvider>().hapusTempat(tempat.id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Tempat makan "${tempat.nama}" berhasil dihapus.'),
                  backgroundColor: AppColors.errorRed,
                ),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  // ─── HAPUS ULASAN (MODERASI) ────────────────────────────

  void _showHapusUlasanDialog(BuildContext context, UlasanModel ulasan) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus Ulasan?'),
        content: Text(
          'Hapus ulasan dari "${ulasan.namaPengguna}"? Nilai rating rata-rata tempat terkait akan dihitung ulang secara otomatis.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorRed),
            onPressed: () async {
              Navigator.pop(ctx);
              await context.read<KulinerProvider>().hapusUlasan(ulasan.id);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Ulasan berhasil dihapus & rating telah dihitung ulang.'),
                  backgroundColor: AppColors.errorRed,
                ),
              );
            },
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
  }

  Widget _buildUlasanImageThumb(String url) {
    if (url.isEmpty) return const SizedBox.shrink();

    if (url.startsWith('data:') || url.length > 200) {
      try {
        String b64 = url;
        if (b64.contains(',')) b64 = b64.split(',').last;
        return Padding(
          padding: const EdgeInsets.only(top: 8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.memory(
              base64Decode(b64),
              height: 70,
              width: 100,
              fit: BoxFit.cover,
            ),
          ),
        );
      } catch (_) {
        return const SizedBox.shrink();
      }
    }

    if (url.startsWith('http')) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: Image.network(
            url,
            height: 70,
            width: 100,
            fit: BoxFit.cover,
          ),
        ),
      );
    }

    return const SizedBox.shrink();
  }

  @override
  Widget build(BuildContext context) {
    final kuliner = context.watch<KulinerProvider>();

    return Column(
      children: [
        // Tab Header Kategori Kelola Data
        Container(
          color: AppColors.white,
          child: TabBar(
            controller: _subTabController,
            labelColor: AppColors.primaryOrange,
            unselectedLabelColor: AppColors.mutedGreyText,
            indicatorColor: AppColors.primaryOrange,
            indicatorWeight: 3,
            labelStyle: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            tabs: const [
              Tab(text: 'Tempat Makan'),
              Tab(text: 'Pengguna'),
              Tab(text: 'Moderasi Ulasan'),
            ],
          ),
        ),

        // Sub-Tab Views
        Expanded(
          child: TabBarView(
            controller: _subTabController,
            children: [
              // 1. SUB-TAB KELOLA TEMPAT MAKAN (Dengan Search Bar)
              _buildKelolaTempatList(kuliner),

              // 2. SUB-TAB DAFTAR PENGGUNA
              _buildDaftarPenggunaList(kuliner),

              // 3. SUB-TAB MODERASI ULASAN (Terbaru di paling atas)
              _buildModerasiUlasanList(kuliner),
            ],
          ),
        ),
      ],
    );
  }

  // ─── WIDGET: LIST TEMPAT MAKAN DENGAN SEARCH BAR (Fitur 2) ───

  Widget _buildKelolaTempatList(KulinerProvider kuliner) {
    var list = kuliner.semuaTempat;

    // Filter berdasarkan teks pencarian
    if (_searchTempatQuery.isNotEmpty) {
      final q = _searchTempatQuery.toLowerCase();
      list = list.where((t) {
        return t.nama.toLowerCase().contains(q) ||
            t.kategori.toLowerCase().contains(q) ||
            t.alamat.toLowerCase().contains(q) ||
            t.deskripsi.toLowerCase().contains(q);
      }).toList();
    }

    return Column(
      children: [
        // Kotak Pencarian / Search Bar Tempat Makan
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: TextField(
            controller: _searchTempatCtrl,
            onChanged: (val) {
              setState(() => _searchTempatQuery = val.trim());
            },
            decoration: InputDecoration(
              hintText: 'Cari nama tempat makan, kategori, alamat...',
              prefixIcon: const Icon(Icons.search, color: AppColors.mutedGreyText),
              suffixIcon: _searchTempatQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchTempatCtrl.clear();
                        setState(() => _searchTempatQuery = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              filled: true,
              fillColor: AppColors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.dividerGrey),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.dividerGrey),
              ),
            ),
          ),
        ),

        // Daftar Tempat Makan
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.search_off, size: 40, color: AppColors.mutedGreyText),
                        const SizedBox(height: 8),
                        Text(
                          _searchTempatQuery.isNotEmpty
                              ? 'Tidak ditemukan tempat makan dengan kata kunci "$_searchTempatQuery".'
                              : 'Belum ada data tempat makan.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.mutedGreyText),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final tempat = list[idx];
                    final isDisetujui = tempat.status == 'disetujui';

                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: AppColors.dividerGrey),
                      ),
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                        leading: CircleAvatar(
                          backgroundColor: isDisetujui
                              ? AppColors.softOrangeBg
                              : (tempat.status == 'menunggu'
                                  ? Colors.amber.shade50
                                  : Colors.red.shade50),
                          child: Icon(
                            Icons.restaurant,
                            color: isDisetujui
                                ? AppColors.primaryOrange
                                : (tempat.status == 'menunggu'
                                    ? Colors.amber.shade800
                                    : AppColors.errorRed),
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                tempat.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.charcoalText,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: isDisetujui
                                    ? Colors.green.shade50
                                    : (tempat.status == 'menunggu'
                                        ? Colors.amber.shade50
                                        : Colors.red.shade50),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                tempat.status,
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isDisetujui
                                      ? AppColors.successGreen
                                      : (tempat.status == 'menunggu'
                                          ? Colors.amber.shade800
                                          : AppColors.errorRed),
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 2),
                            Text(
                              '${tempat.kategori} • ${tempat.alamat}',
                              style: const TextStyle(fontSize: 12, color: AppColors.mutedGreyText),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (tempat.deskripsi.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                tempat.deskripsi,
                                style: const TextStyle(fontSize: 11, color: AppColors.charcoalText),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                            const SizedBox(height: 2),
                            Text(
                              '⭐ ${tempat.ratingRataRata.toStringAsFixed(1)} (Rasa: ${tempat.ratingRasaRataRata.toStringAsFixed(1)}, Servis: ${tempat.ratingServisRataRata.toStringAsFixed(1)}, Harga: ${tempat.ratingHargaRataRata.toStringAsFixed(1)})',
                              style: const TextStyle(fontSize: 10, color: AppColors.primaryOrange),
                            ),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, color: AppColors.primaryOrange, size: 20),
                              tooltip: 'Edit',
                              onPressed: () => _showEditTempatDialog(context, tempat),
                            ),
                            IconButton(
                              icon: const Icon(Icons.delete_outline, color: AppColors.errorRed, size: 20),
                              tooltip: 'Hapus',
                              onPressed: () => _showHapusTempatDialog(context, tempat),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ─── WIDGET: LIST DAFTAR PENGGUNA DENGAN SEARCH BAR ───

  Widget _buildDaftarPenggunaList(KulinerProvider kuliner) {
    var list = kuliner.semuaUser;

    if (_searchPenggunaQuery.isNotEmpty) {
      final q = _searchPenggunaQuery.toLowerCase();
      list = list.where((u) {
        return u.nama.toLowerCase().contains(q) ||
            u.email.toLowerCase().contains(q) ||
            u.peran.toLowerCase().contains(q);
      }).toList();
    }

    return Column(
      children: [
        // Kotak Pencarian / Search Bar Pengguna
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 4),
          child: TextField(
            controller: _searchPenggunaCtrl,
            onChanged: (val) {
              setState(() => _searchPenggunaQuery = val.trim());
            },
            decoration: InputDecoration(
              hintText: 'Cari nama pengguna, email, peran...',
              prefixIcon: const Icon(Icons.search, color: AppColors.mutedGreyText),
              suffixIcon: _searchPenggunaQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchPenggunaCtrl.clear();
                        setState(() => _searchPenggunaQuery = '');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              filled: true,
              fillColor: AppColors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.dividerGrey),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: const BorderSide(color: AppColors.dividerGrey),
              ),
            ),
          ),
        ),

        // Daftar Pengguna
        Expanded(
          child: list.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.person_search_outlined, size: 40, color: AppColors.mutedGreyText),
                        const SizedBox(height: 8),
                        Text(
                          _searchPenggunaQuery.isNotEmpty
                              ? 'Tidak ditemukan pengguna dengan kata kunci "$_searchPenggunaQuery".'
                              : 'Belum ada data pengguna.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppColors.mutedGreyText),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: list.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, idx) {
                    final user = list[idx];
                    final isAdmin = user.peran == 'admin';
                    final formattedDate = DateFormat('dd MMM yyyy').format(user.tanggalDaftar);

                    return Card(
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                        side: const BorderSide(color: AppColors.dividerGrey),
                      ),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: isAdmin ? AppColors.softOrangeBg : Colors.blue.shade50,
                          child: Icon(
                            isAdmin ? Icons.admin_panel_settings : Icons.person_outline,
                            color: isAdmin ? AppColors.primaryOrange : Colors.blue.shade700,
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                user.nama,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: AppColors.charcoalText,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: isAdmin ? AppColors.primaryOrange : Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                user.peran.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: isAdmin ? AppColors.white : AppColors.charcoalText,
                                ),
                              ),
                            ),
                          ],
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 2),
                            Text(
                              user.email,
                              style: const TextStyle(fontSize: 12, color: AppColors.mutedGreyText),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Terdaftar: $formattedDate',
                              style: const TextStyle(fontSize: 11, color: AppColors.mutedGreyText),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }

  // ─── WIDGET: LIST MODERASI ULASAN (Terbaru di Paling Atas - Fitur 3) ───

  Widget _buildModerasiUlasanList(KulinerProvider kuliner) {
    // Diurutkan secara descending berdasarkan tanggal: ulasan paling baru berada di paling atas
    final list = List<UlasanModel>.from(kuliner.semuaUlasan)
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    if (list.isEmpty) {
      return const Center(child: Text('Belum ada ulasan pengguna tersimpan.'));
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: list.length,
      separatorBuilder: (_, __) => const SizedBox(height: 10),
      itemBuilder: (context, idx) {
        final ulasan = list[idx];
        final tempatList = kuliner.semuaTempat.where((t) => t.id == ulasan.tempatId);
        final namaTempat = tempatList.isNotEmpty ? tempatList.first.nama : 'Tempat Makan';
        final formattedDate = DateFormat('dd MMM yyyy, HH:mm').format(ulasan.tanggal);

        return Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
            side: const BorderSide(color: AppColors.dividerGrey),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        namaTempat,
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: AppColors.charcoalText,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline, color: AppColors.errorRed, size: 20),
                      tooltip: 'Hapus Ulasan',
                      onPressed: () => _showHapusUlasanDialog(context, ulasan),
                    ),
                  ],
                ),
                Row(
                  children: [
                    StarRatingDisplay(rating: ulasan.rating.toDouble(), size: 14),
                    const SizedBox(width: 8),
                    Text(
                      'Oleh ${ulasan.namaPengguna}',
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                    ),
                    const Spacer(),
                    Text(
                      formattedDate,
                      style: const TextStyle(fontSize: 11, color: AppColors.mutedGreyText),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                // 3 Elemen Rating
                Text(
                  'Rasa: ${ulasan.ratingRasa} ⭐ | Servis: ${ulasan.ratingServis} ⭐ | Rasio Harga: ${ulasan.ratingHarga} ⭐',
                  style: const TextStyle(fontSize: 11, color: AppColors.primaryOrange),
                ),
                if (ulasan.teks.isNotEmpty) ...[
                  const SizedBox(height: 6),
                  Text(
                    '"${ulasan.teks}"',
                    style: const TextStyle(
                      fontSize: 13,
                      fontStyle: FontStyle.italic,
                      color: AppColors.charcoalText,
                    ),
                  ),
                ],
                // Foto Lampiran Ulasan
                if (ulasan.fotoUrl.isNotEmpty) ...[
                  _buildUlasanImageThumb(ulasan.fotoUrl),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}
