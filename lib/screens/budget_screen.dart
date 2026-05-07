import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../services/data_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

class BudgetScreen extends StatefulWidget {
  const BudgetScreen({super.key});

  @override
  State<BudgetScreen> createState() => BudgetScreenState();
}

class BudgetScreenState extends State<BudgetScreen> {
  void refresh() {
    if (mounted) setState(() {});
  }

  void _showSetBudgetDialog() {
    final now = DateTime.now();
    final theme = Theme.of(context);
    final controller = TextEditingController();
    final existing = DataService.getBudgetForMonth(now.month, now.year);
    if (existing != null) controller.text = existing.limit.toStringAsFixed(0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: theme.scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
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
              Text('Set Budget for ${Helpers.formatMonthYear(now)}', style: TextStyle(
                color: theme.colorScheme.onSurface, fontSize: 18, fontWeight: FontWeight.w700)),
              const SizedBox(height: 16),
              TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                style: TextStyle(color: theme.colorScheme.onSurface, fontSize: 22),
                decoration: InputDecoration(
                  hintText: 'Budget amount',
                  prefixText: '₹ ',
                  prefixStyle: TextStyle(color: theme.colorScheme.onSurface, fontSize: 22),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(width: double.infinity, height: 48,
                child: ElevatedButton(
                  onPressed: () {
                    final val = double.tryParse(controller.text);
                    if (val != null && val > 0) {
                      DataService.setBudget(month: now.month, year: now.year, limit: val);
                      Navigator.pop(ctx);
                      setState(() {});
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.onSurface,
                    foregroundColor: theme.colorScheme.surface,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: const Text('Save Budget', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                )),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final budget = DataService.getBudgetForMonth(now.month, now.year);
    final spent = DataService.getBudgetSpent(now.month, now.year);
    final limit = budget?.limit ?? 0;
    final remaining = limit - spent;
    final daysLeft = Helpers.daysRemainingInMonth(now);
    final dailyAvg = now.day > 0 ? spent / now.day : 0.0;
    final dailyOptimal = daysLeft > 0 && remaining > 0 ? remaining / daysLeft : 0.0;
    final isOverBudget = remaining < 0;

    // Category breakdown for budget
    final catBreakdown = DataService.getCategoryBreakdownDetailed(
      type: 1, month: now.month, year: now.year);
    final sortedCats = catBreakdown.entries.toList()
      ..sort((a, b) => (b.value['amount'] as double).compareTo(a.value['amount'] as double));

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Budget', style: TextStyle(
                    color: theme.colorScheme.onSurface, fontSize: 24,
                    fontWeight: FontWeight.w700, letterSpacing: -0.5)),
                  GestureDetector(
                    onTap: _showSetBudgetDialog,
                    child: Icon(Icons.edit_outlined, size: 22,
                        color: theme.colorScheme.onSurface.withAlpha(150)),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(Helpers.formatMonthYear(now), style: TextStyle(
                color: theme.colorScheme.onSurface.withAlpha(100), fontSize: 14)),
              const SizedBox(height: 20),

              if (budget == null) ...[
                // No budget
                Container(
                  padding: const EdgeInsets.all(32),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Column(children: [
                    Icon(Icons.account_balance_wallet_outlined, size: 48,
                        color: theme.colorScheme.onSurface.withAlpha(60)),
                    const SizedBox(height: 12),
                    Text('No budget set', style: TextStyle(
                      color: theme.colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text('Set a monthly budget to track your spending',
                      style: TextStyle(color: theme.colorScheme.onSurface.withAlpha(100), fontSize: 13),
                      textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: _showSetBudgetDialog,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: theme.colorScheme.onSurface,
                        foregroundColor: theme.colorScheme.surface,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      ),
                      child: const Text('Set Budget', style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                  ]),
                ),
              ] else ...[
                // Budget header
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${Helpers.formatCurrency(spent)} /${Helpers.formatCurrency(limit)}',
                        style: TextStyle(
                          color: theme.colorScheme.onSurface,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Budget spending line chart
                      SizedBox(
                        height: 160,
                        child: _buildBudgetChart(context, now, limit),
                      ),
                      const SizedBox(height: 16),

                      // Stats row
                      Row(
                        children: [
                          _statItem(context, Helpers.formatCurrency(remaining.abs()),
                              isOverBudget ? 'Over budget' : 'Left to spend',
                              isOverBudget ? AppColors.expense : AppColors.income),
                          _statItem(context, Helpers.formatCurrency(dailyAvg),
                              'Daily average', const Color(0xFF1565C0)),
                          _statItem(context, Helpers.formatCurrency(dailyOptimal),
                              'Daily optimal', AppColors.income),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Category-wise spending
                Text('Spending by category', style: TextStyle(
                  color: theme.colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),

                ...sortedCats.map((entry) {
                  final amount = entry.value['amount'] as double;
                  final icon = entry.value['icon'] as int;
                  final color = Color(entry.value['color'] as int);
                  final pct = limit > 0 ? (amount / limit * 100) : 0.0;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Row(
                      children: [
                        Container(
                          width: 36, height: 36,
                          decoration: BoxDecoration(
                            color: color.withAlpha(20),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(IconData(icon, fontFamily: 'MaterialIcons'),
                              color: color, size: 18),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(entry.key, style: TextStyle(
                                    color: theme.colorScheme.onSurface, fontSize: 14,
                                    fontWeight: FontWeight.w500)),
                                  Text(Helpers.formatCurrency(amount), style: TextStyle(
                                    color: AppColors.expense, fontSize: 14,
                                    fontWeight: FontWeight.w600)),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Expanded(
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(2),
                                      child: LinearProgressIndicator(
                                        value: (pct / 100).clamp(0.0, 1.0),
                                        backgroundColor: theme.dividerColor,
                                        valueColor: AlwaysStoppedAnimation(color),
                                        minHeight: 4,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Text('${pct.toStringAsFixed(0)}%', style: TextStyle(
                                    color: theme.colorScheme.onSurface.withAlpha(100),
                                    fontSize: 12)),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBudgetChart(BuildContext context, DateTime now, double limit) {
    final theme = Theme.of(context);
    final daysInMonth = Helpers.daysInMonth(now);
    final dailyExpenses = DataService.getDailyExpenses(now.month, now.year);

    // Cumulative spending
    double cumulative = 0;
    final spots = <FlSpot>[];
    for (int d = 1; d <= now.day; d++) {
      cumulative += dailyExpenses[d] ?? 0;
      spots.add(FlSpot(d.toDouble(), cumulative));
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true, reservedSize: 50,
            getTitlesWidget: (v, m) => Text(Helpers.formatCurrencyCompact(v),
              style: TextStyle(color: theme.colorScheme.onSurface.withAlpha(80), fontSize: 10)),
          )),
          bottomTitles: AxisTitles(sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (v, m) {
              final d = v.toInt();
              if (d == 1 || d == daysInMonth ~/ 3 || d == daysInMonth * 2 ~/ 3 || d == daysInMonth) {
                return Text('${now.month}/$d', style: TextStyle(
                  color: theme.colorScheme.onSurface.withAlpha(80), fontSize: 10));
              }
              return const SizedBox();
            },
          )),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: false),
        minX: 1,
        maxX: daysInMonth.toDouble(),
        minY: 0,
        maxY: limit * 1.1,
        extraLinesData: ExtraLinesData(
          horizontalLines: [
            HorizontalLine(
              y: limit,
              color: AppColors.expense.withAlpha(100),
              strokeWidth: 1,
              dashArray: [6, 4],
              label: HorizontalLineLabel(
                show: true,
                labelResolver: (line) => 'Limit',
                style: TextStyle(color: AppColors.expense, fontSize: 10, fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots.isEmpty ? [const FlSpot(1, 0)] : spots,
            isCurved: true,
            curveSmoothness: 0.2,
            color: AppColors.income,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: AppColors.income.withAlpha(20),
            ),
          ),
        ],
        lineTouchData: LineTouchData(
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (_) => theme.colorScheme.surface,
            tooltipBorder: BorderSide(color: theme.dividerColor),
            getTooltipItems: (spots) => spots.map((s) => LineTooltipItem(
              'Day ${s.x.toInt()}\n${Helpers.formatCurrency(s.y)}',
              TextStyle(color: theme.colorScheme.onSurface, fontSize: 12, fontWeight: FontWeight.w600),
            )).toList(),
          ),
        ),
      ),
    );
  }

  Widget _statItem(BuildContext context, String value, String label, Color color) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        children: [
          Text(value, style: TextStyle(color: color, fontSize: 14, fontWeight: FontWeight.w700)),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(
            color: theme.colorScheme.onSurface.withAlpha(100), fontSize: 11),
            textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
