import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class TodayPage extends StatelessWidget {
  final List todos;

  const TodayPage({super.key, required this.todos});

  @override
  Widget build(BuildContext context) {
    String today = DateFormat('dd-MM-yyyy').format(DateTime.now());

    /// INFO:yang date == hari ini
    List todayTodos = todos.where((t) => t['date'] == today).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Today's Tasks"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // COUNT
            Text(
              "Tasks Today: ${todayTodos.length}",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),


            Expanded(
              child: todayTodos.isEmpty
                  ? const Center(
                child: Text(
                  "Tidak ada tugas hari ini 😊",
                  style: TextStyle(fontSize: 16),
                ),
              )
                  : ListView.builder(
                itemCount: todayTodos.length,
                itemBuilder: (context, index) {
                  final todo = todayTodos[index];
                  return Card(
                    child: ListTile(
                      title: Text(todo['title']),
                      trailing: Icon(
                        todo['isDone']
                            ? Icons.check_circle
                            : Icons.circle_outlined,
                        color: todo['isDone']
                            ? Colors.green
                            : Colors.grey,
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
