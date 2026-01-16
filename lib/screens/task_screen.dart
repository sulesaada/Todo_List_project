import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../model/todo.dart';
import '../widgets/todo_list.dart';

class TaskScreen extends StatelessWidget {
  const TaskScreen({super.key});

  // --- NEW CODE: This opens the popup to write your task ---
  void _showAddDialog(BuildContext context) {
    final TextEditingController controller = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Add New Task"),
        content: TextField(
          controller: controller, // This captures your typing
          autofocus: true,
          decoration: const InputDecoration(
            hintText: "What are you planning?",
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.blueAccent),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orangeAccent),
            onPressed: () {
              if (controller.text.isNotEmpty) {
                final todoBox = Hive.box<Todo>('todos');
                // Saves what you typed into Hive
                todoBox.add(Todo(title: controller.text));
                Navigator.pop(context);
              }
            },
            child: const Text("Save", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("TODO LIST", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.orangeAccent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            onPressed: () => Hive.box<Todo>('todos').clear(),
          ),
        ],
      ),
      body: const TodoListWidget(),


      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddDialog(context),
        backgroundColor: Colors.orangeAccent,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text("Add Task", style: TextStyle(color: Colors.white)),
      ),
    );
  }
}