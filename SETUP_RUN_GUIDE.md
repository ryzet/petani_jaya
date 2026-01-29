# ✨ Petani Jaya - Setup & Run Guide

Panduan lengkap untuk setup dan menjalankan aplikasi Petani Jaya.

## ⚙️ Prerequisites (Requirement)

Pastikan Anda sudah install:

- ✅ **Flutter SDK** (v3.13.0 atau lebih baru)
  - Download: https://flutter.dev/docs/get-started/install
  
- ✅ **Dart SDK** (sudah included dalam Flutter)
  
- ✅ **Android Studio / Xcode** (untuk emulator)
  - Android Studio: https://developer.android.com/studio
  - Xcode: Mac App Store (untuk iOS)
  
- ✅ **Git** (optional, untuk version control)

## 🚀 Quick Start (5 Menit)

### Step 1: Clone/Extract Project
```bash
cd path/to/petani_jaya
```

### Step 2: Get Dependencies
```bash
flutter pub get
```

### Step 3: Run Aplikasi
```bash
flutter run
```

Selesai! Aplikasi akan dibuka di emulator/device Anda.

---

## 🔧 Detailed Setup Guide

### 1️⃣ Verifikasi Flutter Installation

```bash
# Check Flutter version
flutter --version

# Output yang diharapkan:
# Flutter 3.x.x • channel stable
# Dart 3.x.x

# Check environment
flutter doctor

# Output yang diharapkan:
# ✓ Flutter (Channel stable, 3.x.x)
# ✓ Android toolchain (Android Studio version x.x)
# ✓ Xcode (Xcode version x.x) [if on Mac]
```

Jika ada ✗, ikuti instruksi untuk fix.

### 2️⃣ Setup Android Emulator

```bash
# List available emulators
flutter emulators

# Launch emulator
flutter emulators --launch emulator_name

# Contoh:
flutter emulators --launch Pixel_4_API_31
```

Atau buka dari Android Studio:
1. Buka Android Studio
2. Tools → AVD Manager
3. Launch emulator

### 3️⃣ Clone Repository

```bash
# Jika ada GitHub
git clone https://github.com/username/petani_jaya.git
cd petani_jaya

# Atau extract ZIP
# Extract petani_jaya.zip
# cd petani_jaya
```

### 4️⃣ Install Dependencies

```bash
# Get all Flutter/Dart packages
flutter pub get

# Output:
# Running "flutter pub get" in petani_jaya...
# Resolving dependencies... (bisa sampai 30 detik)
# ...
# Process finished successfully
```

### 5️⃣ Run Aplikasi

```bash
# Debug mode (dengan hot reload)
flutter run

# atau spesifik device:
flutter run -d emulator-5554

# Release mode (optimized, lebih cepat)
flutter run --release
```

---

## 📱 Run di Device Fisik (Android)

### Prerequisites
- USB Cable
- USB Debugging enabled di phone

### Steps

```bash
# 1. Connect device via USB cable
# 2. Enable USB Debugging:
#    Settings → Developer Options → USB Debugging → ON

# 3. Verify device terbaca
flutter devices

# Output:
# SM A125F (mobile) • 1234567890 • android-arm64 • Android 11

# 4. Run
flutter run

# Selesai! Aplikasi akan install & run di phone Anda
```

---

## 📊 Project Structure Verification

Pastikan struktur folder sesuai:

```
petani_jaya/
├── lib/
│   ├── main.dart
│   ├── models/
│   │   ├── tanaman.dart          ✓
│   │   ├── biaya.dart            ✓
│   │   └── panen.dart            ✓
│   ├── services/
│   │   └── database_service.dart  ✓
│   ├── screens/
│   │   ├── home_screen.dart              ✓
│   │   ├── input_tanaman_screen.dart     ✓
│   │   ├── input_biaya_screen.dart       ✓
│   │   ├── input_panen_screen.dart       ✓
│   │   ├── daftar_tanaman_screen.dart    ✓
│   │   └── laporan_screen.dart           ✓
│   └── utils/
│
├── pubspec.yaml                 ✓
├── pubspec.lock                 ✓
├── DOKUMENTASI.md              ✓
├── DEVELOPER_GUIDE.md           ✓
├── CONTOH_KODE.dart            ✓
└── README.md

```

Jika ada file yang missing, copy dari dokumentasi sebelumnya.

---

## 🧪 Testing

### 1. Run Unit Tests

```bash
flutter test

# Output:
# ✓ tanaman_test.dart
# ✓ biaya_test.dart
# ...
# 10 files passed, 0 failed
```

### 2. Run Widget Tests

```bash
flutter test test/widget_test.dart
```

### 3. Manual Testing Checklist

