import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';



Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://znvgxbibhykeongnbjex.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Inpudmd4YmliaHlrZW9uZ25iamV4Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjMxMjYzNDYsImV4cCI6MjA3ODcwMjM0Nn0.7E4-8schMMkjMDsnxJbkUpFOplbeMwLcBVHL8a-xqys',
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Task Manager',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const TaskScreen(),
    );
  }
}

class TaskScreen extends StatefulWidget {
  const TaskScreen({super.key});

  @override
  State<TaskScreen> createState() => _TaskScreenState();
}

class _TaskScreenState extends State<TaskScreen> {
  final supabase = Supabase.instance.client;
  final titleController = TextEditingController();
  final descController = TextEditingController();

  Future<void> _addTask() async {
    await supabase.from('tasks').insert({
      'title': titleController.text,
      'description': descController.text,
    });
    titleController.clear();
    descController.clear();
    setState(() {});
  }

  Future<void> _toggleDone(int id, bool isDone) async {
    await supabase.from('tasks').update({'is_done': !isDone}).eq('id', id);
    setState(() {});
  }

  Future<void> _deleteTask(int id) async {
    await supabase.from('tasks').delete().eq('id', id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fancy Task Manager')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildInputCard(),
            const SizedBox(height: 16),
            Expanded(child: _buildTaskList()),
          ],
        ),
      ),
    );
  }

  Widget _buildInputCard() {
    return Card(
      elevation: 6,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Description'),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _addTask,
              icon: const Icon(Icons.add),
              label: const Text('Add Task'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskList() {
    return FutureBuilder<List<dynamic>>(
      future: supabase
          .from('tasks')
          .select()
          .order('created_at', ascending: false),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }
        final tasks = snapshot.data!;
        return ListView.builder(
          itemCount: tasks.length,
          itemBuilder: (context, index) {
            final task = tasks[index] as Map<String, dynamic>;
            final isDone = task['is_done'] ?? false;
            return Card(
              color: isDone ? Colors.green[100] : Colors.white,
              child: ListTile(
                title: Text(
                  task['title'] ?? '',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                subtitle: Text(task['description'] ?? ''),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Checkbox(
                      value: isDone,
                      onChanged: (_) => _toggleDone(task['id'], isDone),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.red),
                      onPressed: () => _deleteTask(task['id']),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }
}
