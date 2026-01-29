# 🌾 Petani Jaya - Aplikasi Pencatat Aktivitas Pertanian

Aplikasi mobile Flutter untuk membantu petani mencatat dan mengelola aktivitas pertanian mereka dengan mudah.

## 📋 Fitur Utama

1. **Catat Tanaman** 📅
   - Catat tanggal tanam untuk berbagai jenis tanaman
   - Estimasi otomatis tanggal panen berdasarkan jenis tanaman
   - Catatan tambahan untuk setiap tanaman

2. **Catat Biaya** 💰
   - Pencatatan biaya pertanian (pupuk, pestisida, upah, dll)
   - Perhitungan otomatis total biaya
   - Kategori biaya yang fleksibel

3. **Catat Hasil Panen** 🌾
   - Pencatatan jumlah hasil panen (kg)
   - Input harga jual per kg
   - Perhitungan otomatis total pendapatan

4. **Laporan Untung/Rugi** 📊
   - Ringkasan total biaya
   - Total pendapatan dari panen
   - Perhitungan untung/rugi otomatis
   - Detail biaya dan panen per tanaman

5. **Daftar Tanaman** 📑
   - Melihat semua tanaman yang telah dicatat
   - Edit dan hapus data tanaman
   - Status tanaman (sudah panen / belum)

## 📁 Struktur Folder

```
lib/
├── main.dart                 # Entry point aplikasi
├── models/                   # Data models
│   ├── tanaman.dart         # Model untuk data tanaman
│   ├── biaya.dart           # Model untuk data biaya
│   └── panen.dart           # Model untuk data panen
├── services/                 # Business logic & database
│   └── database_service.dart # SQLite database operations
├── screens/                  # Halaman aplikasi
│   ├── home_screen.dart              # Home page dengan menu utama
│   ├── input_tanaman_screen.dart     # Form input tanaman
│   ├── input_biaya_screen.dart       # Form input biaya
│   ├── input_panen_screen.dart       # Form input panen
│   ├── daftar_tanaman_screen.dart    # Daftar semua tanaman
│   └── laporan_screen.dart           # Laporan untung/rugi
└── utils/                    # Utility functions
```

## 🛠️ Teknologi yang Digunakan

- **Flutter** - UI Framework
- **SQLite** (sqflite) - Database lokal
- **Dart** - Programming language
- **Material Design** - UI components

## 🚀 Cara Menjalankan

### Prerequisites
- Flutter SDK (latest stable version)
- Dart SDK
- Android Studio / Xcode (untuk emulator)

### Setup

1. **Clone atau extract project**
```bash
cd petani_jaya
```

2. **Install dependencies**
```bash
flutter pub get
```

3. **Run aplikasi**
```bash
flutter run
```

## 📚 Penjelasan Model Data

### 1. Tanaman (`models/tanaman.dart`)
Menyimpan data tanaman yang ditanam:
- Jenis tanaman (padi, jagung, dll)
- Tanggal tanam
- Estimasi tanggal panen (otomatis berdasarkan jenis)
- Catatan
- Status (sudah panen / belum)

**Estimasi Panen Default:**
- Padi: 110 hari
- Jagung: 90 hari
- Cabai: 120 hari
- Tomat: 70 hari
- Bayam: 45 hari
- Bawang: 100 hari
- Lain-lain: 60 hari

### 2. Biaya (`models/biaya.dart`)
Menyimpan data biaya pertanian:
- Jenis biaya (pupuk, pestisida, upah, benih, air, alat, dll)
- Deskripsi
- Jumlah barang
- Satuan (kg, liter, butir, pack, jam, orang, unit)
- Harga per satuan
- Tanggal biaya
- Total biaya = Jumlah × Harga

### 3. Panen (`models/panen.dart`)
Menyimpan data hasil panen:
- Jumlah hasil panen (kg)
- Harga jual per kg
- Total pendapatan = Jumlah × Harga
- Tanggal panen
- Catatan

## 🗄️ Database Schema

### Tabel: tanaman
```sql
CREATE TABLE tanaman (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  jenis_tanaman TEXT NOT NULL,
  tanggal_tanam TEXT NOT NULL,
  estimasi_panen TEXT,
  catatan TEXT,
  sudah_panen INTEGER DEFAULT 0,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
```

### Tabel: biaya
```sql
CREATE TABLE biaya (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  taman_id INTEGER NOT NULL,
  jenis_biaya TEXT NOT NULL,
  deskripsi TEXT,
  jumlah REAL NOT NULL,
  satuan TEXT,
  harga REAL NOT NULL,
  tanggal TEXT NOT NULL,
  catatan TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (taman_id) REFERENCES tanaman(id)
);
```

