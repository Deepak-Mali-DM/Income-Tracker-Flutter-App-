import 'package:hive/hive.dart';

part 'category_model.g.dart';

@HiveType(typeId: 1)
class CategoryModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  int icon; // IconData codePoint

  @HiveField(3)
  int color; // Color value

  @HiveField(4)
  int type; // 0 = expense, 1 = income

  CategoryModel({
    required this.id,
    required this.name,
    required this.icon,
    required this.color,
    this.type = 0,
  });
}