```
Home Screen:
☐ Tampil 5 menu utama (Catat Tanaman, Daftar, Biaya, Panen, Laporan)
☐ Semua tombol clickable

Catat Tanaman:
☐ Input jenis tanaman
☐ Pilih tanggal dengan DatePicker
☐ Estimasi panen otomatis muncul
☐ Simpan berhasil → kembali ke Home

Daftar Tanaman:
☐ Tampil list tanaman
☐ Edit tanaman → form terbuka dengan data sebelumnya
☐ Delete tanaman → confirm dialog → berhasil hapus

Catat Biaya:
☐ Dropdown tanaman muncul
☐ Input biaya fields
☐ Simpan berhasil

Catat Panen:
☐ Input hasil panen
☐ Hitung total pendapatan otomatis
☐ Simpan berhasil

Laporan:
☐ Tampil semua tanaman dengan summary
☐ Tombol "Lihat Biaya" dan "Lihat Panen" works
☐ Perhitungan untung/rugi benar
```

---

## 🐛 Troubleshooting

### Issue 1: "Error: Gradle task assembleDebug failed"

**Solusi:**
```bash
# Clean build
flutter clean

# Get packages again
flutter pub get

# Run lagi
flutter run
```

### Issue 2: "Error: could not find tools.jar"

**Solusi:**
```bash
# Set JAVA_HOME environment variable
# Windows:
set JAVA_HOME=C:\Program Files\Android\Android Studio\jre

# Mac/Linux:
export JAVA_HOME=$(/usr/libexec/java_home)

# Verify
java -version

# Run lagi
flutter run
```

### Issue 3: "Error: Unable to locate a valid Android SDK"

**Solusi:**
```bash
# Set Android SDK path
flutter config --android-sdk /path/to/android/sdk

# Verify
flutter doctor

# Jika masih error, install Android SDK dari Android Studio
```

### Issue 4: "Error: No connected devices"

**Solusi:**
```bash
# Check devices
flutter devices

# Jika kosong, buka emulator dulu:
flutter emulators --launch Pixel_4_API_31

# atau enable USB Debugging di phone

# Run lagi
flutter run
```

### Issue 5: Database Error "table does not exist"

**Solusi:**
```bash
# Delete app dari emulator
adb uninstall com.example.petani_jaya

# atau gunakan di code:
// Di main.dart, tambah:
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await DatabaseService().deleteDatabase(); // Uncomment untuk reset DB
  runApp(const MyApp());
}

# Rebuild
flutter run
```

---

## 📦 Build APK (untuk distribute)

### Debug APK (testing)
```bash
flutter build apk --debug

# File: build/app/outputs/apk/debug/app-debug.apk
```

### Release APK (production)
```bash
# Memerlukan signing keystore
flutter build apk --release

# File: build/app/outputs/apk/release/app-release.apk

# Install ke device:
adb install build/app/outputs/apk/release/app-release.apk
```

---

## 🔄 Hot Reload & Hot Restart

### Hot Reload
```
Ctrl+S (Windows/Linux)
Cmd+S (Mac)
```
- Update code tanpa reset state
- Cepat (< 1 detik)
- UI se-state

### Hot Restart
```
Ctrl+Shift+F5 (Windows/Linux)
Cmd+Shift+F5 (Mac)
```
atau ketik `R` di terminal
- Restart app sepenuhnya
- Lebih lambat (~3 detik)
- Reset semua state
- Diperlukan jika ada const value berubah

---

## 📝 Development Workflow

### Best Practice Development Loop

```
1. Edit code (models, screens, services)
   ↓
2. Save (Ctrl+S) → Hot Reload
   ↓
3. Test di emulator/device
   ↓
4. Jika ada crash/error:
   - Read error message di console
   - Debug dengan print/debugPrint
   - Fix code
   - Hot Reload
   ↓
5. Jika Hot Reload fail:
   - Hot Restart (R key)
   ↓
6. Jika masih fail:
   - flutter clean
   - flutter pub get
   - flutter run
```

### Useful Commands

```bash
# Run dengan verbose output (debug)
flutter run -v

# Run di specific device
flutter run -d <device_id>

# Run release mode
flutter run --release

# Check what files changed
git status

# View recent logs
flutter logs

# Get package information
flutter pub dependencies

# Upgrade packages
flutter pub upgrade
```

---

## ✅ Final Checklist

Sebelum submit/distribute, pastikan:

- ✅ Semua fitur berjalan tanpa error
- ✅ Database create otomatis saat first run
- ✅ Data bisa di-insert, update, delete
- ✅ Perhitungan untung/rugi benar
- ✅ UI responsive di berbagai ukuran screen
- ✅ Tidak ada console error
- ✅ Code ter-organize dengan rapi
- ✅ Dependencies di pubspec.yaml sudah tepat
- ✅ README/dokumentasi complete
- ✅ Compiled & tested di device/emulator

---

## 🚀 Next Steps

1. **Run aplikasi** dengan langkah Quick Start
2. **Explore fitur** dengan input dummy data
3. **Baca DOKUMENTASI.md** untuk penjelasan lengkap
4. **Baca DEVELOPER_GUIDE.md** untuk development tips
5. **Modify code** untuk customize sesuai kebutuhan

---

## 📞 Getting Help

- **Flutter Docs**: https://flutter.dev/docs
- **Dart Docs**: https://dart.dev/guides
- **Stack Overflow**: https://stackoverflow.com/questions/tagged/flutter
- **Flutter Community**: https://discord.gg/flutter

**Happy Coding! 🎉**
