import 'package:flutter_test/flutter_test.dart';
import 'package:lab_final_tasks/models/task.dart';
import 'package:lab_final_tasks/providers/task_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api_service.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('TaskProvider CRUD', () {
    test('Read: loadTasks fills the list', () async {
      final api = FakeApiService(tasks: [Task(id: 1, title: 'A')]);
      final provider = TaskProvider(apiService: api);

      await provider.loadTasks();

      expect(provider.tasks.length, 1);
      expect(provider.isLoading, false);
      expect(provider.errorMessage, isNull);
    });

    test(
      'Read: loadTasks sets an error message when the request fails',
      () async {
        final provider = TaskProvider(
          apiService: FakeApiService(shouldFail: true),
        );

        await provider.loadTasks();

        expect(provider.errorMessage, isNotNull);
        expect(provider.tasks, isEmpty);
      },
    );

    test(
      'Read: fetchTask returns a task from the list without a request',
      () async {
        final api = FakeApiService(tasks: [Task(id: 1, title: 'A')]);
        final provider = TaskProvider(apiService: api);
        await provider.loadTasks();

        final task = await provider.fetchTask(1);

        expect(task?.title, 'A');
      },
    );

    test('Create: addTask adds the task at the top and notifies', () async {
      final api = FakeApiService(tasks: [Task(id: 1, title: 'Old')]);
      final provider = TaskProvider(apiService: api);
      await provider.loadTasks();
      await Future<void>.delayed(const Duration(milliseconds: 50));
      var notified = 0;
      provider.addListener(() => notified++);

      await provider.addTask('New task', false);

      expect(api.createCalls, 1);
      expect(provider.tasks.first.title, 'New task');
      expect(provider.tasks.length, 2);
      expect(notified, 1);
    });

    test('Create: two new tasks get different ids', () async {
      final provider = TaskProvider(apiService: FakeApiService());

      await provider.addTask('One', false);
      await provider.addTask('Two', false);

      expect(provider.tasks[0].id, isNot(provider.tasks[1].id));
    });

    test('Delete: deleting one new task keeps the other one', () async {
      final provider = TaskProvider(apiService: FakeApiService());
      await provider.addTask('One', false);
      await provider.addTask('Two', false);
      final idToDelete = provider.tasks.first.id!; // "Two"

      await provider.deleteTask(idToDelete);

      expect(provider.tasks.length, 1);
      expect(provider.tasks.first.title, 'One');
    });

    test('Update: updateTask changes a task from the server', () async {
      final api = FakeApiService(tasks: [Task(id: 1, title: 'Old')]);
      final provider = TaskProvider(apiService: api);
      await provider.loadTasks();

      await provider.updateTask(Task(id: 1, title: 'Changed'));

      expect(api.updateCalls, 1);
      expect(provider.getTaskById(1)?.title, 'Changed');
    });

    test('Update: a new local task is changed without a PUT request', () async {
      final api = FakeApiService();
      final provider = TaskProvider(apiService: api);
      await provider.addTask('Mine', false);
      final task = provider.tasks.first;

      await provider.updateTask(task.copyWith(title: 'Mine edited'));

      expect(api.updateCalls, 0);
      expect(provider.getTaskById(task.id!)?.title, 'Mine edited');
    });

    test('Delete: deleteTask removes a server task', () async {
      final api = FakeApiService(tasks: [Task(id: 1, title: 'A')]);
      final provider = TaskProvider(apiService: api);
      await provider.loadTasks();

      await provider.deleteTask(1);

      expect(api.deleteCalls, 1);
      expect(provider.tasks, isEmpty);
    });

    test(
      'When the API fails, addTask throws and the list is not changed',
      () async {
        final provider = TaskProvider(
          apiService: FakeApiService(shouldFail: true),
        );

        await expectLater(provider.addTask('X', false), throwsException);
        expect(provider.tasks, isEmpty);
      },
    );
  });

  group('Theme setting (shared_preferences)', () {
    test('toggleTheme saves the value and a new provider reads it', () async {
      final first = TaskProvider(apiService: FakeApiService());
      await first.toggleTheme();
      expect(first.isDarkMode, true);

      // A new provider = the app was closed and opened again.
      final second = TaskProvider(apiService: FakeApiService());
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);

      expect(second.isDarkMode, true);
    });

    test('default theme is light', () async {
      final provider = TaskProvider(apiService: FakeApiService());
      await Future<void>.delayed(Duration.zero);

      expect(provider.isDarkMode, false);
    });
  });
}
