import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/app_scroll_behavior.dart';
import 'services/local_storage_service.dart';
import 'providers/auth_provider.dart';
import 'providers/kuliner_provider.dart';
import 'screens/auth/login_screen.dart';
import 'screens/user/user_home_screen.dart';
import 'screens/admin/admin_main_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi local storage & seed data
  final storageService = LocalStorageService();
  await storageService.init();

  runApp(CornerRateApp(storageService: storageService));
}

class CornerRateApp extends StatelessWidget {
  final LocalStorageService storageService;

  const CornerRateApp({super.key, required this.storageService});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(storageService)..checkSession(),
        ),
        ChangeNotifierProvider(
          create: (_) => KulinerProvider(storageService)..loadAll(),
        ),
      ],
      child: MaterialApp(
        title: 'CornerRate',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        scrollBehavior: const AppScrollBehavior(),
        home: const AuthWrapper(),
      ),
    );
  }
}

/// Widget pembungkus yang mengarahkan ke halaman sesuai status login & peran.
class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();

    // Belum login → LoginScreen
    if (!auth.isLoggedIn) {
      return const LoginScreen();
    }

    // Sudah login → arahkan berdasarkan peran
    if (auth.isAdmin) {
      return const AdminMainScreen();
    }

    // Pengguna biasa → UserHomeScreen
    return const UserHomeScreen();
  }
}
