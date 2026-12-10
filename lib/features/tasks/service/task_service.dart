
import 'package:cloud_firestore/cloud_firestore.dart';

import '../model/task_model.dart';

class TaskService {
  final FirebaseFirestore _firestore;

  TaskService(this._firestore);

  CollectionReference<Map<String, dynamic>> get _tasks =>
      _firestore.collection('tasks');

  // Add Task
  Future<void> addTask(TaskModel task) async {
    await _tasks.add(task.toMap());
  }

  // Get Tasks in Real Time
  Stream<List<TaskModel>> getTasks() {
    return _tasks
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return TaskModel.fromMap(
          doc.id,
          doc.data(),
        );
      }).toList();
    });
  }

  // Update Task
  Future<void> updateTask(TaskModel task) async {
    await _tasks.doc(task.id).update(task.toMap());
  }

  // Delete Task
  Future<void> deleteTask(String id) async {
    await _tasks.doc(id).delete();
  }
}
