import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../services/data_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class AddTransactionScreen extends StatefulWidget {
  final VoidCallback? onSaved;
  const AddTransactionScreen({super.key, this.onSaved});

  @override
  State<AddTransactionScreen> createState() => _AddTransactionScreenState();
}

class _AddTransactionScreenState extends State<AddTransactionScreen> {
  int _selectedType = 1; // 0=Income, 1=Expense, 2=Transfer
  int _selectedAccount = 0;
  String _amount = '0';
  CategoryModel? _selectedCategory;
  DateTime _selectedDate = DateTime.now();
  final _noteController = TextEditingController();

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  void _onKeyPress(String key) {
    HapticFeedback.lightImpact();
    setState(() {
      if (key == '⌫') {
        _amount = _amount.length > 1 ? _amount.substring(0, _amount.length - 1) : '0';
      } else if (key == '.') {
        if (!_amount.contains('.')) _amount += '.';
      } else if (key == '✓') {
        _saveTransaction();
      } else {
        if (_amount == '0') {
          _amount = key;
        } else {
          if (_amount.contains('.')) {
            if (_amount.split('.')[1].length < 2) _amount += key;
          } else {
            _amount += key;
          }
        }
      }
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null && mounted) {
      final time = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(_selectedDate),
      );
      setState(() {
        _selectedDate = DateTime(
          picked.year, picked.month, picked.day,
          time?.hour ?? _selectedDate.hour,
          time?.minute ?? _selectedDate.minute,
        );
      });
    }
  }

