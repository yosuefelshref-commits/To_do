import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/task.dart';

class FirebaseService {
  FirebaseService._privateConstructor();
  static final FirebaseService instance = FirebaseService._privateConstructor();

  final CollectionReference _tasksCollection = FirebaseFirestore.instance
      .collection('tasks');

  Stream<List<Task>> getTasksStream() {
    return _tasksCollection.snapshots().map((snapshot) {
      return snapshot.docs.map((doc) {
        // safe casting check
        final data = doc.data() as Map<String, dynamic>? ?? {};
        return Task(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          date: data['date'] ?? '',
          isCompleted: data['isCompleted'] ?? false,
        );
      }).toList();
    });
  }

  // Keep your one-time fetch method if needed elsewhere
  Future<List<Task>> getAllTasks() async {
    try {
      final querySnapshot = await _tasksCollection.get(
        const GetOptions(source: Source.serverAndCache),
      );
      return querySnapshot.docs.map((doc) {
        final data = doc.data() as Map<String, dynamic>;
        return Task(
          id: doc.id,
          title: data['title'] ?? '',
          description: data['description'] ?? '',
          date: data['date'] ?? '',
          isCompleted: data['isCompleted'] ?? false,
        );
      }).toList();
    } catch (e) {
      print("Error fetching tasks from Firestore: $e");
      return [];
    }
  }

  Future<String> addTask(Task task) async {
    final docRef = await _tasksCollection.add({
      'title': task.title,
      'description': task.description,
      'date': task.date,
      'isCompleted': task.isCompleted,
    });
    return docRef.id;
  }

  Future<void> updateTask(Task task) async {
    if (task.id == null) return;
    await _tasksCollection.doc(task.id).update({
      'title': task.title,
      'description': task.description,
      'date': task.date,
      'isCompleted': task.isCompleted,
    });
  }

  Future<void> deleteTask(String id) async {
    await _tasksCollection.doc(id).delete();
  }
}
