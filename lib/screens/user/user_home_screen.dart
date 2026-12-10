import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/kuliner_provider.dart';
import '../../widgets/corner_rate_logo.dart';
import '../../widgets/tempat_makan_card.dart';
import 'detail_tempat_screen.dart';
import 'add_tempat_screen.dart';

class UserHomeScreen extends StatefulWidget {
  const UserHomeScreen({super.key});

  @override
  State<UserHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends State<UserHomeScreen> {
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KulinerProvider>().loadAll();
    });
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun'),
        content: const Text('Apakah Anda yakin ingin keluar dari CornerRate?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.errorRed),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<AuthProvider>().logout();
            },
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final kuliner = context.watch<KulinerProvider>();

    return Scaffold(
      appBar: AppBar(
        title: const CornerRateLogo(fontSize: 22),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: AppColors.white),
            onSelected: (value) {
              if (value == 'logout') {
                _showLogoutDialog(context);
              }
            },
            itemBuilder: (ctx) => [
              PopupMenuItem(
                enabled: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      auth.currentUser?.nama ?? 'Pengguna',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        color: AppColors.charcoalText,
                      ),
                    ),
                    Text(
                      auth.currentUser?.email ?? '',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedGreyText,
                      ),
                    ),
                    const Divider(),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'logout',
                child: Row(
                  children: [
                    Icon(Icons.logout, color: AppColors.errorRed, size: 20),
                    SizedBox(width: 8),
                    Text('Keluar', style: TextStyle(color: AppColors.errorRed)),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.primaryOrange,
        foregroundColor: AppColors.charcoalText,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddTempatScreen()),
          );
        },
        child: const Icon(Icons.add, size: 28),
      ),
      body: RefreshIndicator(
        onRefresh: () => kuliner.loadAll(),
        color: AppColors.primaryOrange,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Hero Header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
                child: Center(
                  child: RichText(
                    text: const TextSpan(
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Roboto',
                      ),
                      children: [
                        TextSpan(
                          text: 'Kuliner ',
                          style: TextStyle(color: AppColors.charcoalText),
                        ),
                        TextSpan(
                          text: 'Sampit',
                          style: TextStyle(color: AppColors.primaryOrange),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // Search Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: TextField(
                  controller: _searchCtrl,
                  onChanged: (val) => kuliner.setSearchQuery(val),
                  decoration: InputDecoration(
                    hintText: 'Cari Tempat Makan',
                    prefixIcon: const Icon(Icons.search, color: AppColors.mutedGreyText),
                    suffixIcon: _searchCtrl.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchCtrl.clear();
                              kuliner.setSearchQuery('');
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
              const SizedBox(height: 12),

              // Kategori Chips Horizontal
              SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: KulinerProvider.kategoriList.length,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final kat = KulinerProvider.kategoriList[index];
                    final isSelected = kuliner.selectedKategori == kat;
                    return ChoiceChip(
                      label: Text(kat),
                      selected: isSelected,
                      selectedColor: AppColors.primaryOrange,
                      labelStyle: TextStyle(
                        color: isSelected ? AppColors.white : AppColors.charcoalText,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        fontSize: 12,
                      ),
                      backgroundColor: AppColors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20),
                        side: BorderSide(
                          color: isSelected ? AppColors.primaryOrange : AppColors.dividerGrey,
                        ),
                      ),
                      showCheckmark: false,
                      onSelected: (_) => kuliner.setKategori(kat),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Bagian Rekomendasi
              if (kuliner.searchQuery.isEmpty && kuliner.selectedKategori == 'Semua') ...[
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Text(
                    'Rekomendasi Tempat Makan',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: AppColors.charcoalText,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  height: 170,
                  child: kuliner.rekomendasi.isEmpty
                      ? const Center(child: Text('Belum ada rekomendasi.'))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          scrollDirection: Axis.horizontal,
                          itemCount: kuliner.rekomendasi.length,
                          itemBuilder: (context, idx) {
                            final tm = kuliner.rekomendasi[idx];
                            return RekomendasiCard(
                              tempat: tm,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => DetailTempatScreen(tempatId: tm.id),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
                const SizedBox(height: 16),
              ],

              // Header Vertical List
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Daftar Tempat Makan',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.charcoalText,
                      ),
                    ),
                    Text(
                      '${kuliner.filteredTempat.length} tempat',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.mutedGreyText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Vertical List
              if (kuliner.filteredTempat.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      const Icon(Icons.search_off, size: 48, color: AppColors.mutedGreyText),
                      const SizedBox(height: 8),
                      Text(
                        kuliner.searchQuery.isNotEmpty
                            ? 'Tidak ada tempat makan yang sesuai dengan "${kuliner.searchQuery}".'
                            : 'Belum ada tempat makan yang disetujui.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: AppColors.mutedGreyText),
                      ),
                    ],
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: kuliner.filteredTempat.length,
                  separatorBuilder: (_, __) => const Divider(
                    color: AppColors.dividerGrey,
                    height: 1,
                    indent: 16,
                    endIndent: 16,
                  ),
                  itemBuilder: (context, index) {
                    final tm = kuliner.filteredTempat[index];
                    return TempatMakanListItem(
                      tempat: tm,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailTempatScreen(tempatId: tm.id),
                          ),
                        );
                      },
                    );
                  },
                ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}
