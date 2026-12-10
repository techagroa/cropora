import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class LocalDbService {
  LocalDbService._();

  static final LocalDbService instance = LocalDbService._();

  static const String _dbName = 'cropora_local.db';
  static const int _dbVersion = 1;
  static const int _defaultScanLimit = 20;

  Database? _database;

  Future<Database?> get database async {
    if (kIsWeb) {
      return null;
    }

    if (_database != null) {
      return _database!;
    }

    _database = await _initDb();
    return _database!;
  }

  Future<Database> _initDb() async {
    final String dbPath = await getDatabasesPath();
    final String fullPath = p.join(dbPath, _dbName);

    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: (Database db, int version) async {
        await db.execute('''
          CREATE TABLE scan_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            disease TEXT NOT NULL,
            confidence REAL NOT NULL,
            class_index INTEGER NOT NULL,
            image_preview TEXT,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> insertScanRecord({
    required String disease,
    required double confidence,
    required int classIndex,
    String? imagePreview,
  }) async {
    final Database? db = await database;
    if (db == null) {
      return -1;
    }

    return db.insert('scan_history', {
      'disease': disease,
      'confidence': confidence,
      'class_index': classIndex,
      'image_preview': imagePreview,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<List<Map<String, Object?>>> getRecentScans({
    int limit = _defaultScanLimit,
  }) async {
    final Database? db = await database;
    if (db == null) {
      return <Map<String, Object?>>[];
    }

    return db.query(
      'scan_history',
      orderBy: 'id DESC',
      limit: limit,
    );
  }

  Future<int> deleteScanRecord(int id) async {
    final Database? db = await database;
    if (db == null) {
      return 0;
    }

    return db.delete(
      'scan_history',
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }

  Future<int> clearScanHistory() async {
    final Database? db = await database;
    if (db == null) {
      return 0;
    }

    return db.delete('scan_history');
  }
}
