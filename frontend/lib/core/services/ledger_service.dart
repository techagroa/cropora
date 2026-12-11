import 'package:sqflite/sqflite.dart';

import '../models/ledger_entry.dart';
import 'local_db_service.dart';

class LedgerSummary {
  const LedgerSummary({
    required this.totalIncome,
    required this.totalExpenses,
  });

  final double totalIncome;
  final double totalExpenses;

  double get balance => totalIncome - totalExpenses;

  static const empty = LedgerSummary(totalIncome: 0, totalExpenses: 0);
}

class LedgerService {
  LedgerService({LocalDbService? dbService})
    : _dbService = dbService ?? LocalDbService.instance;

  final LocalDbService _dbService;

  static Future<void> createTable(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS ledger_entries (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        season TEXT NOT NULL,
        crop TEXT NOT NULL,
        category TEXT NOT NULL,
        amount_lkr REAL NOT NULL,
        note TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  Future<List<LedgerEntry>> getEntries() async {
    final Database? db = await _dbService.database;
    if (db == null) return <LedgerEntry>[];

    await createTable(db);
    final rows = await db.query('ledger_entries', orderBy: 'id DESC');
    return rows.map(LedgerEntry.fromMap).toList();
  }

  Future<int> insertEntry(LedgerEntry entry) async {
    final Database? db = await _dbService.database;
    if (db == null) {
      throw StateError('Local database is unavailable on this platform.');
    }

    await createTable(db);
    return db.insert('ledger_entries', entry.toMap());
  }

  Future<int> deleteEntry(int id) async {
    final Database? db = await _dbService.database;
    if (db == null) return 0;

    await createTable(db);
    return db.delete(
      'ledger_entries',
      where: 'id = ?',
      whereArgs: <Object>[id],
    );
  }

  LedgerSummary computeSummary(List<LedgerEntry> entries) {
    double income = 0;
    double expenses = 0;
    for (final entry in entries) {
      if (entry.isIncome) {
        income += entry.amountLkr;
      } else {
        expenses += entry.amountLkr;
      }
    }
    return LedgerSummary(totalIncome: income, totalExpenses: expenses);
  }
}