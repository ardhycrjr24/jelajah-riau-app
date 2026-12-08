// lib/data/db_helper.dart
// Pengelola database SQLite lokal untuk daftar ID kabupaten/kota favorit (P11).

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Kontrak penyimpanan daftar ID kabupaten/kota favorit.
///
/// Implementasi produksi menggunakan SQLite ([DbHelper]), sedangkan pengujian
/// otomatis di Dart VM dapat menyuntikkan implementasi in-memory palsu.
abstract class FavoritStorage {
  Future<Set<int>> semuaId();
  Future<void> tambah(int id);
  Future<void> hapus(int id);
}

/// Pengelola singleton SQLite untuk menyimpan ID favorit pada `jelajah_riau.db`.
class DbHelper implements FavoritStorage {
  DbHelper._();

  static final DbHelper instance = DbHelper._();

  static const String _namaDatabase = 'jelajah_riau.db';
  static const String _namaTabel = 'favorit';
  static const int _versiDatabase = 1;

  Database? _database;
  Future<Database>? _openingDatabase;

  /// Mengembalikan instance database yang dibuka satu kali sepanjang siklus hidup app.
  Future<Database> get database async {
    final db = _database;
    if (db != null && db.isOpen) {
      return db;
    }

    final opening = _openingDatabase;
    if (opening != null) {
      return opening;
    }

    final future = _bukaDatabase();
    _openingDatabase = future;
    try {
      final opened = await future;
      _database = opened;
      return opened;
    } finally {
      _openingDatabase = null;
    }
  }

  Future<Database> _bukaDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _namaDatabase);

    return openDatabase(
      fullPath,
      version: _versiDatabase,
      onCreate: (db, version) async {
        await db.execute(
          'CREATE TABLE $_namaTabel (id INTEGER PRIMARY KEY)',
        );
      },
    );
  }

  @override
  Future<Set<int>> semuaId() async {
    final db = await database;
    final rows = await db.query(_namaTabel, columns: ['id']);
    return rows.map((row) => row['id'] as int).toSet();
  }

  @override
  Future<void> tambah(int id) async {
    final db = await database;
    await db.insert(
      _namaTabel,
      {'id': id},
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  @override
  Future<void> hapus(int id) async {
    final db = await database;
    await db.delete(
      _namaTabel,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Menutup koneksi database bila diperlukan.
  Future<void> tutup() async {
    final db = _database;
    _database = null;
    _openingDatabase = null;
    if (db != null && db.isOpen) {
      await db.close();
    }
  }
}
