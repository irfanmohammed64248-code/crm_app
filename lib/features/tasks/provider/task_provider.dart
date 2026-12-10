
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../model/task_model.dart';
import '../service/task_service.dart';
import '../repository/task_repository.dart';

// Firebase Provider
final taskFirestoreProvider = Provider<FirebaseFirestore>((ref) {
  return FirebaseFirestore.instance;
});

// Task Service Provider
final taskServiceProvider = Provider<TaskService>((ref) {
  final firestore = ref.watch(taskFirestoreProvider);
  return TaskService(firestore);
});

// Task Repository Provider
final taskRepositoryProvider = Provider<TaskRepository>((ref) {
  final service = ref.watch(taskServiceProvider);
  return TaskRepository(service);
});

// Real-time Tasks Provider
final tasksProvider = StreamProvider<List<TaskModel>>((ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return repository.getTasks();
});

// Task Actions Provider
final taskActionsProvider = Provider<TaskActions>((ref) {
  final repository = ref.watch(taskRepositoryProvider);
  return TaskActions(repository);
});

// Task CRUD Actions
class TaskActions {
  final TaskRepository _repository;

  TaskActions(this._repository);

  Future<void> addTask(TaskModel task) {
    return _repository.addTask(task);
  }

  Future<void> updateTask(TaskModel task) {
    return _repository.updateTask(task);
  }

  Future<void> deleteTask(String id) {
    return _repository.deleteTask(id);
  }
}
