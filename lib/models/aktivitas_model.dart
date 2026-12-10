/// Model log aktivitas sistem.
class AktivitasModel {
  final String id;
  final String deskripsi;
  final DateTime tanggal;

  AktivitasModel({
    required this.id,
    required this.deskripsi,
    DateTime? tanggal,
  }) : tanggal = tanggal ?? DateTime.now();

  factory AktivitasModel.fromJson(Map<String, dynamic> json) {
    return AktivitasModel(
      id: json['id'] as String,
      deskripsi: json['deskripsi'] as String,
      tanggal: json['tanggal'] != null
          ? DateTime.parse(json['tanggal'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'deskripsi': deskripsi,
      'tanggal': tanggal.toIso8601String(),
    };
  }
}
