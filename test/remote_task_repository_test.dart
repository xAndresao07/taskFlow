import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/data/remote_task_repository.dart';
import 'package:taskflow/features/tasks/data/task_api_service.dart';
import 'package:taskflow/features/tasks/data/task_title_overrides_store.dart';
import 'package:taskflow/features/tasks/domain/task.dart';

void main() {
  test(
    'mantiene los títulos editados al volver a cargar desde la API',
    () async {
      const original = Task(
        id: 1,
        title: 'Tarea original',
        description: 'Descripción',
        priority: 'Media',
        isCompleted: false,
        userId: 2,
      );
      final api = _FakeTaskApiService([original]);
      final titleOverrides = _InMemoryTaskTitleOverridesStore();

      final firstRepository = RemoteTaskRepository(
        api,
        titleOverridesStore: titleOverrides,
      );
      await firstRepository.getTasks();
      final updated = original.copyWith(title: 'Tarea renombrada');
      await firstRepository.updateTask(updated);

      final restartedRepository = RemoteTaskRepository(
        api,
        titleOverridesStore: titleOverrides,
      );
      final reloadedTasks = await restartedRepository.getTasks();

      expect(reloadedTasks, hasLength(1));
      expect(reloadedTasks.single.title, 'Tarea renombrada');
    },
  );
}

class _FakeTaskApiService extends TaskApiService {
  _FakeTaskApiService(this.tasks);

  final List<Task> tasks;

  @override
  Future<List<Task>> getTasks() async => List.of(tasks);

  @override
  Future<void> updateTask(Task task) async {}
}

class _InMemoryTaskTitleOverridesStore implements TaskTitleOverridesStore {
  final Map<int, String> _titles = {};

  @override
  Future<Map<int, String>> read() async => Map.of(_titles);

  @override
  Future<void> save(int taskId, String title) async {
    _titles[taskId] = title;
  }
}
