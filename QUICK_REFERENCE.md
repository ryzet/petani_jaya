# 🚀 Petani Jaya - Quick Reference Card

**Print this & keep by your desk!**

---

## 📱 Aplikasi Overview

**Name**: Petani Jaya  
**Purpose**: Catatan aktivitas pertanian untuk petani  
**Language**: Dart  
**Framework**: Flutter  
**Database**: SQLite  
**Version**: 1.0.0  
**Status**: Production Ready ✅

---

## 🎯 Features at a Glance

| Feature | Input | Process | Output |
|---------|-------|---------|--------|
| Catat Tanaman | Jenis, Tanggal | Auto estimasi | Tanaman record |
| Catat Biaya | Jenis, Jumlah, Harga | Hitung total | Biaya record |
| Catat Panen | KG, Harga/KG | Hitung pendapatan | Panen record |
| Laporan | (none) | Hitung untung/rugi | Summary report |

---

## 🗂️ File Structure (Important)

```
lib/
├── main.dart                      ← App entry point
├── models/
│   ├── tanaman.dart             ← Tanaman model
│   ├── biaya.dart               ← Biaya model
│   └── panen.dart               ← Panen model
├── services/
│   └── database_service.dart     ← All CRUD operations
└── screens/
    ├── home_screen.dart         ← Main menu
    ├── input_tanaman_screen.dart
    ├── input_biaya_screen.dart
    ├── input_panen_screen.dart
    ├── daftar_tanaman_screen.dart
    └── laporan_screen.dart
```

---

## 🔧 Common Commands

```bash
# Setup
flutter pub get              # Install dependencies
flutter clean                # Clean build

# Run
flutter run                  # Run in debug mode
flutter run --release        # Run optimized
flutter run -v               # Run with verbose logs

# Build
flutter build apk            # Build Android APK
flutter build apk --release  # Build production APK

# Test
flutter test                 # Run unit tests
flutter test -v              # Verbose test output

# Maintenance
flutter doctor               # Check environment
flutter devices              # List connected devices
flutter emulators            # List emulators
flutter pub upgrade          # Upgrade packages
```

---

## ⌨️ Hot Reload Shortcuts

| Action | Windows/Linux | Mac |
|--------|---------------|-----|
| Hot Reload | Ctrl+S | Cmd+S |
| Hot Restart | Ctrl+Shift+F5 | Cmd+Shift+F5 |
| Quit | Ctrl+C | Cmd+C |
| Help | h | h |

---

## 💾 Database Quick Reference

### 3 Tables

**tanaman**: Jenis tanaman, tanggal tanam, estimasi panen  
**biaya**: Jenis biaya, jumlah, harga, total  
**panen**: Hasil panen, harga, total pendapatan

### Key Operations

```dart
// Insert
await dbService.insertTanaman(tanaman);

// Get all
List<Tanaman> tanaman = await dbService.getAllTanaman();

// Get by ID
Tanaman? t = await dbService.getTanamanById(1);

// Update
await dbService.updateTanaman(tanaman);

// Delete
await dbService.deleteTanaman(1);

// Calculate
Map result = await dbService.hitungUntungRugi(tamanId);
// Returns: {total_biaya, total_pendapatan, untung_rugi, status}
```

---

## 🧮 Key Calculations

```dart
// Biaya
Total Biaya = Jumlah × Harga

// Panen
Total Pendapatan = Jumlah KG × Harga/KG

// Untung/Rugi
Untung/Rugi = Total Pendapatan - Total Biaya

// Status
IF Untung/Rugi > 0 → "UNTUNG"  (Green)
IF Untung/Rugi < 0 → "RUGI"    (Red)
IF Untung/Rugi = 0 → "NETRAL"  (Gray)
```

---

## 🎨 Color Codes

```
Green (#4CAF50)   → Tanaman, Home theme
Blue (#2196F3)    → Daftar Tanaman
Orange (#FF9800)  → Biaya
Purple (#9C27B0)  → Panen
Red (#F44336)     → Laporan, RUGI
```

---

## 📚 Key Classes

### Models
```dart
Tanaman {id, jenisTanaman, tanggalTanam, estimasiPanen, ...}
Biaya {id, tamanId, jenisBiaya, jumlah, harga, ...}
Panen {id, tamanId, tanggalPanen, jumlahHasilKg, hargaPerKg, ...}
```

### Service
```dart
DatabaseService {
  - insertTanaman/Biaya/Panen()
  - getAllTanaman/getBiayaByTamanId/...()
  - updateTanaman/Biaya/Panen()
  - deleteTanaman/Biaya/Panen()
  - hitungUntungRugi()
  - getTotalBiaya/getPendapatan()
}
```

