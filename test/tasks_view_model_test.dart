import 'package:flutter_test/flutter_test.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  const task = Task(
    id: 1,
    title: 'Tarea de prueba',
    description: 'Descripción',
    priority: 'Media',
    isCompleted: false,
    userId: 2,
  );

  test('recupera tareas tras fallar una recarga', () async {
    final responses = <Future<List<Task>> Function()>[
      () async => [task],
      () async => throw Exception('Sin conexión'),
      () async => [task],
    ];
    final model = TasksViewModel(
      FakeTaskRepository([], getTasksResponse: () => responses.removeAt(0)()),
    );

    final initialLoad = model.loadTasks();
    expect(model.isLoading, isTrue);
    await initialLoad;

    expect(model.tasks, [task]);
    expect(model.errorMessage, isNull);

    await model.loadTasks();
    expect(model.errorMessage, isNotNull);
    expect(model.tasks, isEmpty);

    await model.loadTasks();
    expect(model.errorMessage, isNull);
    expect(model.tasks, [task]);
  });

  test('marca como vacía una respuesta sin tareas', () async {
    final model = TasksViewModel(FakeTaskRepository([]));

    await model.loadTasks();

    expect(model.isEmpty, isTrue);
    expect(model.errorMessage, isNull);
  });

  test('filtra por texto y estado sin modificar la lista original', () async {
    const completed = Task(
      id: 2,
      title: 'Comprar pantalla',
      description: 'Descripción',
      priority: 'Alta',
      isCompleted: true,
      userId: 2,
    );
    final model = TasksViewModel(FakeTaskRepository([task, completed]));

    await model.loadTasks();
    model.setQuery('PANTALLA');
    expect(model.visibleTasks, [completed]);

    model.clearFilters();
    model.setOnlyPending(true);
    expect(model.visibleTasks, [task]);
    expect(model.tasks, [task, completed]);

    model.setQuery('sin coincidencias');
    expect(model.visibleTasks, isEmpty);
  });
}
