import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../domain/task.dart';
import 'tasks_view_model.dart';

class TaskDetailScreen extends StatelessWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final int? taskId;

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<TasksViewModel>();
    final task = viewModel.findTask(taskId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle de tarea'),
        actions: task == null
            ? null
            : [
                IconButton(
                  tooltip: 'Eliminar tarea',
                  icon: const Icon(Icons.delete),
                  onPressed: viewModel.isSaving
                      ? null
                      : () async {
                          final confirmed = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Eliminar tarea'),
                              content: Text('¿Eliminar ${task.title}?'),
                              actions: [
                                TextButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, false),
                                  child: const Text('Cancelar'),
                                ),
                                FilledButton(
                                  onPressed: () =>
                                      Navigator.pop(dialogContext, true),
                                  child: const Text('Eliminar'),
                                ),
                              ],
                            ),
                          );
                          if (confirmed != true || !context.mounted) return;
                          try {
                            await context.read<TasksViewModel>().deleteTask(
                              task.id,
                            );
                            if (!context.mounted) return;
                            context.pop();
                          } catch (_) {
                            if (!context.mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('No se pudo eliminar la tarea'),
                              ),
                            );
                          }
                        },
                ),
              ],
      ),
      body: task == null
          ? const Center(child: Text('No se encontró esta tarea.'))
          : ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  task.title,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 16),
                Text(task.description),
                const SizedBox(height: 16),
                Text('Prioridad: ${task.priority}'),
                Text(
                  task.isCompleted ? 'Estado: completada' : 'Estado: pendiente',
                ),
                Text('Usuario: ${task.userId}'),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: viewModel.isSaving
                      ? null
                      : () async {
                          var nuevoTitulo = task.title;
                          final updated = await showDialog<bool>(
                            context: context,
                            builder: (dialogContext) => AlertDialog(
                              title: const Text('Editar título'),
                              content: TextFormField(
                                initialValue: task.title,
                                onChanged: (value) => nuevoTitulo = value,
                                decoration: const InputDecoration(
                                  labelText: 'Título',
                                ),
                                autofocus: true,
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(dialogContext),
                                  child: const Text('Cancelar'),
                                ),
                                Consumer<TasksViewModel>(
                                  builder: (context, viewModel, _) =>
                                      FilledButton(
                                        onPressed: viewModel.isSaving
                                            ? null
                                            : () async {
                                                final tituloActualizado =
                                                    nuevoTitulo.trim();
                                                if (tituloActualizado.length <
                                                    3) {
                                                  return;
                                                }
                                                try {
                                                  await context
                                                      .read<TasksViewModel>()
                                                      .updateTask(
                                                        Task(
                                                          id: task.id,
                                                          title:
                                                              tituloActualizado,
                                                          description:
                                                              task.description,
                                                          priority:
                                                              task.priority,
                                                          isCompleted:
                                                              task.isCompleted,
                                                          userId: task.userId,
                                                        ),
                                                      );
                                                  if (dialogContext.mounted) {
                                                    Navigator.pop(
                                                      dialogContext,
                                                      true,
                                                    );
                                                  }
                                                } catch (error) {
                                                  if (!dialogContext.mounted) {
                                                    return;
                                                  }
                                                  ScaffoldMessenger.of(
                                                    dialogContext,
                                                  ).showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'No se pudo actualizar la tarea',
                                                      ),
                                                    ),
                                                  );
                                                }
                                              },
                                        child: const Text('Guardar'),
                                      ),
                                ),
                              ],
                            ),
                          );
                          if (!context.mounted || updated != true) return;
                        },
                  child: const Text('Editar título'),
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: () {
                    context.read<TasksViewModel>().toggleCompleted(task.id);
                  },
                  child: Text(
                    task.isCompleted
                        ? 'Marcar como pendiente'
                        : 'Marcar como completada',
                  ),
                ),
              ],
            ),
    );
  }
}
