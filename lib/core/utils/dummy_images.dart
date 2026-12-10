/// Kumpulan URL foto dummy kuliner beresolusi optimal untuk tempat makan dan ulasan
/// sehingga seluruh antarmuka tampil menarik dan tidak kosong.
class DummyImages {
  DummyImages._();

  // Foto Kuliner Sampit Seed
  static const String youNeedBakso =
      'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=600&auto=format&fit=crop&q=80';
  static const String macaronKu =
      'https://images.unsplash.com/photo-1569864358642-9d1684040f43?w=600&auto=format&fit=crop&q=80';
  static const String pecelLeleBuWijo =
      'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=600&auto=format&fit=crop&q=80';
  static const String buburAyamLydia =
      'https://images.unsplash.com/photo-1541544741938-0af808871cc0?w=600&auto=format&fit=crop&q=80';
  static const String nanasMaduku =
      'https://images.unsplash.com/photo-1550258987-190a2d41a8ba?w=600&auto=format&fit=crop&q=80';
  static const String kopiRotiCorner =
      'https://images.unsplash.com/photo-1501339847302-ac426a4a7cbb?w=600&auto=format&fit=crop&q=80';
  static const String ikanBakarMentaya =
      'https://images.unsplash.com/photo-1534422298391-e4f8c172dddb?w=600&auto=format&fit=crop&q=80';

  // Foto Dummy Tambahan untuk Tempat Makan Baru berdasarkan Kategori
  static String getDummyByKategori(String kategori) {
    switch (kategori) {
      case 'Mie & Bakso':
        return 'https://images.unsplash.com/photo-1582878826629-29b7ad1cdc43?w=600&auto=format&fit=crop&q=80';
      case 'Nasi & Lauk':
        return 'https://images.unsplash.com/photo-1512058564366-18510be2db19?w=600&auto=format&fit=crop&q=80';
      case 'Kafe & Kopi':
        return 'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=600&auto=format&fit=crop&q=80';
      case 'Camilan & Dessert':
        return 'https://images.unsplash.com/photo-1551024709-8f23befc6f87?w=600&auto=format&fit=crop&q=80';
      default:
        return 'https://images.unsplash.com/photo-1555396273-367ea4eb4db5?w=600&auto=format&fit=crop&q=80';
    }
  }

  // Foto Dummy Ulasan Pelanggan
  static const String reviewBakso =
      'https://images.unsplash.com/photo-1569718212165-3a8278d5f624?w=400&auto=format&fit=crop&q=70';
  static const String reviewMacaron =
      'https://images.unsplash.com/photo-1558961363-fa8fdf82db35?w=400&auto=format&fit=crop&q=70';
  static const String reviewKopi =
      'https://images.unsplash.com/photo-1514432324607-a09d9b4aefdd?w=400&auto=format&fit=crop&q=70';
  static const String reviewPecel =
      'https://images.unsplash.com/photo-1546069901-ba9599a7e63c?w=400&auto=format&fit=crop&q=70';
  static const String reviewBubur =
      'https://images.unsplash.com/photo-1541544741938-0af808871cc0?w=400&auto=format&fit=crop&q=70';
}
