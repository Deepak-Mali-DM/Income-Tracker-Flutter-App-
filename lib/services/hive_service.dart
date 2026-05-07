import 'package:hive_flutter/hive_flutter.dart';
import '../models/transaction_model.dart';
import '../models/category_model.dart';
import '../models/budget_model.dart';
import '../utils/constants.dart';
import 'package:uuid/uuid.dart';

class HiveService {
  static const String transactionBox = 'transactions';
  static const String categoryBox = 'categories';
  static const String budgetBox = 'budgets';
  static const String settingsBox = 'settings';

  static Future<void> init() async {
    await Hive.initFlutter();

    // Register adapters
    Hive.registerAdapter(TransactionModelAdapter());
    Hive.registerAdapter(CategoryModelAdapter());
    Hive.registerAdapter(BudgetModelAdapter());

    // Open boxes
    await Hive.openBox<TransactionModel>(transactionBox);
    await Hive.openBox<CategoryModel>(categoryBox);
    await Hive.openBox<BudgetModel>(budgetBox);
    await Hive.openBox(settingsBox);

    // Seed default categories if first launch
    await _seedCategories();
  }

  static Future<void> _seedCategories() async {
    final box = Hive.box<CategoryModel>(categoryBox);
    if (box.isNotEmpty) return;

    const uuid = Uuid();

    for (final cat in DefaultCategories.expense) {
      final model = CategoryModel(
        id: uuid.v4(),
        name: cat['name'] as String,
        icon: cat['icon'] as int,
        color: cat['color'] as int,
        type: 0,
      );
      await box.put(model.id, model);
    }

    for (final cat in DefaultCategories.income) {
      final model = CategoryModel(
        id: uuid.v4(),
        name: cat['name'] as String,
        icon: cat['icon'] as int,
        color: cat['color'] as int,
        type: 1,
      );
      await box.put(model.id, model);
    }
  }

  // Box getters
  static Box<TransactionModel> getTransactions() =>
      Hive.box<TransactionModel>(transactionBox);

  static Box<CategoryModel> getCategories() =>
      Hive.box<CategoryModel>(categoryBox);

  static Box<BudgetModel> getBudgets() =>
      Hive.box<BudgetModel>(budgetBox);

  static Box getSettings() => Hive.box(settingsBox);
}
