import 'package:hive/hive.dart';

part 'budget_model.g.dart';

@HiveType(typeId: 2)
class BudgetModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  int month; // 1-12

  @HiveField(2)
  int year;

  @HiveField(3)
  double limit;

  BudgetModel({
    required this.id,
    required this.month,
    required this.year,
    required this.limit,
  });

  String get monthYear => '$month-$year';
}
