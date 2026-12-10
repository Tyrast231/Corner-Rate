import 'package:flutter/foundation.dart';
import '../models/user_model.dart';
import '../models/aktivitas_model.dart';
import '../services/local_storage_service.dart';

/// Provider autentikasi: login, register, logout, cek sesi.
class AuthProvider extends ChangeNotifier {
  final LocalStorageService _storage;

  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider(this._storage);

  // ─── GETTERS ────────────────────────────────────────────

  UserModel? get currentUser => _currentUser;
  bool get isLoggedIn => _currentUser != null;
  bool get isAdmin => _currentUser?.peran == 'admin';
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  // ─── INIT (cek sesi aktif) ──────────────────────────────

  Future<void> checkSession() async {
    final uid = await _storage.getCurrentUserId();
    if (uid != null) {
      _currentUser = await _storage.getUserByUid(uid);
    }
    notifyListeners();
  }

  // ─── LOGIN ──────────────────────────────────────────────

  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = await _storage.getUserByEmail(email.trim());

      if (user == null) {
        _errorMessage = 'Akun dengan email tersebut tidak ditemukan.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      if (user.password != password) {
        _errorMessage = 'Password salah. Silakan coba lagi.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      _currentUser = user;
      await _storage.setCurrentUserId(user.uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── REGISTER ───────────────────────────────────────────

  Future<bool> register({
    required String nama,
    required String email,
    required String password,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Validasi email sudah terdaftar
      final existing = await _storage.getUserByEmail(email.trim());
      if (existing != null) {
        _errorMessage = 'Email sudah terdaftar. Silakan gunakan email lain.';
        _isLoading = false;
        notifyListeners();
        return false;
      }

      // Buat user baru (selalu peran 'pengguna')
      final newUser = UserModel(
        uid: 'user-${DateTime.now().millisecondsSinceEpoch}',
        nama: nama.trim(),
        email: email.trim().toLowerCase(),
        password: password,
        peran: 'pengguna',
      );

      await _storage.addUser(newUser);

      // Catat aktivitas
      await _storage.addAktivitas(AktivitasModel(
        id: 'ak-${DateTime.now().millisecondsSinceEpoch}',
        deskripsi: '${newUser.nama} mendaftar sebagai pengguna baru.',
      ));

      // Langsung login setelah register
      _currentUser = newUser;
      await _storage.setCurrentUserId(newUser.uid);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = 'Terjadi kesalahan: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ─── LOGOUT ─────────────────────────────────────────────

  Future<void> logout() async {
    _currentUser = null;
    _errorMessage = null;
    await _storage.setCurrentUserId(null);
    notifyListeners();
  }

  /// Bersihkan pesan error.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
