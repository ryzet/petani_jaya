// ============================================================================
// CONTOH KODE UNTUK PEMBELAJARAN - Petani Jaya App
// ============================================================================

// File ini berisi contoh-contoh kode untuk memahami cara kerja aplikasi
// Gunakan sebagai referensi untuk belajar dan mengembangkan fitur lain

// ============================================================================
// 1. CONTOH MODEL DATA - models/tanaman.dart
// ============================================================================

/*
class Tanaman {
  int? id;
  String jenisTanaman;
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

  // Method: Hitung estimasi panen otomatis
  void hitungEstimasiPanen() {
    int hariPanen = _getHariPanen(jenisTanaman);
    estimasiPanen = tanggalTanam.add(Duration(days: hariPanen));
  }

  // Konversi ke Map untuk menyimpan ke database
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

  // Buat object dari Map database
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
*/

// ============================================================================
// 2. CONTOH DATABASE SERVICE - services/database_service.dart
// ============================================================================

/*
class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  static Database? _database;

  // Singleton pattern - hanya ada satu instance database
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  // Inisialisasi database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'petani_jaya.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  // Contoh: Insert data tanaman
  Future<int> insertTanaman(Tanaman tanaman) async {
    final db = await database;
    return db.insert('tanaman', tanaman.toMap());
  }

  // Contoh: Get all tanaman
  Future<List<Tanaman>> getAllTanaman() async {
    final db = await database;
    final maps = await db.query('tanaman', orderBy: 'id DESC');
    return List.generate(maps.length, (i) => Tanaman.fromMap(maps[i]));
  }

  // Contoh: Hitung total biaya dengan raw query
  Future<double> getTotalBiaya(int tamanId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(jumlah * harga) as total FROM biaya WHERE taman_id = ?',
      [tamanId],
    );
    if (result.isNotEmpty && result[0]['total'] != null) {
      return result[0]['total'] as double;
    }
    return 0.0;
  }

  // Contoh: Hitung untung/rugi
  Future<Map<String, dynamic>> hitungUntungRugi(int tamanId) async {
    final totalBiaya = await getTotalBiaya(tamanId);
    final totalPendapatan = await getTotalPendapatan(tamanId);
    final untungRugi = totalPendapatan - totalBiaya;

    return {
      'total_biaya': totalBiaya,
      'total_pendapatan': totalPendapatan,
      'untung_rugi': untungRugi,
      'status': untungRugi >= 0 ? 'UNTUNG' : 'RUGI',
    };
  }
}
*/

// ============================================================================
// 3. CONTOH FORM INPUT - screens/input_tanaman_screen.dart
// ============================================================================

/*
class InputTanamanScreen extends StatefulWidget {
  const InputTanamanScreen({super.key});

  @override
  State<InputTanamanScreen> createState() => _InputTanamanScreenState();
}

class _InputTanamanScreenState extends State<InputTanamanScreen> {
  // Controllers untuk input text
  late TextEditingController _jenisTanamanController;
  late DateTime _selectedDate;
  final DatabaseService _dbService = DatabaseService();

  @override
  void initState() {
    super.initState();
    _jenisTanamanController = TextEditingController();
    _selectedDate = DateTime.now();
  }

  // Fungsi untuk membuka date picker
  Future<void> _selectDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  // Fungsi untuk menyimpan data tanaman
  Future<void> _saveTanaman() async {
    if (_jenisTanamanController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Jenis tanaman tidak boleh kosong')),
      );
      return;
    }

    try {
      // Buat object tanaman
      final tanaman = Tanaman(
        jenisTanaman: _jenisTanamanController.text,
        tanggalTanam: _selectedDate,
      );

      // Hitung estimasi panen
      tanaman.hitungEstimasiPanen();

      // Simpan ke database
      await _dbService.insertTanaman(tanaman);

      // Tampilkan notifikasi
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data tanaman berhasil disimpan')),
      );

      // Kembali ke halaman sebelumnya
      Navigator.pop(context, true);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Catat Tanaman')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Input Jenis Tanaman
            TextField(
              controller: _jenisTanamanController,
              decoration: InputDecoration(
                labelText: 'Jenis Tanaman',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Tombol Pilih Tanggal
            ElevatedButton(
              onPressed: () => _selectDate(context),
              child: Text('Pilih Tanggal Tanam'),
            ),
            const SizedBox(height: 20),

            // Tombol Simpan
            ElevatedButton(
              onPressed: _saveTanaman,
              child: const Text('Simpan'),
            ),
          ],
        ),
      ),
    );
  }
}
*/

