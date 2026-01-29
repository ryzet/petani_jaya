/// Model untuk data biaya pertanian
class Biaya {
  int? id;
  int tamanId; // FK ke tabel Tanaman
  String jenisBiaya; // pupuk, pestisida, upah, dll
  String deskripsi;
  double jumlah; // jumlah barang (kg, liter, dll)
  String satuan; // kg, liter, butir, dll
  double harga; // harga satuan
  DateTime tanggal;
  String catatan;

  Biaya({
    this.id,
    required this.tamanId,
    required this.jenisBiaya,
    this.deskripsi = '',
    required this.jumlah,
    this.satuan = 'kg',
    required this.harga,
    required this.tanggal,
    this.catatan = '',
  });

  /// Hitung total biaya (jumlah x harga)
  double totalBiaya() {
    return jumlah * harga;
  }

  /// Konversi ke Map untuk database
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taman_id': tamanId,
      'jenis_biaya': jenisBiaya,
      'deskripsi': deskripsi,
      'jumlah': jumlah,
      'satuan': satuan,
      'harga': harga,
      'tanggal': tanggal.toIso8601String(),
      'catatan': catatan,
    };
  }

  /// Buat object dari Map database
  factory Biaya.fromMap(Map<String, dynamic> map) {
    return Biaya(
      id: map['id'],
      tamanId: map['taman_id'],
      jenisBiaya: map['jenis_biaya'],
      deskripsi: map['deskripsi'] ?? '',
      jumlah: map['jumlah'],
      satuan: map['satuan'] ?? 'kg',
      harga: map['harga'],
      tanggal: DateTime.parse(map['tanggal']),
      catatan: map['catatan'] ?? '',
    );
  }
}
