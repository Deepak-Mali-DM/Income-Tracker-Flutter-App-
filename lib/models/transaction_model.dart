import 'package:hive/hive.dart';

part 'transaction_model.g.dart';

@HiveType(typeId: 0)
class TransactionModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  double amount;

  @HiveField(2)
  int type; // 0 = income, 1 = expense, 2 = transfer

  @HiveField(3)
  String category;

  @HiveField(4)
  DateTime date;

  @HiveField(5)
  String note;

  @HiveField(6)
  int account; // 0 = cash, 1 = bank, 2 = savings

  @HiveField(7)
  int categoryIcon;

  @HiveField(8)
  int categoryColor;

  TransactionModel({
    required this.id,
    required this.amount,
    required this.type,
    required this.category,
    required this.date,
    this.note = '',
    this.account = 0,
    this.categoryIcon = 0xe39d,
    this.categoryColor = 0xFF90A4AE,
  });

  bool get isIncome => type == 0;
  bool get isExpense => type == 1;
  bool get isTransfer => type == 2;
}
