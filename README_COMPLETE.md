# 🌾 Petani Jaya - Project Summary

## 📋 Overview

**Petani Jaya** adalah aplikasi mobile Flutter yang dirancang untuk membantu petani mencatat dan mengelola aktivitas pertanian mereka. Aplikasi ini fokus pada **kesederhanaan UI**, **tombol besar**, dan **kemudahan penggunaan** untuk target pengguna (orang tua/petani).

---

## ✨ Fitur Utama

| Fitur | Deskripsi | Status |
|-------|-----------|--------|
| 📅 **Catat Tanaman** | Input tanggal tanam + estimasi panen otomatis | ✅ Done |
| 💰 **Catat Biaya** | Pencatatan biaya pertanian (pupuk, pestisida, dll) | ✅ Done |
| 🌾 **Catat Panen** | Input hasil panen + perhitungan pendapatan | ✅ Done |
| 📑 **Daftar Tanaman** | Lihat, edit, hapus data tanaman | ✅ Done |
| 📊 **Laporan** | Ringkasan biaya, pendapatan, untung/rugi | ✅ Done |
| 🧮 **Auto Kalkulasi** | Total biaya, pendapatan, untung/rugi otomatis | ✅ Done |

---

## 🏗️ Project Structure

### Directory Tree
```
petani_jaya/
│
├── lib/                          # Source code
│   ├── main.dart                 # Entry point aplikasi
│   │
│   ├── models/                   # Data models
│   │   ├── tanaman.dart         # Model untuk tanaman
│   │   ├── biaya.dart           # Model untuk biaya
│   │   └── panen.dart           # Model untuk panen
│   │
│   ├── services/                 # Business logic
│   │   └── database_service.dart # SQLite CRUD operations
│   │
│   ├── screens/                  # UI Screens
│   │   ├── home_screen.dart              # Home page dengan menu utama
│   │   ├── input_tanaman_screen.dart     # Form input tanaman
│   │   ├── input_biaya_screen.dart       # Form input biaya
│   │   ├── input_panen_screen.dart       # Form input panen
│   │   ├── daftar_tanaman_screen.dart    # List view tanaman
│   │   └── laporan_screen.dart           # Summary report
│   │
│   └── utils/                    # Utility functions (kosong untuk sekarang)
│
├── pubspec.yaml                  # Dependency configuration
├── pubspec.lock                  # Lock file (auto-generated)
├── analysis_options.yaml         # Lint rules
├── README.md                     # Original README
│
├── DOKUMENTASI.md                # Dokumentasi lengkap (IN)
├── DEVELOPER_GUIDE.md            # Developer guide untuk mahasiswa
├── SETUP_RUN_GUIDE.md            # Panduan setup & jalankan
├── CONTOH_KODE.dart             # Contoh kode untuk pembelajaran
│
└── android/, ios/, web/          # Platform-specific code

```

---

## 📦 Dependencies

```yaml
# pubspec.yaml
dependencies:
  flutter:
    sdk: flutter
  cupertino_icons: ^1.0.8    # Icons
  sqflite: ^2.3.0            # SQLite database
  path: ^1.9.0               # File path utilities
  intl: ^0.19.0              # Localization (untuk currency format)
```

---

## 🗄️ Database Schema

### 3 Tables

#### 1. `tanaman` (Tabel Tanaman)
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

#### 2. `biaya` (Tabel Biaya)
```sql
CREATE TABLE biaya (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  taman_id INTEGER NOT NULL,               -- FK ke tanaman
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

#### 3. `panen` (Tabel Panen)
```sql
CREATE TABLE panen (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  taman_id INTEGER NOT NULL,               -- FK ke tanaman
  tanggal_panen TEXT NOT NULL,
  jumlah_hasil_kg REAL NOT NULL,
  harga_per_kg REAL NOT NULL,
  catatan TEXT,
  created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (taman_id) REFERENCES tanaman(id)
);
```

---

## 🎨 UI Design

### Color Scheme
| Color | Use Case | HEX |
|-------|----------|-----|
| Green | Theme utama, tanaman | #4CAF50 |
| Blue | Daftar tanaman | #2196F3 |
| Orange | Biaya | #FF9800 |
| Purple | Hasil panen | #9C27B0 |
| Red | Laporan untung/rugi | #F44336 |

### Design Principles
- ✅ **Simple** - Minimal menu, fokus fungsi
- ✅ **Large Buttons** - Easy to tap
- ✅ **Clear Text** - Large font size, high contrast
- ✅ **Intuitive Navigation** - Clear menu structure
- ✅ **Responsive** - Works on various screen sizes

---

## 🚀 How It Works

### Architecture Pattern: Layered Architecture

```
User Input (UI Layer)
        ↓
