import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../model/todo.dart';
import '../widgets/todo_list.dart';

class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  // Function to show the "Add Task" Dialog
  void _showAddDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("New Task"),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(hintText: "plan your day"),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final todoBox = Hive.box<Todo>('todos');
                todoBox.add(Todo(title: controller.text));
                Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          "TODO LIST",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.orangeAccent,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: "Clear All",
            onPressed: () => Hive.box<Todo>('todos').clear(),
          ),
        ],
      ),
      // We use the widget you created earlier here
      body: const TodoListWidget(),

      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        backgroundColor: Colors.orangeAccent,
        label: const Text("Add Task"),
        icon: const Icon(Icons.add),
      ),
    );
  }
}