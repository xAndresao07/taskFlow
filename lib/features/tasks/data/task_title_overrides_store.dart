import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

abstract interface class TaskTitleOverridesStore {
  Future<Map<int, String>> read();
  Future<void> save(int taskId, String title);
}

class SharedPreferencesTaskTitleOverridesStore
    implements TaskTitleOverridesStore {
  SharedPreferencesTaskTitleOverridesStore({
    SharedPreferencesAsync? preferences,
  }) : _preferences = preferences ?? SharedPreferencesAsync();

  static const _key = 'task_title_overrides';

  final SharedPreferencesAsync _preferences;

  @override
  Future<Map<int, String>> read() async {
    final json = await _preferences.getString(_key);
    if (json == null) return {};

    final decoded = jsonDecode(json);
    if (decoded is! Map<String, dynamic>) {
      throw const FormatException(
        'Los nombres de tareas guardados no son válidos.',
      );
    }

    final overrides = <int, String>{};
    for (final entry in decoded.entries) {
      final taskId = int.tryParse(entry.key);
      final title = entry.value;
      if (taskId == null || title is! String) {
        throw const FormatException(
          'Los nombres de tareas guardados no son válidos.',
        );
      }
      overrides[taskId] = title;
    }
    return overrides;
  }

  @override
  Future<void> save(int taskId, String title) async {
    final overrides = await read();
    overrides[taskId] = title;
    await _preferences.setString(
      _key,
      jsonEncode({
        for (final entry in overrides.entries)
          entry.key.toString(): entry.value,
      }),
    );
  }
}
