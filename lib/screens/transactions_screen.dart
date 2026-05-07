import 'package:flutter/material.dart';
import '../models/transaction_model.dart';
import '../services/data_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/transaction_tile.dart';

class TransactionsScreen extends StatefulWidget {
  const TransactionsScreen({super.key});

  @override
  State<TransactionsScreen> createState() => TransactionsScreenState();
}

class TransactionsScreenState extends State<TransactionsScreen> {
  String _searchQuery = '';
  int? _filterType;
  DateTimeRange? _dateRange;
  int _selectedYear = DateTime.now().year;

  void refresh() {
    if (mounted) setState(() {});
  }

  List<TransactionModel> _getFiltered() {
    var txs = DataService.getAllTransactions();

    if (_searchQuery.isNotEmpty) {
      final q = _searchQuery.toLowerCase();
      txs = txs.where((t) =>
          t.category.toLowerCase().contains(q) ||
          t.note.toLowerCase().contains(q)).toList();
    }
    if (_filterType != null) {
      txs = txs.where((t) => t.type == _filterType).toList();
    }
    if (_dateRange != null) {
      txs = txs.where((t) =>
          t.date.isAfter(_dateRange!.start.subtract(const Duration(days: 1))) &&
          t.date.isBefore(_dateRange!.end.add(const Duration(days: 1)))).toList();
    }
    return txs;
  }

  Map<String, List<TransactionModel>> _groupByDate(List<TransactionModel> txs) {
    final map = <String, List<TransactionModel>>{};
    for (final tx in txs) {
      final key = Helpers.formatDate(tx.date);
      map.putIfAbsent(key, () => []).add(tx);
    }
    return map;
  }

  void _deleteTransaction(TransactionModel tx) {
    final theme = Theme.of(context);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: theme.colorScheme.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text('Delete Transaction', style: TextStyle(color: theme.colorScheme.onSurface)),
        content: Text('Delete ${tx.category} — ${Helpers.formatCurrency(tx.amount)}?',
          style: TextStyle(color: theme.colorScheme.onSurface.withAlpha(150))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: TextStyle(color: theme.colorScheme.onSurface.withAlpha(130)))),
          TextButton(onPressed: () {
            DataService.deleteTransaction(tx.id);
            Navigator.pop(ctx);
            setState(() {});
          }, child: const Text('Delete', style: TextStyle(color: AppColors.expense))),
        ],
      ),
    );
  }

  Future<void> _pickDateRange() async {
    final picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
      initialDateRange: _dateRange,
    );
    if (picked != null) setState(() => _dateRange = picked);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final txs = _getFiltered();
    final grouped = _groupByDate(txs);

    // Summary for filtered results
    final totalIncome = txs.where((t) => t.isIncome).fold(0.0, (s, t) => s + t.amount);
    final totalExpense = txs.where((t) => t.isExpense).fold(0.0, (s, t) => s + t.amount);
    final net = totalIncome - totalExpense;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 42,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: TextField(
                        onChanged: (v) => setState(() => _searchQuery = v),
                        style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: 'Search',
                          prefixIcon: Icon(Icons.search, color: theme.colorScheme.onSurface.withAlpha(100), size: 20),
                          border: InputBorder.none,
                          contentPadding: const EdgeInsets.symmetric(vertical: 10),
                          isDense: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    child: Container(
                      height: 42, width: 42,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: Icon(Icons.grid_view_rounded, size: 20,
                          color: theme.colorScheme.onSurface.withAlpha(130)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  GestureDetector(
                    onTap: _pickDateRange,
                    child: Container(
                      height: 42, width: 42,
                      decoration: BoxDecoration(
                        color: theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: _dateRange != null ? theme.colorScheme.onSurface : theme.dividerColor),
                      ),
                      child: Icon(Icons.tune, size: 20,
                          color: theme.colorScheme.onSurface.withAlpha(130)),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Year nav + Summary
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Icon(Icons.calendar_today, size: 14,
                      color: theme.colorScheme.onSurface.withAlpha(130)),
                  const SizedBox(width: 6),
                  Text('$_selectedYear', style: TextStyle(
                    color: theme.colorScheme.onSurface, fontSize: 13, fontWeight: FontWeight.w500)),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.chevron_left, size: 20, color: theme.colorScheme.onSurface),
                    onPressed: () => setState(() => _selectedYear--),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right, size: 20, color: theme.colorScheme.onSurface),
                    onPressed: () => setState(() => _selectedYear++),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                ],
              ),
            ),

            // Summary row
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Text(Helpers.formatCurrency(totalIncome),
                    style: const TextStyle(color: AppColors.income, fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 16),
                  Text(Helpers.formatCurrency(totalExpense),
                    style: const TextStyle(color: AppColors.expense, fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(width: 16),
                  Text('Σ ${net >= 0 ? '+' : ''}${Helpers.formatCurrency(net)}',
                    style: TextStyle(
                      color: net >= 0 ? AppColors.income : AppColors.expense,
                      fontSize: 12, fontWeight: FontWeight.w700)),
                ],
              ),
            ),
            const SizedBox(height: 6),

            // Filter chips
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  _chip('All', _filterType == null, () => setState(() => _filterType = null)),
                  _chip('Income', _filterType == 0, () => setState(() => _filterType = _filterType == 0 ? null : 0)),
                  _chip('Expense', _filterType == 1, () => setState(() => _filterType = _filterType == 1 ? null : 1)),
                  if (_dateRange != null)
                    _chip('Clear dates', true, () => setState(() => _dateRange = null), isRemove: true),
                ],
              ),
            ),
            const SizedBox(height: 8),

            // Transaction list
            Expanded(
              child: txs.isEmpty
                  ? Center(child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.search_off, size: 40,
                            color: theme.colorScheme.onSurface.withAlpha(60)),
                        const SizedBox(height: 8),
                        Text('No transactions found',
                          style: TextStyle(color: theme.colorScheme.onSurface.withAlpha(100))),
                      ],
                    ))
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                      itemCount: grouped.length,
                      itemBuilder: (context, index) {
                        final entry = grouped.entries.elementAt(index);
                        final dayTotal = entry.value.fold(0.0, (sum, t) =>
                            sum + (t.isIncome ? t.amount : -t.amount));
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(entry.key, style: TextStyle(
                                    color: theme.colorScheme.onSurface.withAlpha(120),
                                    fontSize: 12, fontWeight: FontWeight.w600)),
                                  Text(
                                    '${dayTotal >= 0 ? '+' : ''}${Helpers.formatCurrency(dayTotal)}',
                                    style: TextStyle(
                                      color: dayTotal >= 0 ? AppColors.income : AppColors.expense,
                                      fontSize: 12, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),
                            ...entry.value.map((tx) => TransactionTile(
                              transaction: tx,
                              onLongPress: () => _deleteTransaction(tx),
                            )),
                            Divider(height: 1, color: theme.dividerColor),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _chip(String label, bool isSelected, VoidCallback onTap, {bool isRemove = false}) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.onSurface : theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isSelected ? theme.colorScheme.onSurface : theme.dividerColor),
          ),
          child: Text(label, style: TextStyle(
            color: isSelected ? theme.colorScheme.surface : theme.colorScheme.onSurface.withAlpha(130),
            fontSize: 12, fontWeight: FontWeight.w500,
          )),
        ),
      ),
    );
  }
}
