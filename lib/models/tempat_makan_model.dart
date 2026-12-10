/// Model tempat makan (TB02_tempat_makan).
class TempatMakanModel {
  final String id;
  final String nama;
  final String deskripsi;
  final String alamat;
  final String kategori;
  final String jamOperasional;
  final double latitude;
  final double longitude;
  final String fotoUrl; // URL, path aset, atau Base64
  final String status; // 'menunggu' | 'disetujui' | 'ditolak'
  final String pengusulUid;
  final double ratingRataRata;
  final double ratingRasaRataRata;
  final double ratingServisRataRata;
  final double ratingHargaRataRata;
  final int jumlahUlasan;
  final DateTime createdAt;

  TempatMakanModel({
    required this.id,
    required this.nama,
    this.deskripsi = '',
    required this.alamat,
    required this.kategori,
    this.jamOperasional = '',
    this.latitude = -2.5312,
    this.longitude = 112.9496,
    this.fotoUrl = '',
    this.status = 'menunggu',
    this.pengusulUid = '',
    this.ratingRataRata = 0.0,
    this.ratingRasaRataRata = 0.0,
    this.ratingServisRataRata = 0.0,
    this.ratingHargaRataRata = 0.0,
    this.jumlahUlasan = 0,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  factory TempatMakanModel.fromJson(Map<String, dynamic> json) {
    return TempatMakanModel(
      id: json['id'] as String,
      nama: json['nama'] as String,
      deskripsi: json['deskripsi'] as String? ?? '',
      alamat: json['alamat'] as String,
      kategori: json['kategori'] as String,
      jamOperasional: json['jam_operasional'] as String? ?? '',
      latitude: (json['latitude'] as num?)?.toDouble() ?? -2.5312,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 112.9496,
      fotoUrl: json['foto_url'] as String? ?? '',
      status: json['status'] as String? ?? 'menunggu',
      pengusulUid: json['pengusul_uid'] as String? ?? '',
      ratingRataRata:
          (json['rating_rata_rata'] as num?)?.toDouble() ?? 0.0,
      ratingRasaRataRata:
          (json['rating_rasa_rata_rata'] as num?)?.toDouble() ?? 0.0,
      ratingServisRataRata:
          (json['rating_servis_rata_rata'] as num?)?.toDouble() ?? 0.0,
      ratingHargaRataRata:
          (json['rating_harga_rata_rata'] as num?)?.toDouble() ?? 0.0,
      jumlahUlasan: json['jumlah_ulasan'] as int? ?? 0,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama': nama,
      'deskripsi': deskripsi,
      'alamat': alamat,
      'kategori': kategori,
      'jam_operasional': jamOperasional,
      'latitude': latitude,
      'longitude': longitude,
      'foto_url': fotoUrl,
      'status': status,
      'pengusul_uid': pengusulUid,
      'rating_rata_rata': ratingRataRata,
      'rating_rasa_rata_rata': ratingRasaRataRata,
      'rating_servis_rata_rata': ratingServisRataRata,
      'rating_harga_rata_rata': ratingHargaRataRata,
      'jumlah_ulasan': jumlahUlasan,
      'created_at': createdAt.toIso8601String(),
    };
  }

  TempatMakanModel copyWith({
    String? id,
    String? nama,
    String? deskripsi,
    String? alamat,
    String? kategori,
    String? jamOperasional,
    double? latitude,
    double? longitude,
    String? fotoUrl,
    String? status,
    String? pengusulUid,
    double? ratingRataRata,
    double? ratingRasaRataRata,
    double? ratingServisRataRata,
    double? ratingHargaRataRata,
    int? jumlahUlasan,
    DateTime? createdAt,
  }) {
    return TempatMakanModel(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      deskripsi: deskripsi ?? this.deskripsi,
      alamat: alamat ?? this.alamat,
      kategori: kategori ?? this.kategori,
      jamOperasional: jamOperasional ?? this.jamOperasional,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      status: status ?? this.status,
      pengusulUid: pengusulUid ?? this.pengusulUid,
      ratingRataRata: ratingRataRata ?? this.ratingRataRata,
      ratingRasaRataRata: ratingRasaRataRata ?? this.ratingRasaRataRata,
      ratingServisRataRata: ratingServisRataRata ?? this.ratingServisRataRata,
      ratingHargaRataRata: ratingHargaRataRata ?? this.ratingHargaRataRata,
      jumlahUlasan: jumlahUlasan ?? this.jumlahUlasan,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