### Tabel: panen
```sql
CREATE TABLE panen (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  taman_id INTEGER NOT NULL,
  tanggal_panen TEXT NOT NULL,
  jumlah_hasil_kg REAL NOT NULL,
  harga_per_kg REAL NOT NULL,
  catatan TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (taman_id) REFERENCES tanaman(id)
);
```

## 💡 Contoh Penggunaan

### 1. Catat Tanaman
```dart
final tanaman = Tanaman(
  jenisTanaman: 'padi',
  tanggalTanam: DateTime(2025, 1, 15),
);
tanaman.hitungEstimasiPanen(); // Estimasi: 2025-04-24 (110 hari kemudian)

await dbService.insertTanaman(tanaman);
```

### 2. Catat Biaya
```dart
final biaya = Biaya(
  tamanId: 1,
  jenisBiaya: 'pupuk',
  deskripsi: 'Urea',
  jumlah: 50,
  satuan: 'kg',
  harga: 5000,
  tanggal: DateTime.now(),
);
// Total biaya = 50 × 5000 = 250,000

await dbService.insertBiaya(biaya);
```

### 3. Catat Hasil Panen
```dart
final panen = Panen(
  tamanId: 1,
  tanggalPanen: DateTime.now(),
  jumlahHasilKg: 500,
  hargaPerKg: 8000,
);
// Total pendapatan = 500 × 8000 = 4,000,000

await dbService.insertPanen(panen);
```

### 4. Hitung Untung/Rugi
```dart
final laporan = await dbService.hitungUntungRugi(1);
// {
//   'total_biaya': 250000,
//   'total_pendapatan': 4000000,
//   'untung_rugi': 3750000,
//   'status': 'UNTUNG'
// }
```

## 🎨 UI Design

### Warna yang Digunakan
- **Green** (#4CAF50) - Tema utama, tombol tanam
- **Blue** (#2196F3) - Daftar tanaman
- **Orange** (#FF9800) - Biaya
- **Purple** (#9C27B0) - Hasil panen
- **Red** (#F44336) - Laporan untung/rugi

### Prinsip Desain
- ✅ **Sederhana** - Minimal menu, fokus pada fungsi
- ✅ **Tombol Besar** - Mudah diklik, cocok untuk pengguna orang tua
- ✅ **Teks Jelas** - Ukuran font besar, contrast tinggi
- ✅ **Navigasi Intuitif** - Menu utama yang jelas
- ✅ **No Frills** - Tidak ada desain kompleks

## 🔧 Service API - DatabaseService

Semua operasi database dihandle oleh `DatabaseService`:

### Operasi Tanaman
```dart
// Insert
int id = await dbService.insertTanaman(tanaman);

// Get all
List<Tanaman> list = await dbService.getAllTanaman();

// Get by ID
Tanaman? tanaman = await dbService.getTanamanById(1);

// Update
await dbService.updateTanaman(tanaman);

// Delete
await dbService.deleteTanaman(1);
```

### Operasi Biaya
```dart
// Insert
int id = await dbService.insertBiaya(biaya);

// Get by taman ID
List<Biaya> list = await dbService.getBiayaByTamanId(1);

// Get total
double total = await dbService.getTotalBiaya(1);

// Update & Delete
await dbService.updateBiaya(biaya);
await dbService.deleteBiaya(1);
```

### Operasi Panen
```dart
// Insert
int id = await dbService.insertPanen(panen);

// Get by taman ID
List<Panen> list = await dbService.getPanenByTamanId(1);

// Get total
double total = await dbService.getTotalPendapatan(1);

// Update & Delete
await dbService.updatePanen(panen);
await dbService.deletePanen(1);
```

### Laporan
```dart
// Hitung untung/rugi
Map<String, dynamic> laporan = await dbService.hitungUntungRugi(1);
// Hasil: {
//   'total_biaya': double,
//   'total_pendapatan': double,
//   'untung_rugi': double,
//   'status': 'UNTUNG' | 'RUGI' | 'NETRAL'
// }
```

## 📝 Catatan Penting

1. **Data Lokal** - Semua data disimpan di device menggunakan SQLite
2. **Offline First** - Aplikasi berfungsi tanpa internet
3. **Backup Manual** - Untuk backup data, gunakan export database
4. **Single Tanaman** - Laporan perhitungan per tanaman individual
5. **Estimasi Panen** - Dapat diubah sesuai aturan daerah/musim

## 🐛 Known Issues & Future Improvements

- [ ] Export data ke Excel
- [ ] Notifikasi reminder panen
- [ ] Multi-bahasa support
- [ ] Cloud backup (Firebase)
- [ ] Photo capture untuk dokumentasi
- [ ] Weather integration
- [ ] Multi-user support

## 📞 Support

Untuk pertanyaan atau masalah, silakan hubungi tim development.

---

**Dibuat dengan ❤️ untuk petani Indonesia**
