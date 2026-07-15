import 'package:flutter/material.dart';
import '../models/task.dart';

class TaskDetailScreen extends StatelessWidget {
  final Task task;

  const TaskDetailScreen({super.key, required this.task});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Task Details")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              task.title,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            Text(
              task.description.isEmpty ? "No Description" : task.description,
              style: const TextStyle(fontSize: 16),
            ),

            const SizedBox(height: 20),

            Text("Date: ${task.date}", style: const TextStyle(fontSize: 16)),

            const SizedBox(height: 20),

            Text(
              task.isCompleted ? "Completed" : "Pending",
              style: TextStyle(
                fontSize: 16,
                color: task.isCompleted ? Colors.green : Colors.orange,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
