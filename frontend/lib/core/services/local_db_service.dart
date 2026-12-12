import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

import 'ledger_service.dart';

class LocalDbService {
  LocalDbService._();

  static final LocalDbService instance = LocalDbService._();

  static const String _dbName = 'cropora_local.db';
  static const int _dbVersion = 3;
  static const int _defaultScanLimit = 20;
  static const String _webScanHistoryKey = 'web_scan_history';
  static const String _webLedgerEntriesKey = 'web_ledger_entries';

  Database? _database;
  SharedPreferences? _preferences;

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
        await LedgerService.createTable(db);
      },
      onUpgrade: (Database db, int oldVersion, int newVersion) async {
        if (oldVersion < 2) {
          await LedgerService.createTable(db);
        } else if (oldVersion < 3) {
          await db.execute(
            'ALTER TABLE ledger_entries ADD COLUMN external_id TEXT',
          );
          await db.execute(
            'CREATE UNIQUE INDEX ledger_entries_external_id '
            'ON ledger_entries (external_id)',
          );
        }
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
      final rows = await _readWebRows(_webScanHistoryKey);
      final id = _nextId(rows);
      rows.add({
        'id': id,
        'disease': disease,
        'confidence': confidence,
        'class_index': classIndex,
        'image_preview': imagePreview,
        'created_at': DateTime.now().toIso8601String(),
      });
      await _saveWebRows(_webScanHistoryKey, rows);
      return id;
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
      final rows = await _readWebRows(_webScanHistoryKey);
      rows.sort(_compareByIdDescending);
      return rows.take(limit).toList();
    }

    return db.query('scan_history', orderBy: 'id DESC', limit: limit);
  }

  Future<int> deleteScanRecord(int id) async {
    final Database? db = await database;
    if (db == null) {
      final rows = await _readWebRows(_webScanHistoryKey);
      final previousLength = rows.length;
      rows.removeWhere((row) => row['id'] == id);
      await _saveWebRows(_webScanHistoryKey, rows);
      return previousLength - rows.length;
    }

    return db.delete('scan_history', where: 'id = ?', whereArgs: <Object>[id]);
  }

  Future<int> clearScanHistory() async {
    final Database? db = await database;
    if (db == null) {
      final rows = await _readWebRows(_webScanHistoryKey);
      await _saveWebRows(_webScanHistoryKey, <Map<String, Object?>>[]);
      return rows.length;
    }

    return db.delete('scan_history');
  }

  Future<List<Map<String, Object?>>> getLedgerRows() async {
    final db = await database;
    if (db == null) {
      final rows = await _readWebRows(_webLedgerEntriesKey);
      rows.sort(_compareByIdDescending);
      return rows;
    }

    await LedgerService.createTable(db);
    return db.query('ledger_entries', orderBy: 'id DESC');
  }

  Future<int> insertLedgerRow(Map<String, Object?> row) async {
    final db = await database;
    if (db == null) {
      final rows = await _readWebRows(_webLedgerEntriesKey);
      final externalId = row['external_id'];
      if (externalId is String &&
          rows.any((entry) => entry['external_id'] == externalId)) {
        return rows.firstWhere(
              (entry) => entry['external_id'] == externalId,
            )['id']!
            as int;
      }
      final id = _nextId(rows);
      rows.add({...row, 'id': id});
      await _saveWebRows(_webLedgerEntriesKey, rows);
      return id;
    }

    await LedgerService.createTable(db);
    return db.insert(
      'ledger_entries',
      row,
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<int> deleteLedgerRow(int id) async {
    final db = await database;
    if (db == null) {
      final rows = await _readWebRows(_webLedgerEntriesKey);
      final previousLength = rows.length;
      rows.removeWhere((row) => row['id'] == id);
      await _saveWebRows(_webLedgerEntriesKey, rows);
      return previousLength - rows.length;
    }

    await LedgerService.createTable(db);
    return db.delete(
      'ledger_entries',
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }

  Future<List<Map<String, Object?>>> _readWebRows(String key) async {
    final encoded = (await _getPreferences()).getString(key);
    if (encoded == null) return <Map<String, Object?>>[];

    final decoded = jsonDecode(encoded);
    if (decoded is! List) {
      throw FormatException('Stored data for "$key" is not a list.');
    }

    return decoded.map((row) {
      if (row is! Map<String, dynamic>) {
        throw FormatException(
          'Stored data for "$key" contains an invalid row.',
        );
      }
      return Map<String, Object?>.from(row);
    }).toList();
  }

  Future<void> _saveWebRows(String key, List<Map<String, Object?>> rows) async {
    final saved = await (await _getPreferences()).setString(
      key,
      jsonEncode(rows),
    );
    if (!saved) throw StateError('Could not save offline data for "$key".');
  }

  Future<SharedPreferences> _getPreferences() async {
    final preferences = _preferences;
    if (preferences != null) return preferences;
    final loadedPreferences = await SharedPreferences.getInstance();
    _preferences = loadedPreferences;
    return loadedPreferences;
  }

  int _nextId(List<Map<String, Object?>> rows) {
    final highestId = rows.fold<int>(0, (current, row) {
      final id = row['id'];
      return id is int ? math.max(current, id) : current;
    });
    return highestId + 1;
  }

  int _compareByIdDescending(
    Map<String, Object?> first,
    Map<String, Object?> second,
  ) {
    final firstId = first['id'];
    final secondId = second['id'];
    if (firstId is! int || secondId is! int) {
      throw const FormatException('Offline data contains an invalid id.');
    }
    return secondId.compareTo(firstId);
  }
}
