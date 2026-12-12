import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  LedgerService({
    LocalDbService? dbService,
    FirebaseFirestore? firestore,
    FirebaseAuth? auth,
  }) : _dbService = dbService ?? LocalDbService.instance,
       _firestore = firestore ?? FirebaseFirestore.instance,
       _auth = auth ?? FirebaseAuth.instance;

  final LocalDbService _dbService;
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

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
        created_at TEXT NOT NULL,
        external_id TEXT UNIQUE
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

  Future<void> syncMarketplaceEntries() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final transactions = await _firestore
        .collection('market_transactions')
        .where('userId', isEqualTo: user.uid)
        .get();
    for (final transaction in transactions.docs) {
      final data = transaction.data();
      _validateMarketplaceTransaction(data, user.uid);
      await insertEntry(
        LedgerEntry(
          externalId: transaction.id,
          type: data['type']! as String,
          season: data['season']! as String,
          crop: data['crop']! as String,
          category: data['category']! as String,
          amountLkr: (data['amountLkr']! as num).toDouble(),
          note: data['note']! as String,
          createdAt: (data['createdAt']! as Timestamp).toDate(),
        ),
      );
    }
  }

  void _validateMarketplaceTransaction(
    Map<String, dynamic> data,
    String userId,
  ) {
    if (data['userId'] != userId ||
        (data['type'] != 'income' && data['type'] != 'expense') ||
        data['season'] is! String ||
        data['crop'] is! String ||
        data['category'] is! String ||
        data['amountLkr'] is! num ||
        data['note'] is! String ||
        data['createdAt'] is! Timestamp) {
      throw const FormatException(
        'Marketplace transaction contains invalid ledger data.',
      );
    }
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
