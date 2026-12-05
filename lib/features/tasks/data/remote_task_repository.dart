import 'package:dio/dio.dart';

import '../../../core/task_failure.dart';
import '../domain/task.dart';
import 'task_api_service.dart';
import 'task_repository.dart';
import 'task_title_overrides_store.dart';

class RemoteTaskRepository implements TaskRepository {
  RemoteTaskRepository(
    this._apiService, {
    TaskTitleOverridesStore? titleOverridesStore,
  }) : _titleOverridesStore =
           titleOverridesStore ?? SharedPreferencesTaskTitleOverridesStore();

  final TaskApiService _apiService;
  final TaskTitleOverridesStore _titleOverridesStore;
  List<Task> _tasks = [];

  @override
  Future<List<Task>> getTasks() async {
    late final List<Task> remoteTasks;
    try {
      remoteTasks = await _apiService.getTasks();
    } on DioException catch (error) {
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        throw const TaskFailure('El servidor tardó demasiado.');
      }
      if (error.response?.statusCode != null) {
        throw TaskFailure(
          'La API respondió con HTTP ${error.response!.statusCode}.',
        );
      }
      throw const TaskFailure('Revisa tu conexión a internet.');
    } on FormatException {
      throw const TaskFailure('La API devolvió datos inesperados.');
    }

    final titleOverrides = await _titleOverridesStore.read();
    _tasks = [
      for (final task in remoteTasks)
        task.copyWith(title: titleOverrides[task.id]),
    ];
    return List.unmodifiable(_tasks);
  }

  @override
  void save(Task task) {
    final index = _tasks.indexWhere((item) => item.id == task.id);
    if (index == -1) return;
    _tasks[index] = task;
  }

  @override
  Future<Task> createTask(
    String title,
    String description,
    String priority,
  ) async {
    final response = await _apiService.createTask(title);
    final task = Task(
      id: response.id,
      title: title,
      description: description,
      priority: priority,
      isCompleted: false,
      userId: response.userId,
    );
    _tasks = [..._tasks, task];
    return task;
  }

  @override
  Future<void> updateTask(Task task) async {
    await _apiService.updateTask(task);
    await _titleOverridesStore.save(task.id, task.title);
    save(task);
  }

  @override
  Future<void> deleteTask(int id) async {
    await _apiService.deleteTask(id);
    _tasks = _tasks.where((task) => task.id != id).toList();
  }
}