// ============================================================================
// 4. CONTOH PERHITUNGAN UNTUNG/RUGI
// ============================================================================

/*
// Algoritma perhitungan untung/rugi:

PSEUDOCODE:
```
FUNCTION hitungUntungRugi(tamanId):
  1. Ambil semua biaya untuk tamanId
  2. Hitung total biaya = SUM(jumlah × harga) dari semua biaya
  
  3. Ambil semua hasil panen untuk tamanId
  4. Hitung total pendapatan = SUM(jumlah_kg × harga_per_kg) dari semua panen
  
  5. Hitung untung/rugi = total_pendapatan - total_biaya
  
  6. Tentukan status:
     - Jika untung_rugi > 0 → STATUS = "UNTUNG"
     - Jika untung_rugi < 0 → STATUS = "RUGI"
     - Jika untung_rugi = 0 → STATUS = "NETRAL"
  
  7. Return {total_biaya, total_pendapatan, untung_rugi, status}
END FUNCTION
```

CONTOH KASUS:
```
Tanaman: Padi (ID=1)
Tanggal tanam: 1 Januari 2025

BIAYA:
- Pupuk Urea: 50 kg × Rp 5,000 = Rp 250,000
- Pestisida: 5 liter × Rp 40,000 = Rp 200,000
- Upah tenaga kerja: 10 orang × Rp 100,000 = Rp 1,000,000
TOTAL BIAYA = Rp 1,450,000

HASIL PANEN (120 hari kemudian):
- Hasil panen: 500 kg × Rp 8,000 = Rp 4,000,000
TOTAL PENDAPATAN = Rp 4,000,000

PERHITUNGAN:
Untung/Rugi = Rp 4,000,000 - Rp 1,450,000 = Rp 2,550,000
Status = "UNTUNG"
```

Dart Implementation:
```dart
double totalBiaya = 0;
double totalPendapatan = 0;

// Hitung total biaya
for (Biaya b in biayaList) {
  totalBiaya += b.jumlah * b.harga;
}

// Hitung total pendapatan
for (Panen p in panenList) {
  totalPendapatan += p.jumlahHasilKg * p.hargaPerKg;
}

// Hitung untung/rugi
double untungRugi = totalPendapatan - totalBiaya;

// Tentukan status
String status = untungRugi > 0 ? 'UNTUNG' : (untungRugi < 0 ? 'RUGI' : 'NETRAL');
```
*/

// ============================================================================
// 5. CONTOH LAPORAN - screens/laporan_screen.dart
// ============================================================================

/*
// Struktur halaman laporan:

Widget buildLaporanCard(Tanaman tanaman) {
  return Card(
    child: FutureBuilder<Map<String, dynamic>>(
      future: dbService.hitungUntungRugi(tanaman.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return CircularProgressIndicator();
        }
        
        final data = snapshot.data;
        final totalBiaya = data['total_biaya'];
        final totalPendapatan = data['total_pendapatan'];
        final untungRugi = data['untung_rugi'];
        final status = data['status'];
        
        return Column(
          children: [
            Text('Tanaman: ${tanaman.jenisTanaman}'),
            SizedBox(height: 10),
            
            // Baris 1: Total Biaya
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Biaya'),
                Text('Rp ${formatCurrency(totalBiaya)}'),
              ],
            ),
            
            // Baris 2: Total Pendapatan
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Total Pendapatan'),
                Text('Rp ${formatCurrency(totalPendapatan)}'),
              ],
            ),
            
            Divider(),
            
            // Baris 3: Untung/Rugi dengan highlight warna
            Container(
              padding: EdgeInsets.all(15),
              color: status == 'UNTUNG' ? Colors.green[50] : Colors.red[50],
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('$status', style: TextStyle(fontWeight: FontWeight.bold)),
                  Text(
                    'Rp ${formatCurrency(untungRugi)}',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: status == 'UNTUNG' ? Colors.green : Colors.red,
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}
*/

// ============================================================================
// 6. TIPS & BEST PRACTICES
// ============================================================================

