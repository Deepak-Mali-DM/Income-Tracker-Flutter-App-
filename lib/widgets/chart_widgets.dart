import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../utils/helpers.dart';

// ─── Spending Line Chart (clean, minimal like reference) ────
class SpendingLineChart extends StatelessWidget {
  final List<MapEntry<DateTime, double>> data;
  final bool isWeekly;
  final Color lineColor;

  const SpendingLineChart({
    super.key,
    required this.data,
    this.isWeekly = true,
    this.lineColor = const Color(0xFF1565C0),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = theme.colorScheme.onSurface.withAlpha(100);

    if (data.isEmpty) {
      return SizedBox(
        height: 200,
        child: Center(
          child: Text('No data yet', style: TextStyle(color: mutedColor)),
        ),
      );
    }

    final maxY = data.map((e) => e.value).fold(0.0, (a, b) => a > b ? a : b);
    final adjustedMax = maxY == 0 ? 100.0 : maxY * 1.2;

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: adjustedMax / 4,
            getDrawingHorizontalLine: (value) => FlLine(
              color: theme.dividerColor,
              strokeWidth: 0.5,
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 50,
                getTitlesWidget: (value, meta) {
                  return Text(
                    Helpers.formatCurrencyCompact(value),
                    style: TextStyle(color: mutedColor, fontSize: 10),
                  );
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= data.length) return const Text('');
                  return Text(
                    isWeekly
                        ? Helpers.formatDayMonth(data[idx].key)
                        : '${data[idx].key.day}',
                    style: TextStyle(color: mutedColor, fontSize: 10),
                  );
                },
              ),
            ),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          ),
          borderData: FlBorderData(show: false),
          minX: 0,
          maxX: (data.length - 1).toDouble(),
          minY: 0,
          maxY: adjustedMax,
          lineBarsData: [
            LineChartBarData(
              spots: data.asMap().entries
                  .map((e) => FlSpot(e.key.toDouble(), e.value.value))
                  .toList(),
              isCurved: false,
              color: lineColor,
              barWidth: 1.5,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: lineColor.withAlpha(15),
              ),
            ),
          ],
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipColor: (spot) => theme.colorScheme.surface,
              tooltipBorder: BorderSide(color: theme.dividerColor),
              tooltipRoundedRadius: 8,
              getTooltipItems: (spots) => spots
                  .map((s) => LineTooltipItem(
                        '${Helpers.formatDateShort(data[s.x.toInt()].key)}\n${Helpers.formatCurrency(s.y)}',
                        TextStyle(
                          color: lineColor,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ))
                  .toList(),
            ),
          ),
        ),
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
      ),
    );
  }
}

// ─── Category Donut Chart (like reference with center text) ─
class CategoryDonutChart extends StatelessWidget {
  final Map<String, Map<String, dynamic>> data;
  final double total;
  final double? secondaryTotal; // for center display

  const CategoryDonutChart({
    super.key,
    required this.data,
    required this.total,
    this.secondaryTotal,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = theme.colorScheme.onSurface.withAlpha(100);

    if (data.isEmpty) {
      return SizedBox(
        height: 220,
        child: Center(
          child: Text('No data yet', style: TextStyle(color: mutedColor)),
        ),
      );
    }

    final entries = data.entries.toList()
      ..sort((a, b) => (b.value['amount'] as double).compareTo(a.value['amount'] as double));

    return SizedBox(
      height: 240,
      child: Stack(
        alignment: Alignment.center,
        children: [
          PieChart(
            PieChartData(
              sections: entries.map((e) {
                final amount = e.value['amount'] as double;
                final color = Color(e.value['color'] as int);
                return PieChartSectionData(
                  color: color,
                  value: amount,
                  title: '',
                  radius: 24,
                  badgeWidget: _buildBadge(e.key, color, amount),
                  badgePositionPercentageOffset: 1.8,
                );
              }).toList(),
              sectionsSpace: 3,
              centerSpaceRadius: 60,
              startDegreeOffset: -90,
            ),
            duration: const Duration(milliseconds: 300),
          ),
          // Center text
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                Helpers.formatCurrency(total),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (secondaryTotal != null)
                Text(
                  Helpers.formatCurrency(secondaryTotal!),
                  style: TextStyle(color: mutedColor, fontSize: 13),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget? _buildBadge(String name, Color color, double amount) {
    final pct = total > 0 ? (amount / total * 100) : 0;
    if (pct < 5) return null;
    return Text(
      name.length > 10 ? '${name.substring(0, 8)}...' : name,
      style: TextStyle(
        color: color,
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
    );
  }
}

// ─── Monthly Bar Chart ──────────────────────────────────────
class MonthlyBarChart extends StatelessWidget {
  final Map<int, double> expenseData;
  final Map<int, double> incomeData;

  const MonthlyBarChart({
    super.key,
    required this.expenseData,
    required this.incomeData,
  });

  static const _monthLabels = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
  ];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final mutedColor = theme.colorScheme.onSurface.withAlpha(100);
    const incomeColor = Color(0xFF2E7D32);
    const expenseColor = Color(0xFFC62828);

    double maxY = 0;
    for (int i = 1; i <= 12; i++) {
      final e = expenseData[i] ?? 0;
      final inc = incomeData[i] ?? 0;
      if (e > maxY) maxY = e;
      if (inc > maxY) maxY = inc;
    }
    final adjustedMax = maxY == 0 ? 100.0 : maxY * 1.2;

    return SizedBox(
      height: 220,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: adjustedMax,
          barTouchData: BarTouchData(
            touchTooltipData: BarTouchTooltipData(
              getTooltipColor: (group) => theme.colorScheme.surface,
              tooltipBorder: BorderSide(color: theme.dividerColor),
              getTooltipItem: (group, groupIdx, rod, rodIdx) {
                final label = rodIdx == 0 ? 'Income' : 'Expense';
                return BarTooltipItem(
                  '$label\n${Helpers.formatCurrency(rod.toY)}',
                  TextStyle(
                    color: rodIdx == 0 ? incomeColor : expenseColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                );
              },
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final idx = value.toInt();
                  if (idx < 0 || idx >= 12) return const Text('');
                  return Text(_monthLabels[idx], style: TextStyle(color: mutedColor, fontSize: 10));
                },
              ),
            ),
          ),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          barGroups: List.generate(12, (i) {
            final month = i + 1;
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: incomeData[month] ?? 0,
                  color: incomeColor,
                  width: 5,
                  borderRadius: BorderRadius.circular(3),
                ),
                BarChartRodData(
                  toY: expenseData[month] ?? 0,
                  color: expenseColor,
                  width: 5,
                  borderRadius: BorderRadius.circular(3),
                ),
              ],
            );
          }),
        ),
        duration: const Duration(milliseconds: 300),
      ),
    );
  }
}
