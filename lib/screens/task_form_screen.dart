// import 'package:flutter/material.dart';
// import 'package:flutter_application_2/models/task.dart';
// import 'package:flutter_application_2/utils/database_helper.dart';
// import '../utils/date_extensions.dart';

// class TaskFormScreen extends StatefulWidget {
//   final Task? task;
//   final DateTime selectedDate;

//   const TaskFormScreen({super.key, this.task, required this.selectedDate});

//   @override
//   State<TaskFormScreen> createState() => _TaskFormScreenState();
// }

// class _TaskFormScreenState extends State<TaskFormScreen> {
//   late final TextEditingController _titleController;
//   late final TextEditingController _descriptionController;

//   late bool _isCompleted;

//   bool get isEditing => widget.task != null;

//   @override
//   void initState() {
//     super.initState();

//     _titleController = TextEditingController(text: widget.task?.title ?? '');

//     _descriptionController = TextEditingController(
//       text: widget.task?.description ?? '',
//     );

//     _isCompleted = widget.task?.isCompleted ?? false;
//   }

//   @override
//   void dispose() {
//     _titleController.dispose();
//     _descriptionController.dispose();
//     super.dispose();
//   }

//   Future<void> _saveTask() async {
//     if (_titleController.text.trim().isEmpty) {
//       ScaffoldMessenger.of(
//         context,
//       ).showSnackBar(const SnackBar(content: Text("Title cannot be empty")));
//       return;
//     }

//     if (isEditing) {
//       final updatedTask = Task(
//         id: widget.task!.id,
//         title: _titleController.text.trim(),
//         description: _descriptionController.text.trim(),
//         date: widget.task!.date,
//         isCompleted: _isCompleted,
//       );

//       await DatabaseHelper.instance.update(updatedTask);
//     } else {
//       final newTask = Task(
//         title: _titleController.text.trim(),
//         description: _descriptionController.text.trim(),
//         date: widget.selectedDate.toDateKey(),
//         isCompleted: false,
//       );

//       await DatabaseHelper.instance.insert(newTask);
//     }

//     if (!mounted) return;
//     Navigator.pop(context, true);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(title: Text(isEditing ? "Edit Task" : "Add Task")),
//       body: Padding(
//         padding: const EdgeInsets.all(16),
//         child: Column(
//           children: [
//             TextField(
//               controller: _titleController,
//               decoration: const InputDecoration(
//                 labelText: "Title",
//                 border: OutlineInputBorder(),
//               ),
//             ),

//             const SizedBox(height: 16),

//             TextField(
//               controller: _descriptionController,
//               maxLines: 4,
//               decoration: const InputDecoration(
//                 labelText: "Description",
//                 border: OutlineInputBorder(),
//               ),
//             ),

//             const SizedBox(height: 16),

//             if (isEditing)
//               SwitchListTile(
//                 value: _isCompleted,
//                 title: const Text("Completed"),
//                 onChanged: (value) {
//                   setState(() {
//                     _isCompleted = value;
//                   });
//                 },
//               ),

//             const Spacer(),

//             SizedBox(
//               width: double.infinity,
//               child: ElevatedButton(
//                 onPressed: _saveTask,
//                 child: Text(isEditing ? "Save Changes" : "Add Task"),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
