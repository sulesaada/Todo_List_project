import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:intl/intl.dart';
// Ensure 'hive_app' matches your project name in pubspec.yaml
import 'package:hive_app/model/todo.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  if (!Hive.isAdapterRegistered(0)) {
    Hive.registerAdapter(TodoAdapter());
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Ultimate Todo',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orangeAccent,
        ),
      ),
      home: const AppLoader(),
    );
  }
}


class AppLoader extends StatelessWidget {
  const AppLoader({super.key});

  Future<void> _prepareApp() async {
    if (!Hive.isBoxOpen('todos')) {
      await Hive.openBox<Todo>('todos');
    }
    await Future.delayed(const Duration(seconds: 2));
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _prepareApp(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          return const MyHomePage();
        }
        return Scaffold(
          backgroundColor: Colors.white,
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset('assets/image/todo.jpg', width: 200, height: 200,
                  errorBuilder: (context, e, s) => const Icon(Icons.check_circle, size: 100, color: Colors.orange),
                ),
                const SizedBox(height: 30),
                const CircularProgressIndicator(color: Colors.orangeAccent),
              ],
            ),
          ),
        );
      },
    );
  }
}

// --- 2. MAIN HOME PAGE ---
class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  late Box<Todo> todoBox;
  final TextEditingController _taskController = TextEditingController();
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    todoBox = Hive.box<Todo>('todos');
  }


  Future<bool?> _confirmDelete(BuildContext context) async {
    return await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Task?"),
        content: const Text("This action cannot be undone. Are you sure?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false), // No
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red.shade50),
            onPressed: () => Navigator.pop(context, true), // Yes
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  // POPUP: Add New Task
  void _showAddTodoDialog() {
    _selectedDate = null;
    _taskController.clear();
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text("New Task"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _taskController,
                decoration: const InputDecoration(hintText: "What needs doing?"),
                autofocus: true,
              ),
              const SizedBox(height: 15),
              ListTile(
                leading: const Icon(Icons.calendar_today, color: Colors.orange),
                title: Text(_selectedDate == null
                    ? "Pick a date"
                    : DateFormat('MMM d, yyyy').format(_selectedDate!)),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: DateTime.now(),
                    firstDate: DateTime.now(),
                    lastDate: DateTime(2050),
                  );
                  if (picked != null) setDialogState(() => _selectedDate = picked);
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
            ElevatedButton(
              onPressed: () {
                if (_taskController.text.isNotEmpty) {
                  todoBox.add(Todo(
                    title: _taskController.text,
                    isCompleted: false,
                    dueDate: _selectedDate,
                  ));
                  Navigator.pop(context);
                }
              },
              child: const Text("Save"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("My Todo List"),
        centerTitle: true,
        backgroundColor: Colors.orange.shade100,
      ),
      body: ValueListenableBuilder(
        valueListenable: todoBox.listenable(),
        builder: (context, Box<Todo> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text("All tasks completed! 🌟"));
          }
          return ListView.builder(
            padding: const EdgeInsets.all(10),
            itemCount: box.length,
            itemBuilder: (context, index) {
              final todo = box.getAt(index);
              return Dismissible(
                key: Key(todo!.title + index.toString()),
                direction: DismissDirection.endToStart,
                confirmDismiss: (direction) => _confirmDelete(context), // <--- Swipe Confirmation
                background: Container(
                  color: Colors.red,
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 20),
                  child: const Icon(Icons.delete, color: Colors.white),
                ),
                onDismissed: (direction) => todo.delete(),
                child: Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: todo.isCompleted,
                      onChanged: (val) {
                        todo.isCompleted = val!;
                        todo.save();
                      },
                    ),
                    title: Text(todo.title, style: TextStyle(
                      decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
                    )),
                    subtitle: todo.dueDate != null
                        ? Text(DateFormat('MMM d').format(todo.dueDate!))
                        : null,
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      onPressed: () async {
                        final confirmed = await _confirmDelete(context); // <--- Button Confirmation
                        if (confirmed == true) todo.delete();
                      },
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTodoDialog,
        child: const Icon(Icons.add),
      ),
    );
  }
}