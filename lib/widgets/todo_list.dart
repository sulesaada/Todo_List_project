import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../model/todo.dart';

class TodoListWidget extends StatelessWidget {
  const TodoListWidget({super.key});

  @override
  Widget build(BuildContext context) {
    final Box<Todo> todoBox = Hive.box<Todo>('todos');

    return ValueListenableBuilder(
      valueListenable: todoBox.listenable(),
      builder: (context, Box<Todo> box, _) {
        if (box.isEmpty) {
          // --- THIS SECTION SHOWS YOUR IMAGE WHEN LIST IS EMPTY ---
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/todo.jpg', // Make sure this matches pubspec.yaml exactly
                  width: 200,
                  errorBuilder: (context, error, stackTrace) {
                    return const Icon(Icons.list_alt, size: 100, color: Colors.grey);
                  },
                ),
                const SizedBox(height: 20),
                const Text(
                  "Your list is empty. Plan your day!",
                  style: TextStyle(color: Colors.grey, fontSize: 16),
                ),
              ],
            ),
          );
        }

        return ListView.builder(
          itemCount: box.length,
          itemBuilder: (context, index) {
            final todo = box.getAt(index);

            return Card(
              elevation: 2,
              margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: ListTile(
                title: Text(
                  todo!.title,
                  style: TextStyle(
                    fontWeight: FontWeight.w500,
                    decoration: todo.isCompleted
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: todo.isCompleted ? Colors.grey : Colors.black,
                  ),
                ),
                leading: Checkbox(
                  activeColor: Colors.orangeAccent,
                  value: todo.isCompleted,
                  onChanged: (bool? value) {
                    todo.isCompleted = value ?? false;
                    todo.save(); // Updates Hive
                  },
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
                  onPressed: () => todo.delete(), // Deletes from Hive
                ),
              ),
            );
          },
        );
      },
    );
  }
}