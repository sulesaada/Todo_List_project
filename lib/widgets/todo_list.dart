import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../model/todo.dart'; // Import your model

class TodoListWidget extends StatelessWidget {
  const TodoListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    // 1. Access the box we opened in main.dart
    final Box<Todo> todoBox = Hive.box<Todo>('todos');

    return ValueListenableBuilder(
      // 2. This widget listens to the database and rebuilds whenever data changes
      valueListenable: todoBox.listenable(),
      builder: (context, Box<Todo> box, _) {
        if (box.isEmpty) {
          return const Center(
            child: Text("Your list is empty. Add a task!"),
          );
        }

        return ListView.builder(
          itemCount: box.length,
          itemBuilder: (context, index) {
            // Get the todo item at this specific index
            final todo = box.getAt(index);

            return Card(
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: ListTile(
                title: Text(
                  todo!.title,
                  style: TextStyle(
                    decoration: todo.isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),
                leading: Checkbox(
                  value: todo.isCompleted,
                  onChanged: (bool? value) {
                    // 3. Update the value and save it back to Hive
                    todo.isCompleted = value ?? false;
                    todo.save();
                  },
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete, color: Colors.redAccent),
                  onPressed: () {
                    // 4. Delete the item from Hive
                    todo.delete();
                  },
                ),
              ),
            );
          },
        );
      },
    );
  }
}