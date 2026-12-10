/// Model pengguna (TB01_users).
class UserModel {
  final String uid;
  final String nama;
  final String email;
  final String password;
  final String peran; // 'pengguna' | 'admin'
  final DateTime tanggalDaftar;

  UserModel({
    required this.uid,
    required this.nama,
    required this.email,
    required this.password,
    this.peran = 'pengguna',
    DateTime? tanggalDaftar,
  }) : tanggalDaftar = tanggalDaftar ?? DateTime.now();

  /// Buat instance dari JSON map.
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      uid: json['uid'] as String,
      nama: json['nama'] as String,
      email: json['email'] as String,
      password: json['password'] as String,
      peran: json['peran'] as String? ?? 'pengguna',
      tanggalDaftar: json['tanggal_daftar'] != null
          ? DateTime.parse(json['tanggal_daftar'] as String)
          : DateTime.now(),
    );
  }

  /// Serialisasi ke JSON map.
  Map<String, dynamic> toJson() {
    return {
      'uid': uid,
      'nama': nama,
      'email': email,
      'password': password,
      'peran': peran,
      'tanggal_daftar': tanggalDaftar.toIso8601String(),
    };
  }

  /// Buat salinan dengan field tertentu diubah.
  UserModel copyWith({
    String? uid,
    String? nama,
    String? email,
    String? password,
    String? peran,
    DateTime? tanggalDaftar,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      nama: nama ?? this.nama,
      email: email ?? this.email,
      password: password ?? this.password,
      peran: peran ?? this.peran,
      tanggalDaftar: tanggalDaftar ?? this.tanggalDaftar,
    );
  }
}
