import 'package:hive/hive.dart';

part 'todo.g.dart';

@HiveType(typeId: 0)
class Todo extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  bool isCompleted;

  @HiveField(2)
  DateTime? dueDate; // This MUST be here for the new code to work!

  Todo({
    required this.title,
    this.isCompleted = false,
    this.dueDate,
  });
}