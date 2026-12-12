class LedgerEntry {
  const LedgerEntry({
    this.id,
    this.externalId,
    required this.type,
    required this.season,
    required this.crop,
    required this.category,
    required this.amountLkr,
    required this.note,
    required this.createdAt,
  });

  final int? id;
  final String? externalId;
  final String type; // 'income' or 'expense'
  final String season;
  final String crop;
  final String category;
  final double amountLkr;
  final String note;
  final DateTime createdAt;

  bool get isIncome => type == 'income';

  String get cycleLabel => '$season $crop'.trim();

  Map<String, Object?> toMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      if (externalId != null) 'external_id': externalId,
      'type': type,
      'season': season,
      'crop': crop,
      'category': category,
      'amount_lkr': amountLkr,
      'note': note,
      'created_at': createdAt.toIso8601String(),
    };
  }

  factory LedgerEntry.fromMap(Map<String, Object?> map) {
    final rawType = map['type'];
    final rawExternalId = map['external_id'];
    final rawSeason = map['season'];
    final rawCrop = map['crop'];
    final rawCategory = map['category'];
    final rawAmount = map['amount_lkr'];
    final rawNote = map['note'];
    final rawCreatedAt = map['created_at'];

    if (rawType is! String || (rawType != 'income' && rawType != 'expense')) {
      throw const FormatException('Invalid ledger entry type.');
    }
    if (rawSeason is! String || rawSeason.trim().isEmpty) {
      throw const FormatException('Invalid ledger season.');
    }
    if (rawCrop is! String || rawCrop.trim().isEmpty) {
      throw const FormatException('Invalid ledger crop.');
    }
    if (rawCategory is! String || rawCategory.trim().isEmpty) {
      throw const FormatException('Invalid ledger category.');
    }
    if (rawAmount is! num || rawAmount.isNaN || rawAmount <= 0) {
      throw const FormatException('Invalid ledger amount.');
    }
    if (rawCreatedAt is! String) {
      throw const FormatException('Invalid ledger timestamp.');
    }

    final parsedDate = DateTime.tryParse(rawCreatedAt);
    if (parsedDate == null) {
      throw const FormatException('Unparseable ledger timestamp.');
    }

    return LedgerEntry(
      id: map['id'] is int ? map['id'] as int : null,
      externalId: rawExternalId is String ? rawExternalId : null,
      type: rawType,
      season: rawSeason.trim(),
      crop: rawCrop.trim(),
      category: rawCategory.trim(),
      amountLkr: rawAmount.toDouble(),
      note: rawNote is String ? rawNote.trim() : '',
      createdAt: parsedDate,
    );
  }
}
