import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
// Ensure 'hive_app' matches the 'name' in your pubspec.yaml
import 'package:hive_app/model/todo.dart';
import 'package:hive_app/widgets/todo_list.dart';

void main() async {
  // 1. Initialize Hive for Flutter
  WidgetsFlutterBinding.ensureInitialized();
  await Hive.initFlutter();

  // 2. Register the Adapter (Generated in todo.g.dart)
  // If this shows an error, make sure 'todo.g.dart' exists in lib/models/
  Hive.registerAdapter(TodoAdapter());

  // 3. Open the Box
  await Hive.openBox<Todo>('todos');

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hive Todo App',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  // Reference to our box
  late Box<Todo> todoBox;

  @override
  void initState() {
    super.initState();
    todoBox = Hive.box<Todo>('todos');
  }

  void _addTodo() {
    // Adds a dummy task to the database
    final newTodo = Todo(
      title: "Task ${todoBox.length + 1}",
      isCompleted: false,
    );
    todoBox.add(newTodo);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("My Todos")),
      // ValueListenableBuilder listens to Hive changes automatically
      body: ValueListenableBuilder(
        valueListenable: todoBox.listenable(),
        builder: (context, Box<Todo> box, _) {
          if (box.isEmpty) {
            return const Center(child: Text("Empty list"));
          }
          return ListView.builder(
            itemCount: box.length,
            itemBuilder: (context, index) {
              final todo = box.getAt(index);
              return ListTile(
                title: Text(todo!.title),
                leading: Checkbox(
                  value: todo.isCompleted,
                  onChanged: (val) {
                    todo.isCompleted = val!;
                    todo.save(); // Saves update to Hive
                  },
                ),
                trailing: IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () => todo.delete(), // Deletes from Hive
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addTodo,
        child: const Icon(Icons.add),
      ),
    );

  }
}
