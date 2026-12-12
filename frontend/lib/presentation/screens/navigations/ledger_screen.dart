import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/constant/app_colors.dart';
import '../../../core/models/ledger_entry.dart';
import '../../../core/services/ledger_service.dart';
import '../../../core/utils/currency_format.dart';
import '../../../widgets/bottom_navigation.dart';
import '../../../widgets/responsive_content.dart';

class LedgerScreen extends StatefulWidget {
  const LedgerScreen({super.key});

  @override
  State<LedgerScreen> createState() => _LedgerScreenState();
}

class _LedgerScreenState extends State<LedgerScreen> {
  final LedgerService _ledgerService = LedgerService();
  final List<String> _filters = ['All', 'Income', 'Expense'];

  List<LedgerEntry> _entries = <LedgerEntry>[];
  bool _isLoading = true;
  bool _isSaving = false;
  int _selectedFilterIndex = 0;

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  Future<void> _loadEntries() async {
    setState(() => _isLoading = true);
    Object? syncError;
    try {
      await _ledgerService.syncMarketplaceEntries();
    } catch (error) {
      syncError = error;
    }

    try {
      final list = await _ledgerService.getEntries();
      if (mounted) {
        setState(() => _entries = list);
      }
      if (syncError != null && mounted) {
        _showSnack('Could not sync marketplace transactions: $syncError');
      }
    } catch (error) {
      if (mounted) {
        _showSnack('Could not load ledger entries: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _formatDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  @override
  Widget build(BuildContext context) {
    final summary = _ledgerService.computeSummary(_entries);
    final selectedFilter = _filters[_selectedFilterIndex];
    final filtered = _entries.where((entry) {
      if (selectedFilter == 'All') return true;
      if (selectedFilter == 'Income') return entry.isIncome;
      return !entry.isIncome;
    }).toList();

    final latestCycle = _entries.isNotEmpty
        ? _entries.first.cycleLabel
        : 'All Cycles';

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F4),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryTextColor),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: const Text(
          'Farm Ledger',
          style: TextStyle(
            color: AppColors.primaryTextColor,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16, top: 10, bottom: 10),
            child: ElevatedButton.icon(
              onPressed: _isSaving ? null : _showAddEntryDialog,
              icon: const Icon(Icons.add, size: 18, color: Colors.white),
              label: const Text(
                'Add',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryAppColor,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                elevation: 0,
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsiveContent(
          maxWidth: 1200,
          child: RefreshIndicator(
            onRefresh: _loadEntries,
            child: Column(
              children: [
                if (_isSaving) const LinearProgressIndicator(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Financial Overview',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: AppColors.primaryTextColor,
                              ),
                            ),
                            Text(
                              latestCycle,
                              style: const TextStyle(
                                fontSize: 12,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildSummaryTile(
                                label: 'Income',
                                amount: formatLkr(summary.totalIncome),
                                color: const Color(0xFF2E7D32),
                                bgColor: const Color(0xFFE8F5E9),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildSummaryTile(
                                label: 'Expenses',
                                amount: formatLkr(summary.totalExpenses),
                                color: const Color(0xFFC62828),
                                bgColor: const Color(0xFFFFEBEE),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: _buildSummaryTile(
                                label: 'Balance',
                                amount: formatLkr(summary.balance),
                                color: summary.balance >= 0
                                    ? const Color(0xFF2E7D32)
                                    : const Color(0xFFC62828),
                                bgColor: summary.balance >= 0
                                    ? const Color(0xFFE8F5E9)
                                    : const Color(0xFFFFEBEE),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 38,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filters.length,
                    itemBuilder: (context, index) {
                      final isSelected = _selectedFilterIndex == index;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: ChoiceChip(
                          label: Text(
                            _filters[index],
                            style: TextStyle(
                              color: isSelected
                                  ? Colors.white
                                  : Colors.grey[700],
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              fontSize: 13,
                            ),
                          ),
                          selected: isSelected,
                          selectedColor: AppColors.primaryAppColor,
                          backgroundColor: const Color(0xFFEAEAEA),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: const BorderSide(color: Colors.transparent),
                          ),
                          showCheckmark: false,
                          onSelected: (_) =>
                              setState(() => _selectedFilterIndex = index),
                        ),
                      );
                    },
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: _isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : ListView.builder(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                          itemCount: filtered.isEmpty ? 3 : filtered.length + 2,
                          itemBuilder: (context, index) {
                            if (index == 0) return _buildMonthlyChart();
                            if (index == 1) return _buildCropSeasonChart();
                            if (filtered.isEmpty) {
                              return const Padding(
                                padding: EdgeInsets.symmetric(vertical: 24),
                                child: Text(
                                  'No ledger entries yet. Tap Add to record income or expense.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey),
                                ),
                              );
                            }

                            final entry = filtered[index - 2];
                            final isIncome = entry.isIncome;
                            final color = isIncome
                                ? const Color(0xFF2E7D32)
                                : const Color(0xFFC62828);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.all(14),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: isIncome
                                          ? const Color(0xFFE8F5E9)
                                          : const Color(0xFFFFEBEE),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      isIncome
                                          ? Icons.trending_up
                                          : Icons.trending_down,
                                      color: color,
                                      size: 20,
                                    ),
                                  ),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry.category,
                                          style: const TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primaryTextColor,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          '${entry.cycleLabel} · ${_formatDate(entry.createdAt)}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: Colors.grey,
                                          ),
                                        ),
                                        if (entry.note.isNotEmpty) ...[
                                          const SizedBox(height: 4),
                                          Text(
                                            entry.note,
                                            maxLines: 2,
                                            overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.grey,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Column(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Text(
                                        '${isIncome ? '+' : '-'}${formatLkr(entry.amountLkr)}',
                                        style: TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                          color: color,
                                        ),
                                      ),
                                      if (entry.id != null &&
                                          entry.externalId == null)
                                        IconButton(
                                          visualDensity: VisualDensity.compact,
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 18,
                                            color: Colors.grey,
                                          ),
                                          onPressed: () => _deleteEntry(entry),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: const CustomBottomNavigationBar(currentIndex: 0),
    );
  }

  Widget _buildSummaryTile({
    required String label,
    required String amount,
    required Color color,
    required Color bgColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyChart() {
    final now = DateTime.now();
    final months = List.generate(6, (index) {
      final date = DateTime(now.year, now.month - 5 + index);
      return _MonthlyLedgerTotals(date: date);
    });

    for (final entry in _entries) {
      for (final month in months) {
        if (entry.createdAt.year == month.date.year &&
            entry.createdAt.month == month.date.month) {
          if (entry.isIncome) {
            month.income += entry.amountLkr;
          } else {
            month.expenses += entry.amountLkr;
          }
          break;
        }
      }
    }

    final maximum = months.fold<double>(
      0,
      (value, month) => math.max(value, math.max(month.income, month.expenses)),
    );
    final double scale = maximum == 0 ? 1 : maximum.toDouble();
    const monthLabels = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return _chartCard(
      title: 'Monthly income and expenses',
      child: Column(
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _ChartLegend(color: Color(0xFF2E7D32), label: 'Income'),
              SizedBox(width: 16),
              _ChartLegend(color: Color(0xFFC62828), label: 'Expenses'),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 128,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final month in months)
                  Expanded(
                    child: Column(
                      children: [
                        Expanded(
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              _buildChartBar(
                                month.income,
                                scale,
                                const Color(0xFF2E7D32),
                              ),
                              const SizedBox(width: 3),
                              _buildChartBar(
                                month.expenses,
                                scale,
                                const Color(0xFFC62828),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          monthLabels[month.date.month - 1],
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCropSeasonChart() {
    final totals = <String, _CropSeasonTotals>{};
    for (final entry in _entries) {
      final total = totals.putIfAbsent(
        entry.cycleLabel,
        () => _CropSeasonTotals(label: entry.cycleLabel),
      );
      if (entry.isIncome) {
        total.income += entry.amountLkr;
      } else {
        total.expenses += entry.amountLkr;
      }
    }
    final cycles = totals.values.toList()
      ..sort((a, b) {
        final totalA = a.income + a.expenses;
        final totalB = b.income + b.expenses;
        return totalB.compareTo(totalA);
      });
    final maximum = cycles.fold<double>(
      0,
      (value, cycle) => math.max(value, math.max(cycle.income, cycle.expenses)),
    );
    final double scale = maximum == 0 ? 1 : maximum.toDouble();

    return _chartCard(
      title: 'Income and expenses by crop and season',
      child: cycles.isEmpty
          ? const Text(
              'Add ledger entries to see crop and season comparisons.',
              style: TextStyle(color: Colors.grey),
            )
          : Column(
              children: [
                for (final cycle in cycles) ...[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      cycle.label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                  const SizedBox(height: 6),
                  _buildHorizontalChartBar(
                    label: 'Income',
                    amount: cycle.income,
                    maximum: scale,
                    color: const Color(0xFF2E7D32),
                  ),
                  const SizedBox(height: 4),
                  _buildHorizontalChartBar(
                    label: 'Expenses',
                    amount: cycle.expenses,
                    maximum: scale,
                    color: const Color(0xFFC62828),
                  ),
                  const SizedBox(height: 12),
                ],
              ],
            ),
    );
  }

  Widget _chartCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildChartBar(double amount, double maximum, Color color) {
    final height = amount == 0 ? 0.0 : (90 * amount / maximum).toDouble();
    return Container(
      width: 8,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
      ),
    );
  }

  Widget _buildHorizontalChartBar({
    required String label,
    required double amount,
    required double maximum,
    required Color color,
  }) {
    return Row(
      children: [
        SizedBox(
          width: 58,
          child: Text(label, style: const TextStyle(fontSize: 11)),
        ),
        Expanded(
          child: LinearProgressIndicator(
            value: (amount / maximum).toDouble(),
            minHeight: 8,
            color: color,
            backgroundColor: color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(width: 8),
        Text(formatLkr(amount), style: const TextStyle(fontSize: 11)),
      ],
    );
  }

  Future<void> _showAddEntryDialog() async {
    if (_isSaving) return;
    final formKey = GlobalKey<FormState>();
    String type = 'expense';
    final seasonController = TextEditingController();
    final cropController = TextEditingController();
    final categoryController = TextEditingController();
    final amountController = TextEditingController();
    final noteController = TextEditingController();

    final created = await showDialog<LedgerEntry>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New Ledger Entry'),
          content: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: SingleChildScrollView(
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: type,
                      decoration: const InputDecoration(
                        labelText: 'Type',
                        border: OutlineInputBorder(),
                      ),
                      items: const [
                        DropdownMenuItem(
                          value: 'expense',
                          child: Text('Expense'),
                        ),
                        DropdownMenuItem(
                          value: 'income',
                          child: Text('Income'),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null) setDialogState(() => type = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: seasonController,
                      maxLength: 40,
                      decoration: const InputDecoration(
                        labelText: 'Season / Cycle',
                        hintText: 'e.g. Maha / Yala',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: cropController,
                      maxLength: 50,
                      decoration: const InputDecoration(
                        labelText: 'Crop',
                        hintText: 'e.g. Paddy, Tomato',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: categoryController,
                      maxLength: 60,
                      decoration: const InputDecoration(
                        labelText: 'Category',
                        hintText: 'e.g. Fertilizer, Labor, Harvest Sale',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) =>
                          v == null || v.trim().isEmpty ? 'Required' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Amount (LKR)',
                        border: OutlineInputBorder(),
                      ),
                      validator: (v) {
                        final parsed = double.tryParse(v?.trim() ?? '');
                        if (parsed == null || parsed <= 0) {
                          return 'Enter a valid positive amount';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: noteController,
                      maxLength: 200,
                      decoration: const InputDecoration(
                        labelText: 'Note (optional)',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final amount = double.parse(amountController.text.trim());
                Navigator.pop(
                  context,
                  LedgerEntry(
                    type: type,
                    season: seasonController.text.trim(),
                    crop: cropController.text.trim(),
                    category: categoryController.text.trim(),
                    amountLkr: amount,
                    note: noteController.text.trim(),
                    createdAt: DateTime.now(),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    seasonController.dispose();
    cropController.dispose();
    categoryController.dispose();
    amountController.dispose();
    noteController.dispose();

    if (created == null || !mounted) return;
    setState(() => _isSaving = true);
    try {
      await _ledgerService.insertEntry(created);
      await _loadEntries();
      if (mounted) {
        _showSnack('Ledger entry saved.');
      }
    } catch (error) {
      if (mounted) {
        _showSnack('Could not save entry: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _deleteEntry(LedgerEntry entry) async {
    final id = entry.id;
    if (id == null || _isSaving) return;

    setState(() => _isSaving = true);
    try {
      await _ledgerService.deleteEntry(id);
      await _loadEntries();
      if (mounted) {
        _showSnack('Entry removed.');
      }
    } catch (error) {
      if (mounted) {
        _showSnack('Could not delete entry: $error');
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }
}

class _MonthlyLedgerTotals {
  _MonthlyLedgerTotals({required this.date});

  final DateTime date;
  double income = 0;
  double expenses = 0;
}

class _CropSeasonTotals {
  _CropSeasonTotals({required this.label});

  final String label;
  double income = 0;
  double expenses = 0;
}

class _ChartLegend extends StatelessWidget {
  const _ChartLegend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 5),
        Text(label, style: const TextStyle(fontSize: 11)),
      ],
    );
  }
}
