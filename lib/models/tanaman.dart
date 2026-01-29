/// Model untuk data tanaman yang ditanam
class Tanaman {
  int? id;
  String jenisTanaman; // padi, jagung, dll
  DateTime tanggalTanam;
  DateTime? estimasiPanen;
  String catatan;
  bool sudahPanen;

  Tanaman({
    this.id,
    required this.jenisTanaman,
    required this.tanggalTanam,
    this.estimasiPanen,
    this.catatan = '',
    this.sudahPanen = false,
  });

  /// Hitung estimasi panen berdasarkan jenis tanaman
  void hitungEstimasiPanen() {
    int hariPanen = _getHariPanen(jenisTanaman);
    estimasiPanen = tanggalTanam.add(Duration(days: hariPanen));
  }

  /// Aturan sederhana untuk durasi panen per jenis tanaman (dalam hari)
  int _getHariPanen(String jenis) {
    final jenisBersih = jenis.toLowerCase().trim();

    if (jenisBersih.contains('padi')) return 110;
    if (jenisBersih.contains('jagung')) return 90;
    if (jenisBersih.contains('cabai')) return 120;
    if (jenisBersih.contains('tomat')) return 70;
    if (jenisBersih.contains('bayam')) return 45;
    if (jenisBersih.contains('bawang')) return 100;

    // Default 60 hari jika tidak cocok
    return 60;
  }

  /// Konversi ke Map untuk database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'jenis_tanaman': jenisTanaman,
      'tanggal_tanam': tanggalTanam.toIso8601String(),
      'estimasi_panen': estimasiPanen?.toIso8601String(),
      'catatan': catatan,
      'sudah_panen': sudahPanen ? 1 : 0,
    };
  }

  /// Buat object dari Map database
  factory Tanaman.fromMap(Map<String, dynamic> map) {
    return Tanaman(
      id: map['id'],
      jenisTanaman: map['jenis_tanaman'],
      tanggalTanam: DateTime.parse(map['tanggal_tanam']),
      estimasiPanen: map['estimasi_panen'] != null
          ? DateTime.parse(map['estimasi_panen'])
          : null,
      catatan: map['catatan'] ?? '',
      sudahPanen: map['sudah_panen'] == 1,
    );
  }
}
