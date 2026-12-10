import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/kuliner_provider.dart';
import '../../widgets/corner_rate_logo.dart';
import 'tabs/admin_statistik_tab.dart';
import 'tabs/admin_kelola_data_tab.dart';
import 'tabs/admin_verifikasi_tab.dart';

class AdminMainScreen extends StatefulWidget {
  const AdminMainScreen({super.key});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<KulinerProvider>().loadAll();
    });
  }

  void _showLogoutDialog() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari Akun Admin'),
        content: const Text('Apakah Anda yakin ingin keluar dari Mode Admin?'),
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
    final kuliner = context.watch<KulinerProvider>();
    final pendingCount = kuliner.tempatMenunggu.length;

    final List<Widget> pages = [
      AdminStatistikTab(
        onNavigateToVerifikasi: () {
          setState(() => _currentIndex = 2);
        },
      ),
      const AdminKelolaDataTab(),
      const AdminVerifikasiTab(),
      const SizedBox.shrink(), // placeholder untuk Tab Keluar
    ];

    // Cek apakah layar berukuran tablet landscape / desktop lebar (>= 720px)
    final isSideNavigation = MediaQuery.of(context).size.width >= 720;

    if (isSideNavigation) {
      // ─── TAMPILAN TABLET LANDSCAPE: SIDEBAR / NAVIGATION RAIL ───
      return Scaffold(
        appBar: AppBar(
          title: const CornerRateLogo(fontSize: 22),
          actions: [
            Container(
              margin: const EdgeInsets.only(right: 16),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.admin_panel_settings,
                    color: AppColors.primaryOrange,
                    size: 18,
                  ),
                  SizedBox(width: 6),
                  Text(
                    'Mode Admin (Tablet)',
                    style: TextStyle(
                      color: AppColors.primaryOrange,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: _currentIndex,
              onDestinationSelected: (index) {
                if (index == 3) {
                  _showLogoutDialog();
                } else {
                  setState(() => _currentIndex = index);
                }
              },
              backgroundColor: AppColors.white,
              selectedIconTheme: const IconThemeData(color: AppColors.primaryOrange),
              unselectedIconTheme: const IconThemeData(color: AppColors.mutedGreyText),
              selectedLabelTextStyle: const TextStyle(
                color: AppColors.primaryOrange,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
              unselectedLabelTextStyle: const TextStyle(
                color: AppColors.mutedGreyText,
                fontSize: 12,
              ),
              labelType: NavigationRailLabelType.all,
              destinations: [
                const NavigationRailDestination(
                  icon: Icon(Icons.bar_chart_outlined),
                  selectedIcon: Icon(Icons.bar_chart),
                  label: Text('Statistik'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.folder_outlined),
                  selectedIcon: Icon(Icons.folder),
                  label: Text('Kelola Data'),
                ),
                NavigationRailDestination(
                  icon: pendingCount > 0
                      ? Badge(
                          label: Text('$pendingCount'),
                          backgroundColor: AppColors.errorRed,
                          child: const Icon(Icons.fact_check_outlined),
                        )
                      : const Icon(Icons.fact_check_outlined),
                  selectedIcon: pendingCount > 0
                      ? Badge(
                          label: Text('$pendingCount'),
                          backgroundColor: AppColors.errorRed,
                          child: const Icon(Icons.fact_check),
                        )
                      : const Icon(Icons.fact_check),
                  label: const Text('Verifikasi'),
                ),
                const NavigationRailDestination(
                  icon: Icon(Icons.logout, color: AppColors.errorRed),
                  label: Text('Keluar', style: TextStyle(color: AppColors.errorRed)),
                ),
              ],
            ),
            const VerticalDivider(width: 1, thickness: 1, color: AppColors.dividerGrey),
            Expanded(child: pages[_currentIndex]),
          ],
        ),
      );
    }

    // ─── TAMPILAN MOBILE / PORTRAIT: BOTTOM NAVIGATION BAR ───
    return Scaffold(
      appBar: AppBar(
        title: const CornerRateLogo(fontSize: 20),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.admin_panel_settings,
                  color: AppColors.primaryOrange,
                  size: 16,
                ),
                SizedBox(width: 4),
                Text(
                  'Mode Admin',
                  style: TextStyle(
                    color: AppColors.primaryOrange,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: pages[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: AppColors.primaryOrange,
        unselectedItemColor: AppColors.mutedGreyText,
        selectedFontSize: 12,
        unselectedFontSize: 12,
        onTap: (index) {
          if (index == 3) {
            _showLogoutDialog();
          } else {
            setState(() => _currentIndex = index);
          }
        },
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Statistik',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.folder_outlined),
            activeIcon: Icon(Icons.folder),
            label: 'Kelola Data',
          ),
          BottomNavigationBarItem(
            icon: pendingCount > 0
                ? Badge(
                    label: Text('$pendingCount'),
                    backgroundColor: AppColors.errorRed,
                    child: const Icon(Icons.fact_check_outlined),
                  )
                : const Icon(Icons.fact_check_outlined),
            activeIcon: pendingCount > 0
                ? Badge(
                    label: Text('$pendingCount'),
                    backgroundColor: AppColors.errorRed,
                    child: const Icon(Icons.fact_check),
                  )
                : const Icon(Icons.fact_check),
            label: 'Verifikasi',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.logout),
            label: 'Keluar',
          ),
        ],
      ),
    );
  }
}
