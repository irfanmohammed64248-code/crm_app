
import '../model/task_model.dart';
import '../service/task_service.dart';

class TaskRepository {
  final TaskService _taskService;

  TaskRepository(this._taskService);

  Future<void> addTask(TaskModel task) {
    return _taskService.addTask(task);
  }

  Stream<List<TaskModel>> getTasks() {
    return _taskService.getTasks();
  }

  Future<void> updateTask(TaskModel task) {
    return _taskService.updateTask(task);
  }

  Future<void> deleteTask(String id) {
    return _taskService.deleteTask(id);
  }
}
