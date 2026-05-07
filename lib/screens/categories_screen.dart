import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../models/category_model.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/chart_widgets.dart';

class CategoriesScreen extends StatefulWidget {
  const CategoriesScreen({super.key});

  @override
  State<CategoriesScreen> createState() => CategoriesScreenState();
}

class CategoriesScreenState extends State<CategoriesScreen> {
  int _selectedYear = DateTime.now().year;
  int _selectedMonth = DateTime.now().month;

  void refresh() {
    if (mounted) setState(() {});
  }

  void _changeMonth(int delta) {
    setState(() {
      _selectedMonth += delta;
      if (_selectedMonth > 12) { _selectedMonth = 1; _selectedYear++; }
      if (_selectedMonth < 1) { _selectedMonth = 12; _selectedYear--; }
    });
  }

  void _showAddCategoryDialog() {
    final nameController = TextEditingController();
    final theme = Theme.of(context);
    int selectedIcon = 0xe39d;
    int selectedColor = 0xFF546E7A;

    final iconOptions = [
      0xe532, 0xe1d5, 0xef3e, 0xef63, 0xe40f, 0xe4c1,
      0xe80c, 0xe318, 0xf1cc, 0xe39d, 0xe0b0, 0xe8f9,
      0xe325, 0xe894, 0xe63b, 0xe559, 0xe84f, 0xe545,
    ];
    final colorOptions = [
      0xFFE65100, 0xFF1565C0, 0xFF6A1B9A, 0xFF2E7D32,
      0xFFAD1457, 0xFF00838F, 0xFF283593, 0xFF4E342E,
      0xFF558B2F, 0xFF546E7A, 0xFFC62828, 0xFF0277BD,
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(builder: (ctx, setModalState) {
          return Padding(
            padding: EdgeInsets.only(
              left: 20, right: 20, top: 20,
              bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(child: Container(width: 40, height: 4,
                  decoration: BoxDecoration(color: theme.dividerColor, borderRadius: BorderRadius.circular(2)))),
                const SizedBox(height: 16),
                Text('Add Category', style: TextStyle(
                  color: theme.colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 16),
                TextField(
                  controller: nameController,
                  style: TextStyle(color: theme.colorScheme.onSurface),
                  decoration: const InputDecoration(hintText: 'Category name'),
                ),
                const SizedBox(height: 16),
                Text('Icon', style: TextStyle(color: theme.colorScheme.onSurface.withAlpha(130), fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: iconOptions.map((code) {
                  final isSel = selectedIcon == code;
                  return GestureDetector(
                    onTap: () => setModalState(() => selectedIcon = code),
                    child: Container(width: 42, height: 42,
                      decoration: BoxDecoration(
                        color: isSel ? theme.colorScheme.onSurface.withAlpha(20) : theme.colorScheme.surface,
                        borderRadius: BorderRadius.circular(10),
                        border: isSel ? Border.all(color: theme.colorScheme.onSurface, width: 1.5) : Border.all(color: theme.dividerColor),
                      ),
                      child: Icon(IconData(code, fontFamily: 'MaterialIcons'),
                        color: isSel ? theme.colorScheme.onSurface : theme.colorScheme.onSurface.withAlpha(130), size: 20)),
                  );
                }).toList()),
                const SizedBox(height: 16),
                Text('Color', style: TextStyle(color: theme.colorScheme.onSurface.withAlpha(130), fontSize: 13)),
                const SizedBox(height: 8),
                Wrap(spacing: 8, runSpacing: 8, children: colorOptions.map((c) {
                  final isSel = selectedColor == c;
                  return GestureDetector(
                    onTap: () => setModalState(() => selectedColor = c),
                    child: Container(width: 34, height: 34,
                      decoration: BoxDecoration(
                        color: Color(c), shape: BoxShape.circle,
                        border: isSel ? Border.all(color: theme.colorScheme.onSurface, width: 3) : null)),
                  );
                }).toList()),
                const SizedBox(height: 20),
                SizedBox(width: double.infinity, height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (nameController.text.trim().isEmpty) return;
                      DataService.addCategory(CategoryModel(
                        id: DataService.generateId(),
                        name: nameController.text.trim(),
                        icon: selectedIcon, color: selectedColor, type: 0,
                      ));
                      Navigator.pop(ctx);
                      setState(() {});
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.onSurface,
                      foregroundColor: theme.colorScheme.surface,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Add Category', style: TextStyle(fontWeight: FontWeight.w600)),
                  )),
              ],
            ),
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final breakdown = DataService.getCategoryBreakdownDetailed(
      type: 1, month: _selectedMonth, year: _selectedYear,
    );
    final incomeBreakdown = DataService.getCategoryBreakdownDetailed(
      type: 0, month: _selectedMonth, year: _selectedYear,
    );
    final totalExpense = breakdown.values.fold(0.0, (sum, v) => sum + (v['amount'] as double));
    final totalIncome = incomeBreakdown.values.fold(0.0, (sum, v) => sum + (v['amount'] as double));
    final sortedEntries = breakdown.entries.toList()
      ..sort((a, b) => (b.value['amount'] as double).compareTo(a.value['amount'] as double));

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Categories', style: TextStyle(
                    color: theme.colorScheme.onSurface, fontSize: 24,
                    fontWeight: FontWeight.w700, letterSpacing: -0.5,
                  )),
                  GestureDetector(
                    onTap: _showAddCategoryDialog,
                    child: Icon(Icons.edit_outlined, size: 22,
                        color: theme.colorScheme.onSurface.withAlpha(150)),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Month navigation
              Row(
                children: [
                  Icon(Icons.calendar_today, size: 16,
                      color: theme.colorScheme.onSurface.withAlpha(130)),
                  const SizedBox(width: 6),
                  Text('$_selectedYear', style: TextStyle(
                    color: theme.colorScheme.onSurface, fontSize: 14, fontWeight: FontWeight.w500)),
                  const Spacer(),
                  IconButton(
                    icon: Icon(Icons.chevron_left, color: theme.colorScheme.onSurface),
                    onPressed: () => _changeMonth(-1),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right, color: theme.colorScheme.onSurface),
                    onPressed: () => _changeMonth(1),
                    visualDensity: VisualDensity.compact,
                  ),
                  Icon(Icons.tune, size: 20,
                      color: theme.colorScheme.onSurface.withAlpha(130)),
                ],
              ),
              const SizedBox(height: 16),

              // Donut Chart
              CategoryDonutChart(
                data: breakdown,
                total: totalExpense,
                secondaryTotal: totalIncome,
              ),
              const SizedBox(height: 20),

              // Category List
              ...sortedEntries.map((entry) {
                final amount = entry.value['amount'] as double;
                final icon = entry.value['icon'] as int;
                final color = Color(entry.value['color'] as int);
                final pct = Helpers.safePercentage(amount, totalExpense);

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Row(
                    children: [
                      Container(
                        width: 40, height: 40,
                        decoration: BoxDecoration(
                          color: color.withAlpha(20),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(IconData(icon, fontFamily: 'MaterialIcons'),
                            color: color, size: 20),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(entry.key, style: TextStyle(
                                  color: theme.colorScheme.onSurface,
                                  fontSize: 14, fontWeight: FontWeight.w500,
                                )),
                                Text(Helpers.formatCurrency(amount), style: TextStyle(
                                  color: AppColors.expense,
                                  fontSize: 14, fontWeight: FontWeight.w600,
                                )),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                Expanded(
                                  flex: pct.round().clamp(1, 100),
                                  child: Container(
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: color,
                                      borderRadius: BorderRadius.circular(2),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  flex: (100 - pct.round()).clamp(0, 99),
                                  child: const SizedBox(),
                                ),
                                const SizedBox(width: 8),
                                Text('${pct.toStringAsFixed(0)}%', style: TextStyle(
                                  color: theme.colorScheme.onSurface.withAlpha(100),
                                  fontSize: 12,
                                )),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }),

              if (sortedEntries.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  width: double.infinity,
                  child: Column(children: [
                    Icon(Icons.pie_chart_outline, size: 40,
                        color: theme.colorScheme.onSurface.withAlpha(60)),
                    const SizedBox(height: 8),
                    Text('No expenses this month',
                      style: TextStyle(color: theme.colorScheme.onSurface.withAlpha(100))),
                  ]),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