  void _selectCategory() {
    final categories = DataService.getCategories(type: _selectedType == 0 ? 1 : 0);
    final theme = Theme.of(context);

    showModalBottomSheet(
      context: context,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(child: Container(
                width: 40, height: 4,
                decoration: BoxDecoration(
                  color: theme.dividerColor,
                  borderRadius: BorderRadius.circular(2),
                ),
              )),
              const SizedBox(height: 16),
              Text('Select Category', style: TextStyle(
                color: theme.colorScheme.onSurface,
                fontSize: 18, fontWeight: FontWeight.w700,
              )),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: categories.map((cat) {
                      final isSelected = _selectedCategory?.id == cat.id;
                      final color = Color(cat.color);
                      return GestureDetector(
                        onTap: () {
                          setState(() => _selectedCategory = cat);
                          Navigator.pop(ctx);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? color : theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? color : theme.dividerColor,
                              width: isSelected ? 1.5 : 1,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                IconData(cat.icon, fontFamily: 'MaterialIcons'),
                                color: isSelected ? Colors.white : color,
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Text(cat.name, style: TextStyle(
                                color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              )),
                            ],
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _saveTransaction() async {
    final amount = double.tryParse(_amount) ?? 0;
    if (amount <= 0) {
      _showMessage('Enter a valid amount', isError: true);
      return;
    }
    if (_selectedCategory == null) {
      _showMessage('Select a category', isError: true);
      return;
    }

    final tx = TransactionModel(
      id: DataService.generateId(),
      amount: amount,
      type: _selectedType,
      category: _selectedCategory!.name,
      date: _selectedDate,
      note: _noteController.text.trim(),
      account: _selectedAccount,
      categoryIcon: _selectedCategory!.icon,
      categoryColor: _selectedCategory!.color,
    );

    await DataService.addTransaction(tx);

    if (mounted) {
      _showMessage('${_selectedType == 0 ? 'Income' : 'Expense'} added!');
      widget.onSaved?.call();
      Navigator.pop(context);
    }
  }

  void _showMessage(String text, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(text, style: const TextStyle(fontWeight: FontWeight.w500)),
      backgroundColor: isError ? AppColors.expense : AppColors.income,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final typeColor = _selectedType == 0
        ? AppColors.income
        : _selectedType == 1 ? AppColors.expense : AppColors.transfer;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Transaction'),
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        children: [
          // ─── Type Toggle ────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              height: 40,
              decoration: BoxDecoration(
                color: theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: theme.dividerColor),
              ),
              child: Row(
                children: [
                  _typeTab('Income', 0, AppColors.income),
                  _typeTab('Expense', 1, AppColors.expense),
                  _typeTab('Transfer', 2, AppColors.transfer),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // ─── Date & Account Row ─────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                // Date
                GestureDetector(
                  onTap: _selectDate,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.calendar_today, size: 14,
                            color: theme.colorScheme.onSurface.withAlpha(130)),
                        const SizedBox(width: 6),
                        Text(Helpers.formatDateShort(_selectedDate),
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 13, fontWeight: FontWeight.w500,
                          )),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Time
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.access_time, size: 14,
                          color: theme.colorScheme.onSurface.withAlpha(130)),
                      const SizedBox(width: 6),
                      Text(Helpers.formatTime(_selectedDate),
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 13, fontWeight: FontWeight.w500,
                        )),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // ─── Account Chips ──────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: AccountType.values.map((type) {
                  final isSelected = _selectedAccount == type.index;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() => _selectedAccount = type.index),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                        decoration: BoxDecoration(
                          color: isSelected ? type.color : theme.colorScheme.surface,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSelected ? type.color : theme.dividerColor,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(type.icon, size: 16,
                                color: isSelected ? Colors.white : type.color),
                            const SizedBox(width: 6),
                            Text(
                              '${type.label}\n${Helpers.formatCurrencyCompact(DataService.getAccountBalance(type.index))}',
                              style: TextStyle(
                                color: isSelected ? Colors.white : theme.colorScheme.onSurface,
                                fontSize: 11, fontWeight: FontWeight.w500, height: 1.3,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // ─── Amount Display ─────────────────────
          Text(
            '₹$_amount',
            style: TextStyle(
              color: typeColor,
              fontSize: 40,
              fontWeight: FontWeight.w700,
              letterSpacing: -1,
            ),
          ),
          const SizedBox(height: 4),

          // ─── Note ───────────────────────────────
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: TextField(
              controller: _noteController,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.colorScheme.onSurface.withAlpha(130),
                fontSize: 14,
              ),
              decoration: InputDecoration(
                hintText: 'Add note...',
                hintStyle: TextStyle(color: theme.colorScheme.onSurface.withAlpha(80)),
                border: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                isDense: true,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // ─── Category Chips ─────────────────────
          GestureDetector(
            onTap: _selectCategory,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: _selectedCategory != null
                    ? Color(_selectedCategory!.color)
                    : theme.colorScheme.surface,
                borderRadius: BorderRadius.circular(20),
                border: _selectedCategory == null
                    ? Border.all(color: theme.dividerColor)
                    : null,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    _selectedCategory != null
                        ? IconData(_selectedCategory!.icon, fontFamily: 'MaterialIcons')
                        : Icons.category_outlined,
                    color: _selectedCategory != null ? Colors.white : theme.colorScheme.onSurface.withAlpha(130),
                    size: 18,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    _selectedCategory?.name ?? 'Select category',
                    style: TextStyle(
                      color: _selectedCategory != null ? Colors.white : theme.colorScheme.onSurface.withAlpha(130),
                      fontSize: 13, fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const Spacer(),

          // ─── Keypad ─────────────────────────────
          Container(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              border: Border(top: BorderSide(color: theme.dividerColor)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                children: [
                  _keypadRow(['-', '7', '8', '9', '⌫']),
                  _keypadRow(['×', '4', '5', '6', '÷']),
                  _keypadRow(['+', '1', '2', '3', '✓']),
                  _keypadRow(['', '.', '0', '', '']),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeTab(String label, int type, Color color) {
    final theme = Theme.of(context);
    final isSelected = _selectedType == type;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          _selectedType = type;
          _selectedCategory = null;
        }),
        child: Container(
          alignment: Alignment.center,
          margin: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: isSelected ? theme.colorScheme.onSurface : Colors.transparent,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Text(label, style: TextStyle(
            color: isSelected ? theme.colorScheme.surface : theme.colorScheme.onSurface.withAlpha(130),
            fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            fontSize: 13,
          )),
        ),
      ),
    );
  }

  Widget _keypadRow(List<String> keys) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: keys.map((key) {
          if (key.isEmpty) return const Expanded(child: SizedBox());

          final isAction = key == '✓';
          final isOp = ['+', '-', '×', '÷'].contains(key);

          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  onTap: isOp ? null : () => _onKeyPress(key),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    height: 50,
                    decoration: BoxDecoration(
                      color: isAction
                          ? theme.colorScheme.onSurface
                          : isOp
                              ? Colors.transparent
                              : theme.scaffoldBackgroundColor,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: key == '⌫'
                          ? Icon(Icons.backspace_outlined,
                              color: theme.colorScheme.onSurface, size: 20)
                          : key == '✓'
                              ? Icon(Icons.check,
                                  color: theme.colorScheme.surface, size: 22)
                              : Text(
                                  key,
                                  style: TextStyle(
                                    color: isOp
                                        ? theme.colorScheme.onSurface.withAlpha(80)
                                        : theme.colorScheme.onSurface,
                                    fontSize: isOp ? 18 : 20,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                    ),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}
