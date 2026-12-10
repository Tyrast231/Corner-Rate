import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/kuliner_provider.dart';
import '../../widgets/star_rating_widget.dart';

class DetailTempatScreen extends StatefulWidget {
  final String tempatId;

  const DetailTempatScreen({super.key, required this.tempatId});

  @override
  State<DetailTempatScreen> createState() => _DetailTempatScreenState();
}

class _DetailTempatScreenState extends State<DetailTempatScreen> {
  final TextEditingController _ulasanCtrl = TextEditingController();

  // Rating 3 Elemen
  int _ratingRasa = 5;
  int _ratingServis = 5;
  int _ratingHarga = 5;

  String _fotoUlasanBase64 = '';
  Uint8List? _fotoUlasanBytes;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _ulasanCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickUlasanImage(StateSetter setModalState) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 600,
        maxHeight: 600,
        imageQuality: 70,
      );

      if (picked != null) {
        final bytes = await picked.readAsBytes();
        final base64Str = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        setModalState(() {
          _fotoUlasanBytes = bytes;
          _fotoUlasanBase64 = base64Str;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Gagal memilih foto ulasan: $e'),
            backgroundColor: AppColors.errorRed,
          ),
        );
      }
    }
  }

  void _showRatingBottomSheet(BuildContext context, String uid, String namaUser) {
    _ratingRasa = 5;
    _ratingServis = 5;
    _ratingHarga = 5;
    _fotoUlasanBase64 = '';
    _fotoUlasanBytes = null;
    _ulasanCtrl.clear();

    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final provider = context.read<KulinerProvider>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (dialogContext, setModalState) {
            final overallAvg = (_ratingRasa + _ratingServis + _ratingHarga) / 3.0;

            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(dialogContext).viewInsets.bottom + 20,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Beri Rating dan Ulasan',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.charcoalText,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                    const Text(
                      'Berikan penilaian berdasarkan 3 kriteria utama:',
                      style: TextStyle(fontSize: 12, color: AppColors.mutedGreyText),
                    ),
                    const SizedBox(height: 16),

                    // 1. Rating Rasa Makanan
                    _buildRatingInputRow(
                      title: '1. Rasa Makanan',
                      subtitle: 'Kelezatan bumbu, kesegaran & cita rasa',
                      currentRating: _ratingRasa,
                      onChanged: (val) {
                        setModalState(() => _ratingRasa = val);
                      },
                    ),
                    const Divider(height: 20),

                    // 2. Rating Servis / Pelayanan
                    _buildRatingInputRow(
                      title: '2. Pelayanan & Servis',
                      subtitle: 'Kecepatan, keramahan & kebersihan',
                      currentRating: _ratingServis,
                      onChanged: (val) {
                        setModalState(() => _ratingServis = val);
                      },
                    ),
                    const Divider(height: 20),

                    // 3. Rating Rasio Harga (Value for Money)
                    _buildRatingInputRow(
                      title: '3. Rasio Harga',
                      subtitle: 'Kesesuaian harga dengan porsi & kualitas',
                      currentRating: _ratingHarga,
                      onChanged: (val) {
                        setModalState(() => _ratingHarga = val);
                      },
                    ),
                    const Divider(height: 20),

                    // Banner Kalkulasi Rata-Rata Real-Time
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: AppColors.softOrangeBg,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: AppColors.primaryOrange.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Kalkulasi Rata-Rata Ulasan:',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.charcoalText,
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star, color: AppColors.starColor, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                '${overallAvg.toStringAsFixed(1)} / 5.0',
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: AppColors.primaryOrange,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Lampiran Foto Ulasan (Fitur 4)
                    const Text(
                      'Tambahkan Foto Makanan (Opsional):',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    if (_fotoUlasanBytes != null) ...[
                      Stack(
                        alignment: Alignment.topRight,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.memory(
                              _fotoUlasanBytes!,
                              height: 120,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          IconButton(
                            icon: const CircleAvatar(
                              backgroundColor: Colors.black54,
                              radius: 14,
                              child: Icon(Icons.close, color: Colors.white, size: 16),
                            ),
                            onPressed: () {
                              setModalState(() {
                                _fotoUlasanBytes = null;
                                _fotoUlasanBase64 = '';
                              });
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                    ] else ...[
                      OutlinedButton.icon(
                        icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                        label: const Text('Pilih Foto Makanan dari Galeri'),
                        onPressed: () => _pickUlasanImage(setModalState),
                      ),
                      const SizedBox(height: 12),
                    ],

                    // Input Teks Ulasan
                    const Text(
                      'Komentar & Pengalaman Kuliner (Opsional):',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _ulasanCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        hintText: 'Tulis kesan Anda tentang rasa makanan, suasana, atau harga...',
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Tombol Kirim
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () async {
                                setModalState(() => _isSubmitting = true);
                                final success = await provider.tambahUlasan(
                                  tempatId: widget.tempatId,
                                  uid: uid,
                                  namaPengguna: namaUser,
                                  ratingRasa: _ratingRasa,
                                  ratingServis: _ratingServis,
                                  ratingHarga: _ratingHarga,
                                  teks: _ulasanCtrl.text.trim(),
                                  fotoUrl: _fotoUlasanBase64,
                                );

                                if (!dialogContext.mounted) return;
                                Navigator.pop(ctx);

                                scaffoldMessenger.showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      success
                                          ? 'Ulasan Anda berhasil ditambahkan!'
                                          : 'Anda sudah pernah memberi ulasan di tempat ini.',
                                    ),
                                    backgroundColor: success
                                        ? AppColors.successGreen
                                        : AppColors.errorRed,
                                  ),
                                );
                              },
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: AppColors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text('Kirim Ulasan Lengkap'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildRatingInputRow({
    required String title,
    required String subtitle,
    required int currentRating,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: AppColors.charcoalText,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(fontSize: 11, color: AppColors.mutedGreyText),
              ),
            ],
          ),
        ),
        StarRatingInput(
          rating: currentRating,
          size: 28,
          onChanged: onChanged,
        ),
      ],
    );
  }

  Widget _buildImageWidget(String url, {double height = 220, double? width, BoxFit fit = BoxFit.cover}) {
    if (url.isEmpty) {
      return Container(
        height: height,
        width: width ?? double.infinity,
        color: AppColors.softOrangeBg,
        child: const Center(
          child: Icon(Icons.restaurant, color: AppColors.primaryOrange, size: 60),
        ),
      );
    }

    if (url.startsWith('data:') || url.length > 200) {
      try {
        String b64 = url;
        if (b64.contains(',')) b64 = b64.split(',').last;
        return Image.memory(
          base64Decode(b64),
          height: height,
          width: width ?? double.infinity,
          fit: fit,
          errorBuilder: (_, __, ___) => _placeholderBox(height, width),
        );
      } catch (_) {
        return _placeholderBox(height, width);
      }
    }

    if (url.startsWith('http')) {
      return Image.network(
        url,
        height: height,
        width: width ?? double.infinity,
        fit: fit,
        errorBuilder: (_, __, ___) => _placeholderBox(height, width),
      );
    }

    return _placeholderBox(height, width);
  }

  Widget _placeholderBox(double height, double? width) {
    return Container(
      height: height,
      width: width ?? double.infinity,
      color: AppColors.softOrangeBg,
      child: const Center(
        child: Icon(Icons.restaurant, color: AppColors.primaryOrange, size: 60),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kuliner = context.watch<KulinerProvider>();
    final auth = context.watch<AuthProvider>();

    final tempatList = kuliner.semuaTempat.where((t) => t.id == widget.tempatId);
    if (tempatList.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('Detail Tempat')),
        body: const Center(child: Text('Tempat makan tidak ditemukan.')),
      );
    }

    final tempat = tempatList.first;
    final ulasanList = kuliner.getUlasanByTempat(tempat.id);
    final userUid = auth.currentUser?.uid ?? '';
    final sudahUlas = kuliner.sudahMemberiUlasan(tempat.id, userUid);

    return Scaffold(
      appBar: AppBar(
        title: Text(tempat.nama),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Gambar Utama
            _buildImageWidget(tempat.fotoUrl, height: 230),

            // Konten Detail
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nama & Kategori
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          tempat.nama,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppColors.charcoalText,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: AppColors.softOrangeBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primaryOrange.withValues(alpha: 0.5),
                          ),
                        ),
                        child: Text(
                          tempat.kategori,
                          style: const TextStyle(
                            color: AppColors.primaryOrange,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Rating Rata-Rata Keseluruhan
                  Row(
                    children: [
                      StarRatingDisplay(rating: tempat.ratingRataRata, size: 22),
                      const SizedBox(width: 8),
                      Text(
                        tempat.ratingRataRata > 0
                            ? '${tempat.ratingRataRata.toStringAsFixed(1)} / 5.0'
                            : 'Belum ada rating',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: AppColors.charcoalText,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '(${tempat.jumlahUlasan} ulasan)',
                        style: const TextStyle(
                          fontSize: 13,
                          color: AppColors.mutedGreyText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // ─── KARTU RINCIAN 3 ELEMEN PENILAIAN (Fitur 6) ───
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.dividerGrey),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.02),
                          blurRadius: 4,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Rata-Rata Berdasarkan 3 Kriteria Penilaian:',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: AppColors.charcoalText,
                          ),
                        ),
                        const SizedBox(height: 10),
                        _buildKriteriaBar(
                          label: 'Rasa Makanan',
                          rating: tempat.ratingRasaRataRata,
                          icon: Icons.restaurant,
                          color: AppColors.primaryOrange,
                        ),
                        const SizedBox(height: 8),
                        _buildKriteriaBar(
                          label: 'Pelayanan & Servis',
                          rating: tempat.ratingServisRataRata,
                          icon: Icons.room_service_outlined,
                          color: const Color(0xFF1976D2),
                        ),
                        const SizedBox(height: 8),
                        _buildKriteriaBar(
                          label: 'Rasio Harga & Porsi',
                          rating: tempat.ratingHargaRataRata,
                          icon: Icons.monetization_on_outlined,
                          color: const Color(0xFF2E7D32),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // ─── DESKRIPSI TEMPAT MAKAN (Fitur 7) ───
                  if (tempat.deskripsi.isNotEmpty) ...[
                    const Text(
                      'Tentang Tempat Ini',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.charcoalText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      tempat.deskripsi,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.charcoalText,
                        height: 1.4,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],

                  const Divider(height: 1),
                  const SizedBox(height: 14),

                  // Info Alamat
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(Icons.location_on, color: AppColors.primaryOrange, size: 20),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          tempat.alamat,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.charcoalText,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Info Jam Operasional
                  if (tempat.jamOperasional.isNotEmpty) ...[
                    Row(
                      children: [
                        const Icon(Icons.access_time, color: AppColors.primaryOrange, size: 20),
                        const SizedBox(width: 8),
                        Text(
                          tempat.jamOperasional,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.charcoalText,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],

                  // Peta Lokasi (flutter_map)
                  const Text(
                    'Lokasi Peta (Sampit):',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: AppColors.charcoalText,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    height: 180,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.dividerGrey),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: LatLng(tempat.latitude, tempat.longitude),
                        initialZoom: 15.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'id.cornerrate.corner_rate',
                          errorTileCallback: (tile, error, stackTrace) {},
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: LatLng(tempat.latitude, tempat.longitude),
                              width: 40,
                              height: 40,
                              child: const Icon(
                                Icons.location_pin,
                                color: AppColors.primaryOrange,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Koordinat: ${tempat.latitude.toStringAsFixed(4)}, ${tempat.longitude.toStringAsFixed(4)}',
                    style: const TextStyle(fontSize: 11, color: AppColors.mutedGreyText),
                  ),
                  const Divider(height: 32),

                  // Bagian Ulasan
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Ulasan Pengunjung (${ulasanList.length})',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: AppColors.charcoalText,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Tombol atau Status Ulasan User
                  if (sudahUlas)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.softOrangeBg,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: AppColors.primaryOrange.withValues(alpha: 0.3),
                        ),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle, color: AppColors.primaryOrange, size: 20),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Anda sudah memberikan ulasan untuk tempat makan ini.',
                              style: TextStyle(
                                fontSize: 13,
                                color: AppColors.charcoalText,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        icon: const Icon(Icons.rate_review, size: 18),
                        label: const Text('Beri Rating dan Ulasan'),
                        onPressed: () {
                          _showRatingBottomSheet(
                            context,
                            userUid,
                            auth.currentUser?.nama ?? 'Pengguna',
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 16),

                  // List Ulasan Pengunjung
                  if (ulasanList.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          'Belum ada ulasan untuk tempat ini. Jadilah yang pertama memberi ulasan!',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppColors.mutedGreyText),
                        ),
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: ulasanList.length,
                      separatorBuilder: (_, __) => const Divider(height: 20),
                      itemBuilder: (context, idx) {
                        final u = ulasanList[idx];
                        final formattedDate =
                            DateFormat('dd MMM yyyy').format(u.tanggal);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  u.namaPengguna,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                    color: AppColors.charcoalText,
                                  ),
                                ),
                                Text(
                                  formattedDate,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.mutedGreyText,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 4),

                            // Detail 3 Rating Ulasan
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                _buildMiniBadge('Rasa', u.ratingRasa),
                                _buildMiniBadge('Servis', u.ratingServis),
                                _buildMiniBadge('Harga', u.ratingHarga),
                              ],
                            ),

                            // Foto Ulasan (Fitur 4)
                            if (u.fotoUrl.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: _buildImageWidget(
                                  u.fotoUrl,
                                  height: 130,
                                  width: 200,
                                ),
                              ),
                            ],

                            // Teks Komentar
                            if (u.teks.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(
                                u.teks,
                                style: const TextStyle(
                                  fontSize: 13,
                                  color: AppColors.charcoalText,
                                ),
                              ),
                            ],
                          ],
                        );
                      },
                    ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildKriteriaBar({
    required String label,
    required double rating,
    required IconData icon,
    required Color color,
  }) {
    final progress = (rating / 5.0).clamp(0.0, 1.0);

    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 8),
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
          ),
        ),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(4),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              backgroundColor: AppColors.dividerGrey,
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ),
        const SizedBox(width: 10),
        SizedBox(
          width: 32,
          child: Text(
            rating > 0 ? rating.toStringAsFixed(1) : '-',
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: AppColors.charcoalText,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniBadge(String label, int val) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: AppColors.softOrangeBg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.primaryOrange.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 10, color: AppColors.charcoalText),
          ),
          const Icon(Icons.star, size: 11, color: AppColors.starColor),
          Text(
            ' $val',
            style: const TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: AppColors.charcoalText,
            ),
          ),
        ],
      ),
    );
  }
}
