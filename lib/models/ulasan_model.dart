/// Model ulasan (TB03_ulasan).
/// Sistem rating dibagi menjadi 3: Rasa Makanan, Servis, dan Rasio Harga.
class UlasanModel {
  final String id;
  final String tempatId;
  final String uid;
  final String namaPengguna;
  final int ratingRasa; // 1..5
  final int ratingServis; // 1..5
  final int ratingHarga; // 1..5
  final int rating; // rata-rata pembulatan 1..5 untuk kompatibilitas tampilan
  final String teks; // opsional
  final String fotoUrl; // opsional foto ulasan (Base64 atau URL)
  final DateTime tanggal;

  UlasanModel({
    required this.id,
    required this.tempatId,
    required this.uid,
    required this.namaPengguna,
    required this.ratingRasa,
    required this.ratingServis,
    required this.ratingHarga,
    int? rating,
    this.teks = '',
    this.fotoUrl = '',
    DateTime? tanggal,
  })  : rating = rating ??
            (((ratingRasa + ratingServis + ratingHarga) / 3.0).round()),
        tanggal = tanggal ?? DateTime.now();

  double get ratingRataRataDetail =>
      (ratingRasa + ratingServis + ratingHarga) / 3.0;

  factory UlasanModel.fromJson(Map<String, dynamic> json) {
    final rasa = json['rating_rasa'] as int? ?? json['rating'] as int? ?? 5;
    final servis = json['rating_servis'] as int? ?? json['rating'] as int? ?? 5;
    final harga = json['rating_harga'] as int? ?? json['rating'] as int? ?? 5;
    final overall = json['rating'] as int? ?? (((rasa + servis + harga) / 3.0).round());

    return UlasanModel(
      id: json['id'] as String,
      tempatId: json['tempat_id'] as String,
      uid: json['uid'] as String,
      namaPengguna: json['nama_pengguna'] as String,
      ratingRasa: rasa,
      ratingServis: servis,
      ratingHarga: harga,
      rating: overall,
      teks: json['teks'] as String? ?? '',
      fotoUrl: json['foto_url'] as String? ?? '',
      tanggal: json['tanggal'] != null
          ? DateTime.parse(json['tanggal'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'tempat_id': tempatId,
      'uid': uid,
      'nama_pengguna': namaPengguna,
      'rating_rasa': ratingRasa,
      'rating_servis': ratingServis,
      'rating_harga': ratingHarga,
      'rating': rating,
      'teks': teks,
      'foto_url': fotoUrl,
      'tanggal': tanggal.toIso8601String(),
    };
  }

  UlasanModel copyWith({
    String? id,
    String? tempatId,
    String? uid,
    String? namaPengguna,
    int? ratingRasa,
    int? ratingServis,
    int? ratingHarga,
    int? rating,
    String? teks,
    String? fotoUrl,
    DateTime? tanggal,
  }) {
    return UlasanModel(
      id: id ?? this.id,
      tempatId: tempatId ?? this.tempatId,
      uid: uid ?? this.uid,
      namaPengguna: namaPengguna ?? this.namaPengguna,
      ratingRasa: ratingRasa ?? this.ratingRasa,
      ratingServis: ratingServis ?? this.ratingServis,
      ratingHarga: ratingHarga ?? this.ratingHarga,
      rating: rating ?? this.rating,
      teks: teks ?? this.teks,
      fotoUrl: fotoUrl ?? this.fotoUrl,
      tanggal: tanggal ?? this.tanggal,
    );
  }
}
