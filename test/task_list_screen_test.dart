import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab_final_tasks/models/task.dart';
import 'package:lab_final_tasks/providers/task_provider.dart';
import 'package:lab_final_tasks/screens/task_list_screen.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'fake_api_service.dart';

Widget buildApp(FakeApiService api) {
  return ChangeNotifierProvider(
    create: (_) => TaskProvider(apiService: api),
    child: const MaterialApp(home: TaskListScreen()),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('shows a spinner while loading, then the tasks', (tester) async {
    final api = FakeApiService()..fetchCompleter = Completer<List<Task>>();

    await tester.pumpWidget(buildApp(api));
    await tester.pump(); // runs the post-frame loadTasks()
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    api.fetchCompleter!.complete([Task(id: 1, title: 'First task')]);
    await tester.pumpAndSettle();

    expect(find.text('First task'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('shows the empty state when there are no tasks', (tester) async {
    await tester.pumpWidget(buildApp(FakeApiService()));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.inbox_outlined), findsOneWidget);
  });

  testWidgets('shows an error with Retry, and Retry loads again',
      (tester) async {
    final api = FakeApiService(shouldFail: true);

    await tester.pumpWidget(buildApp(api));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.error_outline), findsOneWidget);
    expect(find.textContaining('Retry'), findsOneWidget);

    api.shouldFail = false;
    api.tasks.add(Task(id: 1, title: 'Loaded after retry'));
    await tester.tap(find.textContaining('Retry'));
    await tester.pumpAndSettle();

    expect(find.text('Loaded after retry'), findsOneWidget);
  });
}
