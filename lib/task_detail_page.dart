import 'package:flutter/material.dart';
import 'models/class_TodoItem.dart';

class TaskDetailPage extends StatelessWidget {
  final Todo todo;

  const TaskDetailPage({super.key, required this.todo});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task Detail")),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(todo.title,
                style: const TextStyle(
                    fontSize: 24, fontWeight: FontWeight.bold)),
            const SizedBox(height: 20),

            Text("Tanggal: ${todo.tanggal}"),
            const SizedBox(height: 10),

            Text("Kategori: ${todo.category}"),
            const SizedBox(height: 10),

            Text("Priority: ${todo.priority}"),
            const SizedBox(height: 20),

            const Text("Note:",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),

            Text(todo.note ?? "-",
                style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
