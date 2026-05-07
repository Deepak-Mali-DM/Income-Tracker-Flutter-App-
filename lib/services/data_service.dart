import 'package:hive/hive.dart';
import 'package:uuid/uuid.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import 'hive_service.dart';

class DataService {
  static const _uuid = Uuid();

  // ─── Transactions ─────────────────────────────────────────
  static Box<TransactionModel> get _txBox => HiveService.getTransactions();

  static List<TransactionModel> getAllTransactions() {
    final list = _txBox.values.toList();
    list.sort((a, b) => b.date.compareTo(a.date));
    return list;
  }

  static List<TransactionModel> getTransactionsForMonth(int month, int year) {
    return getAllTransactions()
        .where((t) => t.date.month == month && t.date.year == year)
        .toList();
  }

  static List<TransactionModel> getTransactionsForDateRange(
      DateTime start, DateTime end) {
    return getAllTransactions()
        .where((t) =>
            t.date.isAfter(start.subtract(const Duration(days: 1))) &&
            t.date.isBefore(end.add(const Duration(days: 1))))
        .toList();
  }

  static List<TransactionModel> getTransactionsByCategory(String category) {
    return getAllTransactions()
        .where((t) => t.category == category)
        .toList();
  }

  static Future<void> addTransaction(TransactionModel tx) async {
    await _txBox.put(tx.id, tx);
  }

  static Future<void> updateTransaction(TransactionModel tx) async {
    await _txBox.put(tx.id, tx);
  }

  static Future<void> deleteTransaction(String id) async {
    await _txBox.delete(id);
  }

  static String generateId() => _uuid.v4();

  // ─── Summaries ────────────────────────────────────────────
  static double getTotalIncome({int? month, int? year}) {
    final txs = (month != null && year != null)
        ? getTransactionsForMonth(month, year)
        : getAllTransactions();
    return txs
        .where((t) => t.isIncome)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  static double getTotalExpense({int? month, int? year}) {
    final txs = (month != null && year != null)
        ? getTransactionsForMonth(month, year)
        : getAllTransactions();
    return txs
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  static double getTotalBalance() {
    return getTotalIncome() - getTotalExpense();
  }

  static double getAccountBalance(int accountType) {
    final txs = getAllTransactions();
    double income = txs
        .where((t) => t.isIncome && t.account == accountType)
        .fold(0.0, (sum, t) => sum + t.amount);
    double expense = txs
        .where((t) => t.isExpense && t.account == accountType)
        .fold(0.0, (sum, t) => sum + t.amount);
    return income - expense;
  }

  // ─── Category Breakdown ──────────────────────────────────
  static Map<String, double> getCategoryBreakdown(
      {required int type, int? month, int? year}) {
    final txs = (month != null && year != null)
        ? getTransactionsForMonth(month, year)
        : getAllTransactions();

    final map = <String, double>{};
    for (final t in txs.where((t) => t.type == type)) {
      map[t.category] = (map[t.category] ?? 0) + t.amount;
    }
    return map;
  }

  static Map<String, Map<String, dynamic>> getCategoryBreakdownDetailed(
      {required int type, int? month, int? year}) {
    final txs = (month != null && year != null)
        ? getTransactionsForMonth(month, year)
        : getAllTransactions();

    final map = <String, Map<String, dynamic>>{};
    for (final t in txs.where((t) => t.type == type)) {
      if (!map.containsKey(t.category)) {
        map[t.category] = {
          'amount': 0.0,
          'icon': t.categoryIcon,
          'color': t.categoryColor,
          'count': 0,
        };
      }
      map[t.category]!['amount'] =
          (map[t.category]!['amount'] as double) + t.amount;
      map[t.category]!['count'] =
          (map[t.category]!['count'] as int) + 1;
    }
    return map;
  }

  // ─── Daily Breakdown (for charts) ────────────────────────
  static Map<int, double> getDailyExpenses(int month, int year) {
    final txs = getTransactionsForMonth(month, year)
        .where((t) => t.isExpense);
    final map = <int, double>{};
    for (final t in txs) {
      map[t.date.day] = (map[t.date.day] ?? 0) + t.amount;
    }
    return map;
  }

  static Map<int, double> getDailyIncome(int month, int year) {
    final txs = getTransactionsForMonth(month, year)
        .where((t) => t.isIncome);
    final map = <int, double>{};
    for (final t in txs) {
      map[t.date.day] = (map[t.date.day] ?? 0) + t.amount;
    }
    return map;
  }

  // Weekly breakdown for last 7 days
  static List<MapEntry<DateTime, double>> getWeeklyExpenses() {
    final now = DateTime.now();
    final result = <MapEntry<DateTime, double>>[];
    for (int i = 6; i >= 0; i--) {
      final day = now.subtract(Duration(days: i));
      final dayStart = DateTime(day.year, day.month, day.day);
      final dayEnd = dayStart.add(const Duration(days: 1));
      final total = getAllTransactions()
          .where((t) =>
              t.isExpense &&
              t.date.isAfter(dayStart.subtract(const Duration(seconds: 1))) &&
              t.date.isBefore(dayEnd))
          .fold(0.0, (sum, t) => sum + t.amount);
      result.add(MapEntry(dayStart, total));
    }
    return result;
  }

  // Monthly totals for the year
  static Map<int, double> getMonthlyExpensesForYear(int year) {
    final txs = getAllTransactions()
        .where((t) => t.isExpense && t.date.year == year);
    final map = <int, double>{};
    for (final t in txs) {
      map[t.date.month] = (map[t.date.month] ?? 0) + t.amount;
    }
    return map;
  }

  static Map<int, double> getMonthlyIncomeForYear(int year) {
    final txs = getAllTransactions()
        .where((t) => t.isIncome && t.date.year == year);
    final map = <int, double>{};
    for (final t in txs) {
      map[t.date.month] = (map[t.date.month] ?? 0) + t.amount;
    }
    return map;
  }

  // ─── Categories CRUD ─────────────────────────────────────
  static Box<CategoryModel> get _catBox => HiveService.getCategories();

  static List<CategoryModel> getCategories({int? type}) {
    final list = _catBox.values.toList();
    if (type != null) {
      return list.where((c) => c.type == type).toList();
    }
    return list;
  }

  static Future<void> addCategory(CategoryModel cat) async {
    await _catBox.put(cat.id, cat);
  }

  static Future<void> deleteCategory(String id) async {
    await _catBox.delete(id);
  }

  // ─── Budget CRUD ──────────────────────────────────────────
  static Box<BudgetModel> get _budgetBox => HiveService.getBudgets();

  static BudgetModel? getBudgetForMonth(int month, int year) {
    try {
      return _budgetBox.values.firstWhere(
          (b) => b.month == month && b.year == year);
    } catch (_) {
      return null;
    }
  }

  static Future<void> setBudget(
      {required int month, required int year, required double limit}) async {
    final existing = getBudgetForMonth(month, year);
    if (existing != null) {
      existing.limit = limit;
      await existing.save();
    } else {
      final budget = BudgetModel(
        id: _uuid.v4(),
        month: month,
        year: year,
        limit: limit,
      );
      await _budgetBox.put(budget.id, budget);
    }
  }

  static double getBudgetSpent(int month, int year) {
    return getTotalExpense(month: month, year: year);
  }

  static double getBudgetRemaining(int month, int year) {
    final budget = getBudgetForMonth(month, year);
    if (budget == null) return 0;
    return budget.limit - getBudgetSpent(month, year);
  }
}