Input Validation
        ↓
Create Model Objects
        ↓
Call Service Methods (Business Logic)
        ↓
CRUD Operations (Database Layer)
        ↓
SQLite Storage
```

### Data Flow Example: Save Tanaman

```
1. User tap "Catat Tanaman" → InputTanamanScreen opens
2. User input jenis tanaman + pilih tanggal
3. User tap "Simpan Data Tanam"
4. _saveTanaman() validates input
5. Create Tanaman object
6. Call tanaman.hitungEstimasiPanen() → auto calculate
7. Call await dbService.insertTanaman(tanaman)
8. DatabaseService.insertTanaman():
   - Convert object to Map
   - Execute: db.insert('tanaman', map)
9. SQLite saves data to device storage
10. Return success → Show SnackBar
11. Navigator.pop() → back to HomeScreen
```

---

## 📊 Main Features Deep Dive

### 1. Catat Tanaman
```dart
Tanaman {
  jenisTanaman: 'padi',
  tanggalTanam: 2025-01-15,
  estimasiPanen: 2025-04-24,  // Auto calculated (110 days)
  catatan: 'Tanam di sawah utara'
}
```

**Estimasi Panen Default:**
- Padi: 110 hari
- Jagung: 90 hari
- Cabai: 120 hari
- Tomat: 70 hari
- Bayam: 45 hari
- Bawang: 100 hari
- Lain-lain: 60 hari

### 2. Catat Biaya
```dart
Biaya {
  tamanId: 1,
  jenisBiaya: 'pupuk',
  deskripsi: 'Urea',
  jumlah: 50,
  satuan: 'kg',
  harga: 5000,
  tanggal: 2025-01-20,
}

// Auto calculation:
totalBiaya = jumlah × harga = 50 × 5000 = Rp 250,000
```

### 3. Catat Panen
```dart
Panen {
  tamanId: 1,
  tanggalPanen: 2025-04-25,
  jumlahHasilKg: 500,
  hargaPerKg: 8000,
}

// Auto calculation:
totalPendapatan = jumlahHasilKg × hargaPerKg = 500 × 8000 = Rp 4,000,000
```

### 4. Laporan Untung/Rugi
```
Total Biaya:       Rp 1,450,000
Total Pendapatan:  Rp 4,000,000
─────────────────────────────────
Untung/Rugi:       Rp 2,550,000  ✅ UNTUNG
```

**Formula:**
```
Untung/Rugi = Total Pendapatan - Total Biaya

Jika hasil > 0  → STATUS = "UNTUNG"  (warna hijau)
Jika hasil < 0  → STATUS = "RUGI"    (warna merah)
Jika hasil = 0  → STATUS = "NETRAL"  (warna abu-abu)
```

---

## 🔑 Key Classes

### Models
1. **Tanaman** - Data tanaman yang ditanam
2. **Biaya** - Data biaya pertanian
3. **Panen** - Data hasil panen

### Services
1. **DatabaseService** - Singleton untuk semua database operations

### Screens
1. **HomeScreen** - Menu utama dengan 5 tombol
2. **InputTanamanScreen** - Form input tanaman
3. **InputBiayaScreen** - Form input biaya
4. **InputPanenScreen** - Form input panen
5. **DaftarTanamanScreen** - List view + edit/delete
6. **LaporanScreen** - Summary dengan untung/rugi

---

## 📱 User Journey

### New User Flow
```
Launch App
    ↓
Home Screen (5 menu options)
    ├→ "Catat Tanaman" → Input form → Save → Back to Home
    ├→ "Daftar Tanaman" → Empty list → Button "Tambah" → Input → Save
    ├→ "Catat Biaya" → Dropdown kosong (no tanaman) → Alert
    ├→ "Catat Panen" → Dropdown kosong (no tanaman) → Alert
    └→ "Laporan" → Empty (no tanaman) → Add tanaman first

### Existing User Flow
```
Home Screen
    ├→ "Catat Tanaman" → List existing → Edit or Add new
    ├→ "Daftar Tanaman" → List dengan status → Edit/Delete
    ├→ "Catat Biaya" → Select tanaman → Input biaya → Save
    ├→ "Catat Panen" → Select tanaman → Input hasil → Mark sudah panen
    └→ "Laporan" → View untung/rugi per tanaman
```

---

## 🧪 Testing Scenarios

### Scenario 1: Happy Path (Semua berjalan normal)
```
1. Catat tanaman padi (1 Jan 2025)
2. Catat biaya pupuk (50 kg × Rp 5000)
3. Catat biaya pestisida (5 liter × Rp 40000)
4. Catat hasil panen (500 kg × Rp 8000)
5. Check laporan → UNTUNG Rp 2,550,000 ✓
```

