import 'dart:async';

import 'package:lab_final_tasks/models/task.dart';
import 'package:lab_final_tasks/services/task_api_service.dart';

/// A fake service for tests. It does not use the internet.
class FakeApiService implements TaskApiService {
  FakeApiService({List<Task>? tasks, this.shouldFail = false})
      : tasks = tasks ?? [];

  final List<Task> tasks;
  bool shouldFail;

  /// If set, fetchTasks waits for this completer (to test the loading state).
  Completer<List<Task>>? fetchCompleter;

  int createCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;

  @override
  Future<List<Task>> fetchTasks({int limit = 20}) async {
    if (fetchCompleter != null) return fetchCompleter!.future;
    if (shouldFail) throw Exception('Network error');
    return List<Task>.from(tasks);
  }

  @override
  Future<Task> fetchTaskById(int id) async {
    if (shouldFail) throw Exception('Network error');
    return tasks.firstWhere((t) => t.id == id);
  }

  @override
  Future<Task> createTask(Task task) async {
    createCalls++;
    if (shouldFail) throw Exception('Network error');
    // JSONPlaceholder always returns id 201.
    return task.copyWith(id: 201);
  }

  @override
  Future<Task> updateTask(Task task) async {
    updateCalls++;
    if (shouldFail) throw Exception('Network error');
    return task;
  }

  @override
  Future<void> deleteTask(int id) async {
    deleteCalls++;
    if (shouldFail) throw Exception('Network error');
  }
}
