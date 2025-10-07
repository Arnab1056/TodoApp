import 'package:hive/hive.dart';

@HiveType(typeId: 0)
class Task extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String title;

  @HiveField(2)
  String? description;

  @HiveField(3)
  String category;

  @HiveField(4)
  DateTime dueDate;

  @HiveField(5)
  bool completed;

  Task({
    required this.id,
    required this.title,
    this.description,
    required this.category,
    required this.dueDate,
    this.completed = false,
  });
}