### Scenario 2: Multiple Tanaman
```
1. Catat 3 tanaman berbeda (padi, jagung, cabai)
2. Catat biaya untuk masing-masing
3. Catat panen untuk masing-masing
4. Check laporan → 3 card dengan summary masing-masing ✓
```

### Scenario 3: Edit Data
```
1. Catat tanaman
2. Di "Daftar Tanaman" → Edit
3. Change jenis tanaman
4. Simpan
5. Check laporan → Data updated ✓
```

### Scenario 4: Delete Data
```
1. Catat tanaman + biaya + panen
2. Di "Daftar Tanaman" → Delete
3. Confirm delete
4. Tanaman & relasi data hapus ✓
```

---

## 🚀 Getting Started

1. **Clone/Extract project**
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

4. **Read documentation**
   - `DOKUMENTASI.md` - Dokumentasi lengkap
   - `DEVELOPER_GUIDE.md` - Guide untuk developer/mahasiswa
   - `SETUP_RUN_GUIDE.md` - Setup & troubleshooting
   - `CONTOH_KODE.dart` - Contoh kode pembelajaran

---

## 📚 Learning Path for Students

### 1. Basic Understanding
- [ ] Baca README.md (ini)
- [ ] Baca DOKUMENTASI.md untuk overview fitur
- [ ] Explore folder structure

### 2. Code Deep Dive
- [ ] Baca DEVELOPER_GUIDE.md
- [ ] Baca CONTOH_KODE.dart
- [ ] Explore models/ folder
- [ ] Explore services/database_service.dart

### 3. UI Understanding
- [ ] Check screens/home_screen.dart
- [ ] Check screens/input_tanaman_screen.dart
- [ ] Understand FutureBuilder pattern
- [ ] Understand form validation

### 4. Run & Test
- [ ] Run aplikasi dengan flutter run
- [ ] Test semua fitur
- [ ] Test edge cases
- [ ] Try modify code (hot reload)

### 5. Enhancement
- [ ] Buat fitur baru (cek DEVELOPER_GUIDE.md)
- [ ] Modify UI colors/fonts
- [ ] Add unit tests
- [ ] Deploy to device/cloud

---

## 🎓 Technologies Used

- **Framework**: Flutter (latest stable)
- **Language**: Dart
- **Database**: SQLite (sqflite)
- **State Management**: setState (simple), can upgrade to Provider/Riverpod
- **Architecture**: Layered Architecture (Models → Services → UI)
- **Design Pattern**: Singleton (DatabaseService)
- **UI**: Material Design 3

---

## 📈 Future Enhancements

- [ ] Export data ke Excel/PDF
- [ ] Push notifications (panen reminder)
- [ ] Multi-bahasa support (Indonesia, English)
- [ ] Cloud backup (Firebase Firestore)
- [ ] Photo capture & documentation
- [ ] Weather API integration
- [ ] Multi-user support (family sharing)
- [ ] Offline sync dengan cloud
- [ ] Dark mode
- [ ] Widget dashboard (home screen shortcuts)

---

## 📞 Support & Resources

- **Flutter Official**: https://flutter.dev
- **Dart Official**: https://dart.dev
- **SQLite**: https://www.sqlite.org
- **Sqflite Package**: https://pub.dev/packages/sqflite
- **Flutter Community**: https://discord.gg/flutter
- **Stack Overflow**: https://stackoverflow.com/questions/tagged/flutter

---

## ✅ Completion Checklist

Project ini sudah complete dengan:

- ✅ Semua fitur inti implemented
- ✅ Database schema designed & implemented
- ✅ UI sederhana & user-friendly
- ✅ Perhitungan otomatis (untung/rugi)
- ✅ Error handling
- ✅ Dokumentasi lengkap
- ✅ Contoh kode untuk pembelajaran
- ✅ Developer guide dengan best practices
- ✅ Setup & troubleshooting guide

---

## 👨‍💻 For Students & Developers

Dokumentasi ini dirancang untuk memudahkan pembelajaran:

1. **DOKUMENTASI.md** → Pengetahuan produk
2. **DEVELOPER_GUIDE.md** → Technical knowledge
3. **CONTOH_KODE.dart** → Code examples
4. **SETUP_RUN_GUIDE.md** → Operational knowledge

**Gunakan sebagai learning resource untuk:**
- Memahami architecture
- Belajar Dart & Flutter
- Implement own features
- Best practices

---

**Version**: 1.0.0  
**Status**: ✅ Production Ready  
**Last Updated**: January 2025

**Made with ❤️ for Indonesian Farmers (Petani Indonesia)**
