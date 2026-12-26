// Helper SQLite untuk menyimpan data katalog film secara lokal (Android/iOS)
// dengan fallback in-memory saat pratinjau pengembangan di Flutter Web (Chrome).

import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:mymovielist_103082400033/models/film.dart';

class DatabaseHelper {
  static const String _dbName = 'mymovielist.db';
  static const int _dbVersion = 1;
  static const String tableName = 'films';

  static Database? _database;

  // Penyimpanan sementara khusus pratinjau Chrome (tidak persisten saat refresh browser).
  static final List<Film> _webStorage = [];

  Future<Database> db() async {
    if (kIsWeb) {
      throw UnsupportedError(
        'SQLite bawaan tidak didukung di Flutter Web; gunakan emulator/HP Android.',
      );
    }
    if (_database != null) return _database!;

    final dbPath = join(await getDatabasesPath(), _dbName);
    _database = await openDatabase(
      dbPath,
      version: _dbVersion,
      onCreate: (database, version) async {
        await createTable(database);
      },
    );
    return _database!;
  }

  Future<void> createTable(Database database) async {
    await database.execute('''
      CREATE TABLE IF NOT EXISTS $tableName (
        id TEXT PRIMARY KEY,
        judul TEXT NOT NULL,
        genre TEXT NOT NULL,
        rating REAL NOT NULL,
        tgl_tonton TEXT NOT NULL,
        catatan TEXT NOT NULL,
        poster_path TEXT,
        lokasi_alamat TEXT,
        lokasi_lat REAL,
        lokasi_lng REAL
      )
    ''');
  }

  Future<int> addItem(Film film) async {
    if (kIsWeb) {
      _webStorage.removeWhere((item) => item.id == film.id);
      _webStorage.add(film.copyWith());
      return 1;
    }
    final database = await db();
    return database.insert(
      tableName,
      film.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<Film>> readItem() async {
    if (kIsWeb) {
      final salinan = _webStorage.map((f) => f.copyWith()).toList()
        ..sort((a, b) => b.tglTonton.compareTo(a.tglTonton));
      return salinan;
    }
    final database = await db();
    final rows = await database.query(
      tableName,
      orderBy: 'tgl_tonton DESC',
    );
    return rows.map((row) => Film.fromMap(row)).toList();
  }

  Future<int> updateItem(Film film) async {
    if (kIsWeb) {
      final index = _webStorage.indexWhere((item) => item.id == film.id);
      if (index == -1) return 0;
      _webStorage[index] = film.copyWith();
      return 1;
    }
    final database = await db();
    return database.update(
      tableName,
      film.toMap(),
      where: 'id = ?',
      whereArgs: [film.id],
    );
  }

  Future<int> deleteItem(String id) async {
    if (kIsWeb) {
      final awal = _webStorage.length;
      _webStorage.removeWhere((item) => item.id == id);
      return awal - _webStorage.length;
    }
    final database = await db();
    return database.delete(
      tableName,
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
