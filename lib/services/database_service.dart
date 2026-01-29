import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/tanaman.dart';
import '../models/biaya.dart';
import '../models/panen.dart';

/// Service untuk mengelola database SQLite
class DatabaseService {
  static const String _dbName = 'petani_jaya.db';
  static const int _dbVersion = 1;

  // Nama tabel
  static const String tamanTable = 'tanaman';
  static const String biayaTable = 'biaya';
  static const String panenTable = 'panen';

  static final DatabaseService _instance = DatabaseService._internal();

  factory DatabaseService() {
    return _instance;
  }

  DatabaseService._internal();

  static Database? _database;

  /// Dapatkan instance database
  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  /// Inisialisasi database
  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);

    return openDatabase(path, version: _dbVersion, onCreate: _createTables);
  }

  /// Buat semua tabel
  Future<void> _createTables(Database db, int version) async {
    // Tabel Tanaman
    await db.execute('''
      CREATE TABLE $tamanTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        jenis_tanaman TEXT NOT NULL,
        tanggal_tanam TEXT NOT NULL,
        estimasi_panen TEXT,
        catatan TEXT,
        sudah_panen INTEGER DEFAULT 0,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP
      )
    ''');

    // Tabel Biaya
    await db.execute('''
      CREATE TABLE $biayaTable (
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
        FOREIGN KEY (taman_id) REFERENCES $tamanTable(id)
      )
    ''');

    // Tabel Panen
    await db.execute('''
      CREATE TABLE $panenTable (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        taman_id INTEGER NOT NULL,
        tanggal_panen TEXT NOT NULL,
        jumlah_hasil_kg REAL NOT NULL,
        harga_per_kg REAL NOT NULL,
        catatan TEXT,
        created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
        FOREIGN KEY (taman_id) REFERENCES $tamanTable(id)
      )
    ''');
  }

  // ==================== TANAMAN OPERATIONS ====================

  /// Tambah tanaman baru
  Future<int> insertTanaman(Tanaman tanaman) async {
    final db = await database;
    return db.insert(tamanTable, tanaman.toMap());
  }

  /// Ambil semua tanaman
  Future<List<Tanaman>> getAllTanaman() async {
    final db = await database;
    final maps = await db.query(tamanTable, orderBy: 'id DESC');
    return List.generate(maps.length, (i) => Tanaman.fromMap(maps[i]));
  }

  /// Ambil tanaman berdasarkan ID
  Future<Tanaman?> getTanamanById(int id) async {
    final db = await database;
    final maps = await db.query(tamanTable, where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return Tanaman.fromMap(maps[0]);
    }
    return null;
  }

  /// Update tanaman
  Future<int> updateTanaman(Tanaman tanaman) async {
    final db = await database;
    return db.update(
      tamanTable,
      tanaman.toMap(),
      where: 'id = ?',
      whereArgs: [tanaman.id],
    );
  }

  /// Hapus tanaman
  Future<int> deleteTanaman(int id) async {
    final db = await database;
    return db.delete(tamanTable, where: 'id = ?', whereArgs: [id]);
  }

  // ==================== BIAYA OPERATIONS ====================

  /// Tambah biaya baru
  Future<int> insertBiaya(Biaya biaya) async {
    final db = await database;
    return db.insert(biayaTable, biaya.toMap());
  }

  /// Ambil semua biaya untuk tanaman tertentu
  Future<List<Biaya>> getBiayaByTamanId(int tamanId) async {
    final db = await database;
    final maps = await db.query(
      biayaTable,
      where: 'taman_id = ?',
      whereArgs: [tamanId],
      orderBy: 'tanggal DESC',
    );
    return List.generate(maps.length, (i) => Biaya.fromMap(maps[i]));
  }

  /// Ambil biaya berdasarkan ID
  Future<Biaya?> getBiayaById(int id) async {
    final db = await database;
    final maps = await db.query(biayaTable, where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return Biaya.fromMap(maps[0]);
    }
    return null;
  }

  /// Update biaya
  Future<int> updateBiaya(Biaya biaya) async {
    final db = await database;
    return db.update(
      biayaTable,
      biaya.toMap(),
      where: 'id = ?',
      whereArgs: [biaya.id],
    );
  }

  /// Hapus biaya
  Future<int> deleteBiaya(int id) async {
    final db = await database;
    return db.delete(biayaTable, where: 'id = ?', whereArgs: [id]);
  }

  /// Hitung total biaya untuk tanaman tertentu
  Future<double> getTotalBiaya(int tamanId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(jumlah * harga) as total FROM $biayaTable WHERE taman_id = ?',
      [tamanId],
    );
    if (result.isNotEmpty && result[0]['total'] != null) {
      return result[0]['total'] as double;
    }
    return 0.0;
  }

  // ==================== PANEN OPERATIONS ====================

  /// Tambah hasil panen baru
  Future<int> insertPanen(Panen panen) async {
    final db = await database;
    return db.insert(panenTable, panen.toMap());
  }

  /// Ambil semua hasil panen untuk tanaman tertentu
  Future<List<Panen>> getPanenByTamanId(int tamanId) async {
    final db = await database;
    final maps = await db.query(
      panenTable,
      where: 'taman_id = ?',
      whereArgs: [tamanId],
      orderBy: 'tanggal_panen DESC',
    );
    return List.generate(maps.length, (i) => Panen.fromMap(maps[i]));
  }

  /// Ambil panen berdasarkan ID
  Future<Panen?> getPanenById(int id) async {
    final db = await database;
    final maps = await db.query(panenTable, where: 'id = ?', whereArgs: [id]);
    if (maps.isNotEmpty) {
      return Panen.fromMap(maps[0]);
    }
    return null;
  }

  /// Update panen
  Future<int> updatePanen(Panen panen) async {
    final db = await database;
    return db.update(
      panenTable,
      panen.toMap(),
      where: 'id = ?',
      whereArgs: [panen.id],
    );
  }

  /// Hapus panen
  Future<int> deletePanen(int id) async {
    final db = await database;
    return db.delete(panenTable, where: 'id = ?', whereArgs: [id]);
  }

  /// Hitung total pendapatan untuk tanaman tertentu
  Future<double> getTotalPendapatan(int tamanId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(jumlah_hasil_kg * harga_per_kg) as total FROM $panenTable WHERE taman_id = ?',
      [tamanId],
    );
    if (result.isNotEmpty && result[0]['total'] != null) {
      return result[0]['total'] as double;
    }
    return 0.0;
  }

  // ==================== UTILITY OPERATIONS ====================

  /// Hitung untung/rugi untuk tanaman tertentu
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

  /// Hapus database (untuk testing/reset)
  Future<void> deleteDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, _dbName);
    await databaseFactory.deleteDatabase(path);
    _database = null;
  }
}
