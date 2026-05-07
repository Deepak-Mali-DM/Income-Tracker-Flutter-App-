import 'package:flutter/material.dart';
import '../services/data_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';
import '../widgets/chart_widgets.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => AnalyticsScreenState();
}

class AnalyticsScreenState extends State<AnalyticsScreen>
    with SingleTickerProviderStateMixin {
  int _selectedYear = DateTime.now().year;
  int _selectedTab = 0; // 0=Income, 1=Expenses, 2=Total
  late TabController _tabController;

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _tabController.addListener(() {
      if (!_tabController.indexIsChanging) {
        setState(() => _selectedTab = _tabController.index);
      }
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();

    // Yearly totals
    final yearIncome = DataService.getMonthlyIncomeForYear(_selectedYear);
    final yearExpense = DataService.getMonthlyExpensesForYear(_selectedYear);
    final totalIncome = yearIncome.values.fold(0.0, (s, v) => s + v);
    final totalExpense = yearExpense.values.fold(0.0, (s, v) => s + v);
    final total = totalIncome - totalExpense;

    // Averages
    final monthsWithData = <int>{...yearIncome.keys, ...yearExpense.keys}.length;
    final daysInYear = _selectedYear == now.year ? now.difference(DateTime(_selectedYear, 1, 1)).inDays + 1 : 365;
    final weeksInPeriod = (daysInYear / 7).ceil();

    final dailyAvgIncome = daysInYear > 0 ? totalIncome / daysInYear : 0.0;
    final dailyAvgExpense = daysInYear > 0 ? totalExpense / daysInYear : 0.0;
    final weeklyAvgIncome = weeksInPeriod > 0 ? totalIncome / weeksInPeriod : 0.0;
    final weeklyAvgExpense = weeksInPeriod > 0 ? totalExpense / weeksInPeriod : 0.0;
    final monthlyAvgIncome = monthsWithData > 0 ? totalIncome / monthsWithData : 0.0;
    final monthlyAvgExpense = monthsWithData > 0 ? totalExpense / monthsWithData : 0.0;

    // Choose chart data based on tab
    Color chartLineColor;
    Map<int, double> chartData;
    switch (_selectedTab) {
      case 0:
        chartData = yearIncome;
        chartLineColor = AppColors.income;
        break;
      case 1:
        chartData = yearExpense;
        chartLineColor = AppColors.expense;
        break;
      default:
        // Combine into net
        chartData = {};
        for (int m = 1; m <= 12; m++) {
          chartData[m] = (yearIncome[m] ?? 0) - (yearExpense[m] ?? 0);
        }
        chartLineColor = const Color(0xFF1565C0);
    }

    // Convert to line chart data
    final lineData = List.generate(12, (i) {
      final month = i + 1;
      return MapEntry(DateTime(_selectedYear, month, 1), chartData[month] ?? 0.0);
    });

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Analytics', style: TextStyle(
                color: theme.colorScheme.onSurface, fontSize: 24,
                fontWeight: FontWeight.w700, letterSpacing: -0.5,
              )),
              const SizedBox(height: 12),

              // Year navigation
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
                    onPressed: () => setState(() => _selectedYear--),
                    visualDensity: VisualDensity.compact,
                  ),
                  IconButton(
                    icon: Icon(Icons.chevron_right, color: theme.colorScheme.onSurface),
                    onPressed: () => setState(() => _selectedYear++),
                    visualDensity: VisualDensity.compact,
                  ),
                  Icon(Icons.tune, size: 20,
                      color: theme.colorScheme.onSurface.withAlpha(130)),
                ],
              ),
              const SizedBox(height: 12),

              // Tabs: Income, Expenses, Total
              Container(
                height: 36,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: TabBar(
                  controller: _tabController,
                  indicator: BoxDecoration(
                    color: theme.colorScheme.onSurface,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  indicatorSize: TabBarIndicatorSize.tab,
                  dividerColor: Colors.transparent,
                  labelColor: theme.colorScheme.surface,
                  unselectedLabelColor: theme.colorScheme.onSurface.withAlpha(130),
                  labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
                  unselectedLabelStyle: const TextStyle(fontWeight: FontWeight.w400, fontSize: 13),
                  padding: const EdgeInsets.all(2),
                  tabs: const [Tab(text: 'Income'), Tab(text: 'Expenses'), Tab(text: 'Total')],
                ),
              ),
              const SizedBox(height: 16),

              // Chart
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: SpendingLineChart(
                  data: lineData,
                  isWeekly: false,
                  lineColor: chartLineColor,
                ),
              ),
              const SizedBox(height: 24),

              // Cash flow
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
                    Text('Cash flow', style: TextStyle(
                      color: theme.colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.w700)),
                    Text('$_selectedYear', style: TextStyle(
                      color: theme.colorScheme.onSurface.withAlpha(100), fontSize: 13)),
                    const SizedBox(height: 14),
                    _dataRow(context, 'Income', totalIncome, AppColors.income),
                    const SizedBox(height: 8),
                    _dataRow(context, 'Expenses', totalExpense, AppColors.expense),
                    Divider(height: 20, color: theme.dividerColor),
                    _dataRow(context, 'Total:', total, total >= 0 ? AppColors.income : AppColors.expense),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Averages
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
                    Text('Average', style: TextStyle(
                      color: theme.colorScheme.onSurface, fontSize: 16, fontWeight: FontWeight.w700)),
                    Text('$_selectedYear', style: TextStyle(
                      color: theme.colorScheme.onSurface.withAlpha(100), fontSize: 13)),
                    const SizedBox(height: 14),
                    _avgHeader(context),
                    const SizedBox(height: 8),
                    _avgRow(context, 'Day', dailyAvgIncome, dailyAvgExpense),
                    const SizedBox(height: 6),
                    _avgRow(context, 'Week', weeklyAvgIncome, weeklyAvgExpense),
                    const SizedBox(height: 6),
                    _avgRow(context, 'Month', monthlyAvgIncome, monthlyAvgExpense),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _dataRow(BuildContext context, String label, double amount, Color color) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(children: [
          if (label == 'Income')
            Icon(Icons.arrow_circle_up_outlined, color: color, size: 18)
          else if (label == 'Expenses')
            Icon(Icons.arrow_circle_down_outlined, color: color, size: 18)
          else
            const SizedBox(width: 18),
          const SizedBox(width: 8),
          Text(label, style: TextStyle(
            color: theme.colorScheme.onSurface.withAlpha(150), fontSize: 14)),
        ]),
        Text(Helpers.formatCurrency(amount), style: TextStyle(
          color: color, fontSize: 14, fontWeight: FontWeight.w600)),
      ],
    );
  }

  Widget _avgHeader(BuildContext context) {
    return Row(
      children: [
        const Expanded(flex: 2, child: SizedBox()),
        Expanded(child: Text('Income', textAlign: TextAlign.end,
          style: TextStyle(color: AppColors.income, fontSize: 12, fontWeight: FontWeight.w600))),
        const SizedBox(width: 12),
        Expanded(child: Text('Expense', textAlign: TextAlign.end,
          style: TextStyle(color: AppColors.expense, fontSize: 12, fontWeight: FontWeight.w600))),
      ],
    );
  }

  Widget _avgRow(BuildContext context, String label, double incomeVal, double expenseVal) {
    final t = Theme.of(context);
    return Row(
      children: [
        Expanded(flex: 2, child: Text(label, style: TextStyle(
          color: t.colorScheme.onSurface.withAlpha(150), fontSize: 14))),
        Expanded(child: Text(Helpers.formatCurrency(incomeVal), textAlign: TextAlign.end,
          style: TextStyle(color: t.colorScheme.onSurface, fontSize: 13))),
        const SizedBox(width: 12),
        Expanded(child: Text(Helpers.formatCurrency(expenseVal), textAlign: TextAlign.end,
          style: TextStyle(color: t.colorScheme.onSurface, fontSize: 13))),
      ],
    );
  }
}