---

## 🚨 Common Issues & Fixes

| Issue | Fix |
|-------|-----|
| "table does not exist" | Delete app → Run flutter run |
| Gradle error | flutter clean && flutter pub get |
| No devices | Open emulator or connect USB device |
| Hot reload fail | Do hot restart (R key) |
| Import errors | flutter pub get |

---

## 📖 Documentation Files

| File | Purpose | Read Time |
|------|---------|-----------|
| INDEX.md | Navigation guide | 5 min |
| README_COMPLETE.md | Project overview | 10 min |
| SETUP_RUN_GUIDE.md | Setup & run | 15 min |
| DOKUMENTASI.md | Technical details | 20 min |
| DEVELOPER_GUIDE.md | Learning guide | 30 min |
| CONTOH_KODE.dart | Code examples | 15 min |
| CHECKLIST.md | Verification | 5 min |

**→ Start with README_COMPLETE.md**

---

## ✅ Setup Checklist

- [ ] Flutter SDK installed (`flutter --version`)
- [ ] Android Studio / Xcode installed
- [ ] Emulator opened or device connected
- [ ] Project extracted/cloned
- [ ] `flutter pub get` executed
- [ ] `flutter run` executed successfully
- [ ] App opens & shows menu ✓

---

## 🧪 Quick Test

1. **Catat Tanaman**: Input padi, save, check Daftar ✓
2. **Catat Biaya**: Add pupuk, save ✓
3. **Catat Panen**: Add hasil, save ✓
4. **Check Laporan**: See untung/rugi ✓

All working? → Project is ready! 🎉

---

## 👨‍💻 Development Tips

1. **Use hot reload** (Ctrl+S) untuk cepat
2. **Read console** untuk error messages
3. **Use print()** atau `debugPrint()` untuk debug
4. **Test incrementally** - add feature, test immediately
5. **Follow architecture** - Models → Services → UI
6. **Comment your code** - Future you akan grateful
7. **Keep database schema** - Don't change without migration

---

## 📊 Project Stats

```
Files:          11 Dart files + 6 documentation files
Lines of Code:  ~2,500+
Dependencies:   5 packages
Database:       3 tables
Screens:        6 UI screens
Features:       6 major features
Documentation:  ~15,000 words
Status:         ✅ Production Ready
```

---

## 🔗 Useful Links

| Resource | URL |
|----------|-----|
| Flutter Docs | https://flutter.dev/docs |
| Dart Docs | https://dart.dev/guides |
| Sqflite Docs | https://pub.dev/packages/sqflite |
| Flutter Community | https://discord.gg/flutter |

---

## 💡 Pro Tips

✅ **DO**
- Use async/await for database operations
- Validate user input before saving
- Use proper naming conventions
- Organize code in folders
- Write comments for complex logic
- Test after each change
- Keep database operations in service layer

❌ **DON'T**
- Don't block UI with sync operations
- Don't hardcode values
- Don't mix business logic with UI
- Don't ignore errors
- Don't skip validation
- Don't use print for production
- Don't forget null safety

---

## 🎓 Learning Progression

**Beginner**: Understand features & run app  
**Intermediate**: Read code, understand architecture  
**Advanced**: Implement new features, optimize  
**Expert**: Mentor others, best practices

→ You are here? Use DEVELOPER_GUIDE.md!

---

## 📞 Stuck?

1. **Read documentation** - Start with README_COMPLETE.md
2. **Check troubleshooting** - See SETUP_RUN_GUIDE.md
3. **Search code** - Use Ctrl+F in IDE
4. **Debug with print** - Add debugPrint() to trace
5. **Ask for help** - Refer to FAQ in DEVELOPER_GUIDE.md

---

## 🎯 Next Actions

**If you're starting**: 
→ Run `flutter run` right now!

**If you're developing**:
→ Read DEVELOPER_GUIDE.md

**If you're stuck**:
→ Check SETUP_RUN_GUIDE.md troubleshooting

**If you need details**:
→ Read DOKUMENTASI.md

---

## 🏁 Success Criteria

✅ App runs without errors  
✅ Can add tanaman data  
✅ Can add biaya data  
✅ Can see laporan with calculations  
✅ All features working  
✅ Code is organized  
✅ Documentation is clear  

**All done? Congratulations! 🎉**

---

## 📝 Version Info

```
Petani Jaya v1.0.0
Flutter: ^3.10.1
Dart: ^3.x
Status: Production Ready ✅
Last Updated: January 2025
```

---

**Keep this card handy for quick reference!**

🌾 Happy farming & coding! 🚀
