import 'package:flutter/material.dart';
import '../main.dart';
import '../services/data_service.dart';
import '../utils/constants.dart';
import '../utils/helpers.dart';

import '../widgets/account_card.dart';
import '../widgets/transaction_tile.dart';
import '../widgets/chart_widgets.dart';

class DashboardScreen extends StatefulWidget {
  final VoidCallback onAddTransaction;

  const DashboardScreen({super.key, required this.onAddTransaction});

  @override
  State<DashboardScreen> createState() => DashboardScreenState();
}

class DashboardScreenState extends State<DashboardScreen>
    with SingleTickerProviderStateMixin {
  int _selectedTab = 0; // 0=Week, 1=Month, 2=Year, 3=All
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _tabController.addListener(() {
      if (_tabController.indexIsChanging) return;
      setState(() => _selectedTab = _tabController.index);
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void refresh() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final totalBalance = DataService.getTotalBalance();
    final monthIncome = DataService.getTotalIncome(month: now.month, year: now.year);
    final monthExpense = DataService.getTotalExpense(month: now.month, year: now.year);
    final cashFlow = monthIncome - monthExpense;
    final recentTxs = DataService.getAllTransactions().take(5).toList();

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // ─── Header ───────────────────────────
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total balance',
                    style: TextStyle(
                      color: theme.colorScheme.onSurface,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Row(
                    children: [
                      // Theme toggle
                      GestureDetector(
                        onTap: () => TrackWalletApp.of(context)?.toggleTheme(),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Icon(
                            TrackWalletApp.of(context)?.isDarkMode == true
                                ? Icons.light_mode_outlined
                                : Icons.dark_mode_outlined,
                            size: 20,
                            color: theme.colorScheme.onSurface.withAlpha(180),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      GestureDetector(
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.surface,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Icon(
                            Icons.tune_rounded,
                            size: 20,
                            color: theme.colorScheme.onSurface.withAlpha(180),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // ─── Time Period Tabs ─────────────────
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
                  tabs: const [
                    Tab(text: 'Week'),
                    Tab(text: 'Month'),
                    Tab(text: 'Year'),
                    Tab(text: 'All'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // ─── Balance ──────────────────────────
              Text(
                Helpers.formatCurrency(totalBalance),
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 32,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -1,
                ),
              ),
              Text(
                '+${Helpers.formatCurrency(monthIncome)} ${Helpers.formatMonthYear(now)}',
                style: TextStyle(
                  color: AppColors.income,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 16),

              // ─── Chart ────────────────────────────
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: _buildChart(now),
              ),
              const SizedBox(height: 20),

              // ─── Accounts Grid ────────────────────
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 10,
                crossAxisSpacing: 10,
                childAspectRatio: 2.4,
                children: AccountType.values.map((type) {
                  return AccountCard(
                    accountType: type,
                    balance: DataService.getAccountBalance(type.index),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // ─── Cash Flow ────────────────────────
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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Cash flow',
                          style: TextStyle(
                            color: theme.colorScheme.onSurface,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Icon(Icons.more_horiz, color: theme.colorScheme.onSurface.withAlpha(100)),
                      ],
                    ),
                    Text(
                      Helpers.formatMonthYear(now),
                      style: TextStyle(
                        color: theme.colorScheme.onSurface.withAlpha(100),
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    _cashFlowRow(context, Icons.arrow_circle_up_outlined, 'Income', monthIncome, AppColors.income),
                    const SizedBox(height: 10),
                    _cashFlowRow(context, Icons.arrow_circle_down_outlined, 'Expenses', monthExpense, AppColors.expense),
                    Divider(height: 24, color: theme.dividerColor),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Total:', style: TextStyle(
                          color: theme.colorScheme.onSurface.withAlpha(150),
                          fontSize: 14, fontWeight: FontWeight.w500,
                        )),
                        Text(
                          '${cashFlow >= 0 ? '+' : ''}${Helpers.formatCurrency(cashFlow)}',
                          style: TextStyle(
                            color: cashFlow >= 0 ? AppColors.income : AppColors.expense,
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // ─── Recent Transactions ──────────────
              Text(
                'Recent transactions',
                style: TextStyle(
                  color: theme.colorScheme.onSurface,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              if (recentTxs.isEmpty)
                Container(
                  padding: const EdgeInsets.all(32),
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.receipt_long_outlined, size: 40,
                          color: theme.colorScheme.onSurface.withAlpha(60)),
                      const SizedBox(height: 8),
                      Text('No transactions yet', style: TextStyle(
                        color: theme.colorScheme.onSurface.withAlpha(100),
                      )),
                      const SizedBox(height: 8),
                      TextButton(
                        onPressed: widget.onAddTransaction,
                        child: Text('Add first transaction',
                          style: TextStyle(color: theme.colorScheme.primary, fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: theme.dividerColor),
                  ),
                  child: Column(
                    children: recentTxs.map((tx) => TransactionTile(transaction: tx)).toList(),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cashFlowRow(BuildContext context, IconData icon, String label, double amount, Color color) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(icon, color: color, size: 20),
        const SizedBox(width: 8),
        Text(label, style: TextStyle(
          color: theme.colorScheme.onSurface.withAlpha(150),
          fontSize: 14,
        )),
        const Spacer(),
        Text(Helpers.formatCurrency(amount), style: TextStyle(
          color: color,
          fontSize: 14,
          fontWeight: FontWeight.w600,
        )),
      ],
    );
  }

  Widget _buildChart(DateTime now) {
    switch (_selectedTab) {
      case 0:
        return SpendingLineChart(
          data: DataService.getWeeklyExpenses(),
          isWeekly: true,
          lineColor: const Color(0xFF1565C0),
        );
      case 1:
        final dailyData = DataService.getDailyExpenses(now.month, now.year);
        final days = Helpers.daysInMonth(now);
        return SpendingLineChart(
          data: List.generate(days, (i) {
            final day = i + 1;
            return MapEntry(DateTime(now.year, now.month, day), dailyData[day] ?? 0.0);
          }),
          isWeekly: false,
          lineColor: const Color(0xFFC62828),
        );
      case 2:
      case 3:
        return MonthlyBarChart(
          expenseData: DataService.getMonthlyExpensesForYear(now.year),
          incomeData: DataService.getMonthlyIncomeForYear(now.year),
        );
      default:
        return const SizedBox();
    }
  }
}