/*
TIPS UNTUK MAHASISWA:

1. SINGLETON PATTERN (DatabaseService)
   - DatabaseService menggunakan singleton pattern
   - Hanya ada satu instance database untuk seluruh aplikasi
   - Ini menghemat memory dan mencegah duplikasi connection

2. ASYNC/AWAIT (Handle Database Operations)
   - Semua operasi database adalah async
   - Gunakan async/await untuk menunggu hasil
   - Hindari blocking UI thread

3. FUTURES & FUTURE BUILDER (UI Rendering)
   - FutureBuilder membantu render UI berdasarkan Future
   - Otomatis handle loading, error, dan success state
   - Lebih clean dibanding setState untuk async operations

4. ERROR HANDLING
   - Selalu wrap database operations dengan try-catch
   - Tampilkan SnackBar untuk user feedback
   - Log errors untuk debugging

5. MODEL-VIEW-CONTROLLER (MVC PATTERN)
   - Models: Tanaman, Biaya, Panen (data structure)
   - Services: DatabaseService (business logic)
   - Screens: UI components (presentation layer)
   - Ini membuat code lebih organized dan maintainable

6. FOREIGN KEYS (Database Relationship)
   - Tabel biaya dan panen memiliki taman_id
   - taman_id adalah foreign key yang refer ke tanaman.id
   - Ini menjaga integritas data dan hubungan antar tabel

7. DROPDOWN & DATE PICKER
   - Gunakan DropdownButtonFormField untuk pilihan fixed
   - Gunakan showDatePicker untuk input tanggal
   - Ini lebih user-friendly daripada text input langsung

8. FORMATTING CURRENCY
   - Gunakan NumberFormat('intl') untuk format rupiah
   - Contoh: Rp 1,234,567 (lebih readable)
   - Jangan hardcode format di setiap tempat

9. STATE MANAGEMENT
   - App ini menggunakan setState (simple)
   - Untuk app yang lebih kompleks, gunakan Provider, Riverpod, atau BLoC
   - setState cukup untuk application level kecil-menengah

10. TESTING (Saat Development)
    - Test model conversion: toMap() dan fromMap()
    - Test database operations: insert, get, update, delete
    - Test calculation: hitungUntungRugi()
    - Test UI dengan widget_test.dart

11. NAVIGATION
    - Gunakan Navigator.push() untuk pindah halaman
    - Gunakan Navigator.pop() untuk kembali
    - Pass data dengan constructor atau pop dengan return value

12. SNACKBAR & DIALOGS
    - SnackBar: Notifikasi cepat (konfirmasi, error)
    - AlertDialog: Konfirmasi penting (delete, cancel)
    - User experience lebih baik dengan feedback yang jelas

*/

// ============================================================================
// 7. CONTOH QUERY DATABASE YANG SERING DIGUNAKAN
// ============================================================================

/*
// 1. Ambil semua tanaman yang belum dipanen
SELECT * FROM tanaman WHERE sudah_panen = 0;

// 2. Hitung total biaya per tanaman
SELECT taman_id, SUM(jumlah * harga) as total_biaya 
FROM biaya 
GROUP BY taman_id;

// 3. Hitung total pendapatan per tanaman
SELECT taman_id, SUM(jumlah_hasil_kg * harga_per_kg) as total_pendapatan 
FROM panen 
GROUP BY taman_id;

// 4. Join: Ambil tanaman beserta total biayanya
SELECT t.id, t.jenis_tanaman, COALESCE(SUM(b.jumlah * b.harga), 0) as total_biaya
FROM tanaman t
LEFT JOIN biaya b ON t.id = b.taman_id
GROUP BY t.id;

// 5. Ambil tanaman dengan estimasi panen paling dekat
SELECT * FROM tanaman 
ORDER BY estimasi_panen ASC 
LIMIT 1;

// 6. Hitung berapa hari lagi panen
SELECT id, jenis_tanaman, estimasi_panen,
       CAST((julianday(estimasi_panen) - julianday('now')) as INTEGER) as hari_lagi
FROM tanaman
ORDER BY hari_lagi ASC;
*/

print('🌾 Petani Jaya - Contoh Kode Pembelajaran');
print('Gunakan file ini sebagai referensi untuk memahami aplikasi');
