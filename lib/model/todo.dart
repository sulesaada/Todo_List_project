import 'package:hive/hive.dart';

// This is the ONLY thing you manually write regarding the 'g' file
part 'todo.g.dart';

@HiveType(typeId: 0)
class Todo extends HiveObject {
  @HiveField(0)
  String title;

  @HiveField(1)
  bool isCompleted;

  Todo({required this.title, this.isCompleted = false});
}