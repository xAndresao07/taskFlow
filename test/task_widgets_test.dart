import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:taskflow/core/task_failure.dart';
import 'package:taskflow/features/tasks/domain/task.dart';
import 'package:taskflow/features/tasks/presentation/task_detail_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_form_screen.dart';
import 'package:taskflow/features/tasks/presentation/task_list_screen.dart';
import 'package:taskflow/features/tasks/presentation/tasks_view_model.dart';

import 'fake_task_repository.dart';

void main() {
  testWidgets('editar el título guarda la tarea y cierra el diálogo', (
    tester,
  ) async {
    const task = Task(
      id: 1,
      title: 'Tarea original',
      description: 'Descripción',
      priority: 'Media',
      isCompleted: false,
      userId: 2,
    );
    final model = TasksViewModel(FakeTaskRepository([task]));
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskDetailScreen(taskId: 1)),
      ),
    );
    await tester.tap(find.text('Editar título'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Tarea actualizada');
    await tester.tap(find.text('Guardar'));
    await tester.pumpAndSettle();

    expect(find.text('Tarea actualizada'), findsOneWidget);
    expect(find.byType(AlertDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('formulario pide un título', (tester) async {
    final model = TasksViewModel(FakeTaskRepository([]));
    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskFormScreen()),
      ),
    );

    await tester.tap(find.text('Guardar'));
    await tester.pump();

    expect(find.text('Escribe un título.'), findsOneWidget);
  });

  testWidgets('lista muestra carga y luego el error del repositorio', (
    tester,
  ) async {
    final response = Completer<List<Task>>();
    final model = TasksViewModel(
      FakeTaskRepository([], getTasksResponse: () => response.future),
    );
    final loading = model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    response.completeError(const TaskFailure('Sin conexión'));
    await loading;
    await tester.pump();

    expect(find.text('Sin conexión'), findsOneWidget);
    expect(find.text('Reintentar'), findsOneWidget);
  });

  testWidgets('lista busca, filtra y limpia los resultados', (tester) async {
    const pending = Task(
      id: 1,
      title: 'Comprar componentes',
      description: 'Descripción',
      priority: 'Alta',
      isCompleted: false,
      userId: 2,
    );
    const completed = Task(
      id: 2,
      title: 'Revisar motor',
      description: 'Descripción',
      priority: 'Media',
      isCompleted: true,
      userId: 2,
    );
    final model = TasksViewModel(FakeTaskRepository([pending, completed]));
    await model.loadTasks();

    await tester.pumpWidget(
      ChangeNotifierProvider<TasksViewModel>.value(
        value: model,
        child: const MaterialApp(home: TaskListScreen()),
      ),
    );

    await tester.enterText(find.byType(TextField), 'motor');
    await tester.pump();
    expect(find.text('Revisar motor'), findsOneWidget);
    expect(find.text('Comprar componentes'), findsNothing);

    await tester.tap(find.text('Limpiar filtros'));
    await tester.pump();
    expect(find.text('Comprar componentes'), findsOneWidget);
    expect(find.text('Revisar motor'), findsOneWidget);

    await tester.tap(find.text('Solo pendientes'));
    await tester.pump();
    expect(find.text('Comprar componentes'), findsOneWidget);
    expect(find.text('Revisar motor'), findsNothing);
  });
}
