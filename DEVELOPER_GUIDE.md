# 🔧 Petani Jaya - Developer Guide

Panduan lengkap untuk mahasiswa yang ingin mempelajari dan mengembangkan aplikasi **Petani Jaya**.

## 📚 Daftar Isi

1. [Arsitektur Aplikasi](#arsitektur)
2. [Flow Data](#flow-data)
3. [Implementasi Fitur Baru](#fitur-baru)
4. [Debugging & Testing](#debugging)
5. [Best Practices](#best-practices)
6. [FAQ](#faq)

---

## 🏗️ Arsitektur Aplikasi {#arsitektur}

### Layered Architecture

```
┌─────────────────────────────────────────────┐
│            UI Layer (Screens)               │
│  home_screen, input_tanaman_screen, dll     │
└────────────────┬────────────────────────────┘
                 │
┌────────────────▼────────────────────────────┐
│        Business Logic Layer (Services)      │
│      DatabaseService (CRUD Operations)      │
└────────────────┬────────────────────────────┘
                 │
┌────────────────▼────────────────────────────┐
│      Data Layer (Models & Database)         │
│  Tanaman, Biaya, Panen (Models)            │
│  SQLite Database (Data Persistence)         │
└─────────────────────────────────────────────┘
```

### Penjelasan Setiap Layer

**1. UI Layer (Presentation)**
- Menampilkan data kepada user
- Menerima input dari user
- Mengirim request ke Business Logic Layer
- File: `screens/`

**2. Business Logic Layer (Services)**
- Memproses data
- Melakukan kalkulasi
- Mengatur komunikasi dengan database
- File: `services/database_service.dart`

**3. Data Layer (Models & Storage)**
- Struktur data (Model classes)
- Penyimpanan data (SQLite)
- File: `models/`, database

---

## 🔄 Flow Data {#flow-data}

### Contoh Flow: Menyimpan Data Tanaman

```
User Input
   ↓
InputTanamanScreen (UI)
   ├─ Validate input
   ├─ Create Tanaman object
   ├─ Call hitungEstimasiPanen()
   ↓
DatabaseService.insertTanaman()
   ├─ Convert to Map
   ├─ Execute SQL INSERT
   ↓
SQLite Database
   ├─ Save to disk
   ↓
Return Success/Error
   ↓
Show SnackBar notification
   ↓
Navigator.pop() (back to previous screen)
```

### Contoh Code Flow

```dart
// 1. User mengetik jenis tanaman dan pilih tanggal
// 2. User tap tombol "Simpan Data Tanam"

// 3. Validasi di _saveTanaman()
if (_jenisTanamanController.text.isEmpty) {
  ScaffoldMessenger.of(context).showSnackBar(...);
  return; // Stop jika input kosong
}

// 4. Buat object Tanaman
final tanaman = Tanaman(
  jenisTanaman: _jenisTanamanController.text,
  tanggalTanam: _selectedDate,
  catatan: _catatanController.text,
);

// 5. Hitung estimasi panen
tanaman.hitungEstimasiPanen(); 
// Contoh: Padi (110 hari) → 1 Jan + 110 hari = 21 Apr

// 6. Simpan ke database
await _dbService.insertTanaman(tanaman);
// Di service: db.insert('tanaman', tanaman.toMap())

// 7. Tampilkan notifikasi sukses
ScaffoldMessenger.of(context).showSnackBar(
  const SnackBar(content: Text('Data berhasil disimpan'))
);

// 8. Kembali ke halaman sebelumnya
Navigator.pop(context, true);
```

---

## 🎯 Implementasi Fitur Baru {#fitur-baru}

### Langkah-langkah Menambah Fitur Baru

**Contoh: Menambah fitur "Catat Cuaca"**

#### Step 1: Buat Model (`lib/models/cuaca.dart`)

```dart
class Cuaca {
  int? id;
  int tamanId; // FK ke Tanaman
  DateTime tanggal;
  String kondisi; // Cerah, Mendung, Hujan, dll
  double suhu; // dalam Celsius
  double kelembaban; // dalam persen
  String catatan;

  Cuaca({
    this.id,
    required this.tamanId,
    required this.tanggal,
    required this.kondisi,
    required this.suhu,
    required this.kelembaban,
    this.catatan = '',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'taman_id': tamanId,
      'tanggal': tanggal.toIso8601String(),
      'kondisi': kondisi,
      'suhu': suhu,
      'kelembaban': kelembaban,
      'catatan': catatan,
    };
  }

  factory Cuaca.fromMap(Map<String, dynamic> map) {
    return Cuaca(
      id: map['id'],
      tamanId: map['taman_id'],
      tanggal: DateTime.parse(map['tanggal']),
      kondisi: map['kondisi'],
      suhu: map['suhu'],
      kelembaban: map['kelembaban'],
      catatan: map['catatan'] ?? '',
    );
  }
}
```

#### Step 2: Update Database Service

```dart
// Di DatabaseService._createTables()
await db.execute('''
  CREATE TABLE cuaca (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    taman_id INTEGER NOT NULL,
    tanggal TEXT NOT NULL,
    kondisi TEXT NOT NULL,
    suhu REAL NOT NULL,
    kelembaban REAL NOT NULL,
    catatan TEXT,
    FOREIGN KEY (taman_id) REFERENCES tanaman(id)
  )
''');

// Tambah method di DatabaseService
Future<int> insertCuaca(Cuaca cuaca) async {
  final db = await database;
  return db.insert('cuaca', cuaca.toMap());
}

Future<List<Cuaca>> getCuacaByTamanId(int tamanId) async {
  final db = await database;
  final maps = await db.query(
    'cuaca',
    where: 'taman_id = ?',
    whereArgs: [tamanId],
    orderBy: 'tanggal DESC',
  );
  return List.generate(maps.length, (i) => Cuaca.fromMap(maps[i]));
}
```

#### Step 3: Buat Screen Input

```dart
// File: lib/screens/input_cuaca_screen.dart
class InputCuacaScreen extends StatefulWidget {
  const InputCuacaScreen({super.key});

  @override
  State<InputCuacaScreen> createState() => _InputCuacaScreenState();
}

class _InputCuacaScreenState extends State<InputCuacaScreen> {
  late TextEditingController _suhuController;
  late TextEditingController _kelembabController;
  String _kondisiCuaca = 'cerah';
  Tanaman? _selectedTanaman;
  final DatabaseService _dbService = DatabaseService();
  List<Tanaman> _tamanList = [];

  @override
  void initState() {
    super.initState();
    _suhuController = TextEditingController();
    _kelembabController = TextEditingController();
    _loadTanaman();
  }

  Future<void> _loadTanaman() async {
    final tanaman = await _dbService.getAllTanaman();
    setState(() {
      _tamanList = tanaman;
      if (_tamanList.isNotEmpty) _selectedTanaman = _tamanList[0];
    });
  }

  Future<void> _saveCuaca() async {
    if (_selectedTanaman == null ||
        _suhuController.text.isEmpty ||
        _kelembabController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Isi semua field')),
      );
      return;
    }

    try {
      final cuaca = Cuaca(
        tamanId: _selectedTanaman!.id!,
        tanggal: DateTime.now(),
        kondisi: _kondisiCuaca,
        suhu: double.parse(_suhuController.text),
        kelembaban: double.parse(_kelembabController.text),
      );

      await _dbService.insertCuaca(cuaca);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Data cuaca tersimpan')),
      );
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
      appBar: AppBar(title: const Text('Catat Cuaca')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Input fields here...
            ElevatedButton(
              onPressed: _saveCuaca,
              child: const Text('Simpan Data Cuaca'),
            ),
          ],
        ),
      ),
    );
  }
}
```

#### Step 4: Tambah Menu di Home Screen

```dart
// Di home_screen.dart, tambah button baru

_buildMenuButton(
  context,
  'Catat Cuaca',
  'Kondisi cuaca dan suhu',
  Icons.cloud,
  Colors.lightBlue,
  () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const InputCuacaScreen(),
      ),
    );
  },
),
```

---

## 🐛 Debugging & Testing {#debugging}

### 1. Common Issues & Solutions

**Issue: "flutter: Error database path not found"**
```
Solusi:
- Pastikan dependencies di pubspec.yaml sudah ter-update
- Run: flutter pub get
- Clean build: flutter clean && flutter pub get
```

**Issue: "sqflite table does not exist"**
```
Solusi:
- Database belum ter-create
- Delete app dari emulator/device
- Run ulang aplikasi (akan create database baru)
- Atau: Gunakan: await dbService.deleteDatabase();
```

**Issue: "Another exception was thrown: _CastError"**
```
Solusi:
- Type mismatch saat convert dari Map ke Model
- Check file types di Model class (int, double, String)
- Pastikan data dari database sesuai tipe
```

### 2. Debug Mode

**Print Debug Info**
```dart
// Di DatabaseService
Future<List<Tanaman>> getAllTanaman() async {
  final db = await database;
  final maps = await db.query(tamanTable);
  
  // DEBUG
  debugPrint('Total tanaman: ${maps.length}');
  for (var map in maps) {
    debugPrint('Tanaman: ${map['jenis_tanaman']}');
  }
  
  return List.generate(maps.length, (i) => Tanaman.fromMap(maps[i]));
}
```

**Inspect Database File**
```bash
# Akses database file di device
adb pull /data/data/com.example.petani_jaya/databases/petani_jaya.db ./

# Gunakan SQLite Browser untuk view data
# Download: https://sqlitebrowser.org/
```

### 3. Unit Testing Example

```dart
// File: test/models/tanaman_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:petani_jaya/models/tanaman.dart';

void main() {
  group('Tanaman Model Tests', () {
    test('toMap() should convert to valid map', () {
      final tanaman = Tanaman(
        jenisTanaman: 'padi',
        tanggalTanam: DateTime(2025, 1, 15),
      );

      final map = tanaman.toMap();

      expect(map['jenis_tanaman'], 'padi');
      expect(map['tanggal_tanam'], DateTime(2025, 1, 15).toIso8601String());
    });

    test('hitungEstimasiPanen() should calculate 110 days for padi', () {
      final tanaman = Tanaman(
        jenisTanaman: 'padi',
        tanggalTanam: DateTime(2025, 1, 1),
      );

      tanaman.hitungEstimasiPanen();

      // Padi harus 110 hari
      final expectedDate = DateTime(2025, 1, 1).add(Duration(days: 110));
      expect(tanaman.estimasiPanen, expectedDate);
    });

    test('fromMap() should create object from map', () {
      final map = {
        'id': 1,
        'jenis_tanaman': 'jagung',
        'tanggal_tanam': '2025-01-15T00:00:00.000Z',
        'estimasi_panen': null,
        'catatan': 'Test',
        'sudah_panen': 0,
      };

      final tanaman = Tanaman.fromMap(map);

      expect(tanaman.id, 1);
      expect(tanaman.jenisTanaman, 'jagung');
      expect(tanaman.catatan, 'Test');
    });
  });
}
```

---

## ✅ Best Practices {#best-practices}

### 1. Code Organization
```
✅ GOOD:
lib/
├── models/
│   ├── tanaman.dart    # One model per file
│   ├── biaya.dart
│   └── panen.dart
├── services/
│   └── database_service.dart
└── screens/

❌ BAD:
lib/
├── models.dart         # All models in one file
├── screens.dart        # All screens in one file
└── all_services.dart   # Mixed responsibilities
```

### 2. Naming Conventions

```dart
// ✅ GOOD
class DatabaseService {}
Future<List<Tanaman>> getAllTanaman() {}
final _dbService = DatabaseService();
const String _tableName = 'tanaman';

// ❌ BAD
class databaseService {}
Future<List<Tanaman>> GetAllTanaman() {}
final DBservice = DatabaseService();
const tablename = 'tanaman';
```

### 3. Error Handling

```dart
// ✅ GOOD
try {
  await _dbService.insertTanaman(tanaman);
  ScaffoldMessenger.of(context).showSnackBar(
    const SnackBar(content: Text('Sukses')),
  );
} catch (e) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('Error: $e')),
  );
  debugPrint('Error detail: $e');
}

// ❌ BAD
await _dbService.insertTanaman(tanaman);
// Tidak ada error handling
```

### 4. Widget Reusability

```dart
// ✅ GOOD - Reusable widget
Widget _buildInputField({
  required String label,
  required TextEditingController controller,
  required String hint,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: TextStyle(fontWeight: FontWeight.bold)),
      SizedBox(height: 8),
      TextField(
        controller: controller,
        decoration: InputDecoration(
          hintText: hint,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
      ),
    ],
  );
}

// Usage
_buildInputField(
  label: 'Jenis Tanaman',
  controller: _jenisTanamanController,
  hint: 'Contoh: padi, jagung',
),

// ❌ BAD - Repeated code
Column(
  crossAxisAlignment: CrossAxisAlignment.start,
  children: [
    Text('Jenis Tanaman', style: TextStyle(fontWeight: FontWeight.bold)),
    SizedBox(height: 8),
    TextField(
      controller: _jenisTanamanController,
      decoration: InputDecoration(
        hintText: 'Contoh: padi',
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
  ],
)
// (Diulang berkali-kali di file)
```

### 5. Async/Await vs Callbacks

```dart
// ✅ GOOD - Async/Await (lebih readable)
Future<void> _loadData() async {
  try {
    final tanaman = await _dbService.getAllTanaman();
    setState(() => _tamanList = tanaman);
  } catch (e) {
    debugPrint('Error: $e');
  }
}

// ❌ BAD - Callback hell
_dbService.getAllTanaman().then((tanaman) {
  setState(() {
    _tamanList = tanaman;
  });
}).catchError((e) {
  debugPrint('Error: $e');
});
```

---

## ❓ FAQ {#faq}

**Q: Bagaimana cara backup data?**
A: Saat ini app tidak memiliki fitur backup otomatis. Untuk backup manual:
```bash
adb pull /data/data/com.example.petani_jaya/databases/petani_jaya.db ./backup.db
```

**Q: Bisa sync ke cloud?**
A: Belum. Untuk implementasi, bisa gunakan Firebase Firestore atau REST API dengan backend.

**Q: Bagaimana jika ada data yang salah input?**
A: Buka "Daftar Tanaman", tap Edit, kemudian ubah data. Untuk hapus, tap Hapus.

**Q: Apakah data bisa di-export ke Excel?**
A: Belum. Bisa dikembangkan menggunakan package `excel` atau `csv`.

**Q: Apa itu Foreign Key?**
A: Relasi database. Misal: `biaya.taman_id` merujuk ke `tanaman.id`. Jika tanaman dihapus, biayanya juga harus dihapus.

**Q: Kenapa pakai Singleton Pattern di DatabaseService?**
A: Untuk memastikan hanya ada satu connection ke database. Menghemat memory dan menghindari race condition.

**Q: Bisa pakai Provider untuk state management?**
A: Ya! Sebagai upgrade ke app yang lebih kompleks, bisa mengganti setState dengan Provider atau Riverpod.

---

**Selamat belajar! Jika ada pertanyaan, silakan refer ke dokumentasi Flutter: https://flutter.dev/docs**
