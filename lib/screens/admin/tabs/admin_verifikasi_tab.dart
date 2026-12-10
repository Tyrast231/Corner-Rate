import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../core/theme/app_theme.dart';
import '../../../models/tempat_makan_model.dart';
import '../../../providers/kuliner_provider.dart';

class AdminVerifikasiTab extends StatelessWidget {
  const AdminVerifikasiTab({super.key});

  void _showDetailDialog(BuildContext context, TempatMakanModel tempat) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Gambar
              _buildHeaderImage(tempat.fotoUrl),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            tempat.nama,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.charcoalText,
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.softOrangeBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            tempat.kategori,
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryOrange,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Alamat: ${tempat.alamat}',
                      style: const TextStyle(fontSize: 13, color: AppColors.charcoalText),
                    ),
                    if (tempat.jamOperasional.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Jam Operasional: ${tempat.jamOperasional}',
                        style: const TextStyle(fontSize: 13, color: AppColors.mutedGreyText),
                      ),
                    ],
                    const SizedBox(height: 12),
                    const Text(
                      'Pratinjau Pin Lokasi:',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      height: 150,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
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
                                width: 36,
                                height: 36,
                                child: const Icon(
                                  Icons.location_pin,
                                  color: AppColors.primaryOrange,
                                  size: 36,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(ctx),
                          child: const Text('Tutup'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _handleVerifikasi(BuildContext context, String tempatId, String status, String nama) {
    final scaffoldMessenger = ScaffoldMessenger.of(context);
    final kuliner = context.read<KulinerProvider>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(status == 'disetujui' ? 'Setujui Usulan?' : 'Tolak Usulan?'),
        content: Text(
          status == 'disetujui'
              ? 'Apakah Anda yakin ingin menyetujui "$nama"? Tempat ini akan langsung tampil di halaman pengguna.'
              : 'Apakah Anda yakin ingin menolak usulan "$nama"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: status == 'disetujui' ? AppColors.successGreen : AppColors.errorRed,
            ),
            onPressed: () async {
              Navigator.pop(ctx);
              await kuliner.verifikasiTempat(tempatId, status);
              scaffoldMessenger.showSnackBar(
                SnackBar(
                  content: Text(
                    status == 'disetujui'
                        ? '"$nama" berhasil disetujui!'
                        : '"$nama" telah ditolak.',
                  ),
                  backgroundColor:
                      status == 'disetujui' ? AppColors.successGreen : AppColors.errorRed,
                ),
              );
            },
            child: Text(status == 'disetujui' ? 'Setujui' : 'Tolak'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderImage(String fotoUrl) {
    if (fotoUrl.isEmpty) {
      return Container(
        height: 140,
        color: AppColors.softOrangeBg,
        child: const Center(
          child: Icon(Icons.restaurant, color: AppColors.primaryOrange, size: 48),
        ),
      );
    }

    if (fotoUrl.startsWith('data:') || fotoUrl.length > 200) {
      try {
        String b64 = fotoUrl;
        if (b64.contains(',')) b64 = b64.split(',').last;
        return Image.memory(
          base64Decode(b64),
          height: 140,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _placeholder(),
        );
      } catch (_) {
        return _placeholder();
      }
    }

    if (fotoUrl.startsWith('http')) {
      return Image.network(
        fotoUrl,
        height: 140,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      height: 140,
      color: AppColors.softOrangeBg,
      child: const Center(
        child: Icon(Icons.restaurant, color: AppColors.primaryOrange, size: 48),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final kuliner = context.watch<KulinerProvider>();
    final listMenunggu = kuliner.tempatMenunggu;

    return RefreshIndicator(
      onRefresh: () => kuliner.loadAll(),
      color: AppColors.primaryOrange,
      child: listMenunggu.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: const BoxDecoration(
                        color: AppColors.softOrangeBg,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.check_circle_outline,
                        size: 60,
                        color: AppColors.primaryOrange,
                      ),
                    ),
                    const SizedBox(height: 16),
                    const Text(
                      'Tidak Ada Usulan Menunggu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.charcoalText,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Semua tempat makan yang diusulkan telah diverifikasi.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.mutedGreyText),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: listMenunggu.length,
              itemBuilder: (context, idx) {
                final tempat = listMenunggu[idx];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: const BorderSide(color: AppColors.dividerGrey),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: SizedBox(
                                width: 70,
                                height: 70,
                                child: _buildHeaderImage(tempat.fotoUrl),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          tempat.nama,
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.charcoalText,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 6,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.softOrangeBg,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: Text(
                                      tempat.kategori,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primaryOrange,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    tempat.alamat,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: AppColors.mutedGreyText,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        const Divider(height: 1),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            TextButton.icon(
                              icon: const Icon(Icons.map_outlined, size: 16),
                              label: const Text('Detail & Peta', style: TextStyle(fontSize: 12)),
                              onPressed: () => _showDetailDialog(context, tempat),
                            ),
                            const Spacer(),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: AppColors.errorRed,
                                side: const BorderSide(color: AppColors.errorRed),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                              onPressed: () => _handleVerifikasi(
                                context,
                                tempat.id,
                                'ditolak',
                                tempat.nama,
                              ),
                              child: const Text('Tolak', style: TextStyle(fontSize: 12)),
                            ),
                            const SizedBox(width: 8),
                            ElevatedButton(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.successGreen,
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              ),
                              onPressed: () => _handleVerifikasi(
                                context,
                                tempat.id,
                                'disetujui',
                                tempat.nama,
                              ),
                              child: const Text('Setujui', style: TextStyle(fontSize: 12)),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
