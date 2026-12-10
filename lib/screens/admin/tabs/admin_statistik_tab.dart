import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/app_theme.dart';
import '../../../providers/kuliner_provider.dart';

class AdminStatistikTab extends StatelessWidget {
  final VoidCallback onNavigateToVerifikasi;

  const AdminStatistikTab({
    super.key,
    required this.onNavigateToVerifikasi,
  });

  @override
  Widget build(BuildContext context) {
    final kuliner = context.watch<KulinerProvider>();
    final stats = kuliner.statsSync;
    final aktivitas7Hari = kuliner.aktivitas7Hari;
    final aktivitasList = List.from(kuliner.semuaAktivitas)
      ..sort((a, b) => b.tanggal.compareTo(a.tanggal));

    final int menungguCount = stats['menunggu'] ?? 0;

    return RefreshIndicator(
      onRefresh: () => kuliner.loadAll(),
      color: AppColors.primaryOrange,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Judul Ringkasan Sistem
            const Text(
              'Ringkasan Sistem',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.charcoalText,
              ),
            ),
            const SizedBox(height: 12),

            // 4 Kartu Metrik Responsif (1 Baris di Tablet / 2x2 di Mobile)
            LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 600;
                final crossAxisCount = isWide ? 4 : 2;
                final childAspectRatio = isWide ? 1.6 : 1.45;

                return GridView.count(
                  crossAxisCount: crossAxisCount,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: childAspectRatio,
                  children: [
                    _buildStatCard(
                      title: 'Pengguna',
                      value: '${stats['pengguna'] ?? 0}',
                      icon: Icons.people_alt_outlined,
                      color: AppColors.primaryOrange,
                    ),
                    _buildStatCard(
                      title: 'Tempat Makan',
                      value: '${stats['tempat_makan'] ?? 0}',
                      icon: Icons.storefront_outlined,
                      color: const Color(0xFF2E7D32),
                    ),
                    _buildStatCard(
                      title: 'Total Ulasan',
                      value: '${stats['ulasan'] ?? 0}',
                      icon: Icons.rate_review_outlined,
                      color: const Color(0xFF1976D2),
                    ),
                    _buildStatCard(
                      title: 'Perlu Verifikasi',
                      value: '$menungguCount',
                      icon: Icons.pending_actions_outlined,
                      color: menungguCount > 0 ? AppColors.errorRed : AppColors.mutedGreyText,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),

            // Banner "Perlu Tindakan"
            if (menungguCount > 0) ...[
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.softOrangeBg,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primaryOrange.withValues(alpha: 0.5),
                    width: 1.5,
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: const BoxDecoration(
                        color: AppColors.primaryOrange,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.notification_important,
                        color: AppColors.white,
                        size: 22,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Perlu Tindakan Admin',
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                              color: AppColors.charcoalText,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Terdapat $menungguCount usulan tempat makan baru yang menunggu persetujuan Anda.',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.charcoalText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                        textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      onPressed: onNavigateToVerifikasi,
                      child: const Text('Tinjau'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
            ],

            // Grafik Batang Aktivitas 7 Hari Terakhir
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: const BorderSide(color: AppColors.dividerGrey),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Aktivitas 7 Hari Terakhir',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppColors.charcoalText,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.softOrangeBg,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Text(
                            'Sen - Min',
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.primaryOrange,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildWeeklyBarChart(aktivitas7Hari),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Aktivitas Terbaru
            const Text(
              'Aktivitas Terbaru',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: AppColors.charcoalText,
              ),
            ),
            const SizedBox(height: 8),
            if (aktivitasList.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(
                  child: Text(
                    'Belum ada riwayat aktivitas.',
                    style: TextStyle(color: AppColors.mutedGreyText),
                  ),
                ),
              )
            else
              ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: aktivitasList.length > 10 ? 10 : aktivitasList.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, idx) {
                  final akt = aktivitasList[idx];
                  final formattedDate =
                      DateFormat('dd MMM, HH:mm').format(akt.tanggal);

                  return ListTile(
                    contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    leading: const CircleAvatar(
                      backgroundColor: AppColors.softOrangeBg,
                      radius: 18,
                      child: Icon(
                        Icons.history,
                        color: AppColors.primaryOrange,
                        size: 20,
                      ),
                    ),
                    title: Text(
                      akt.deskripsi,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.charcoalText,
                      ),
                    ),
                    trailing: Text(
                      formattedDate,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.mutedGreyText,
                      ),
                    ),
                  );
                },
              ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Container(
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.mutedGreyText,
                ),
              ),
              Icon(icon, color: color, size: 20),
            ],
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyBarChart(Map<String, int> data) {
    int maxVal = 1;
    for (final v in data.values) {
      if (v > maxVal) maxVal = v;
    }

    return SizedBox(
      height: 120,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: data.entries.map((entry) {
          final count = entry.value;
          final heightFactor = (count / maxVal).clamp(0.08, 1.0);

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                '$count',
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: AppColors.charcoalText,
                ),
              ),
              const SizedBox(height: 6),
              Container(
                width: 22,
                height: 70 * heightFactor,
                decoration: BoxDecoration(
                  color: count > 0 ? AppColors.primaryOrange : AppColors.dividerGrey,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                entry.key,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.mutedGreyText,
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }
}
