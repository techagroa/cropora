import 'package:sqflite/sqflite.dart';

import '../models/ledger_entry.dart';
import 'local_db_service.dart';

class LedgerSummary {
  const LedgerSummary({required this.totalIncome, required this.totalExpenses});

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
    final rows = await _dbService.getLedgerRows();
    return rows.map(LedgerEntry.fromMap).toList();
  }

  Future<int> insertEntry(LedgerEntry entry) async {
    return _dbService.insertLedgerRow(entry.toMap());
  }

  Future<int> deleteEntry(int id) async {
    return _dbService.deleteLedgerRow(id);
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
