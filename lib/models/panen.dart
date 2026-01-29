/// Model untuk data hasil panen
class Panen {
  int? id;
  int tamanId; // FK ke tabel Tanaman
  DateTime tanggalPanen;
  double jumlahHasilKg; // hasil panen dalam kg
  double hargaPerKg; // harga jual per kg
  String catatan;

  Panen({
    this.id,
    required this.tamanId,
    required this.tanggalPanen,
    required this.jumlahHasilKg,
    required this.hargaPerKg,
    this.catatan = '',
  });

  /// Hitung total pendapatan (jumlah x harga)
  double totalPendapatan() {
    return jumlahHasilKg * hargaPerKg;
  }

  /// Konversi ke Map untuk database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taman_id': tamanId,
      'tanggal_panen': tanggalPanen.toIso8601String(),
      'jumlah_hasil_kg': jumlahHasilKg,
      'harga_per_kg': hargaPerKg,
      'catatan': catatan,
    };
  }

  /// Buat object dari Map database
  factory Panen.fromMap(Map<String, dynamic> map) {
    return Panen(
      id: map['id'],
      tamanId: map['taman_id'],
      tanggalPanen: DateTime.parse(map['tanggal_panen']),
      jumlahHasilKg: map['jumlah_hasil_kg'],
      hargaPerKg: map['harga_per_kg'],
      catatan: map['catatan'] ?? '',
    );
  }
}
