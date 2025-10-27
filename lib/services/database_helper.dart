// lib/services/database_helper.dart
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:lowongan_pekerjaan/models/job_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;
  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('jobs.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
    CREATE TABLE favorites (
      id INTEGER PRIMARY KEY,
      title TEXT NOT NULL,
      company TEXT NOT NULL
    )
    ''');
  }

  // Tambah favorit
  Future<void> addFavorite(Job job) async {
    final db = await instance.database;
    await db.insert(
      'favorites',
      job.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // Hapus favorit
  Future<void> removeFavorite(int id) async {
    final db = await instance.database;
    await db.delete('favorites', where: 'id = ?', whereArgs: [id]);
  }

  // Ambil semua favorit (Requirement: Future)
  Future<List<Job>> getFavorites() async {
    final db = await instance.database;
    final maps = await db.query('favorites');
    if (maps.isEmpty) return [];
    return List.generate(maps.length, (i) => Job.fromMap(maps[i]));
  }

  // Cek apakah sebuah job sudah favorit (Nanti berguna di P3)
  Future<bool> isFavorite(int id) async {
    final db = await instance.database;
    final maps = await db.query('favorites', where: 'id = ?', whereArgs: [id]);
    return maps.isNotEmpty;
  }
}
