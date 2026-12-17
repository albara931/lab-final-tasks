import 'package:flutter_test/flutter_test.dart';
import 'package:lab_final_tasks/models/task.dart';

void main() {
  group('Task model', () {
    test('fromJson reads all fields', () {
      final task = Task.fromJson({
        'id': 5,
        'title': 'Study Flutter',
        'completed': true,
        'userId': 2,
      });

      expect(task.id, 5);
      expect(task.title, 'Study Flutter');
      expect(task.completed, true);
      expect(task.userId, 2);
    });

    test('fromJson uses default values for missing fields', () {
      final task = Task.fromJson({'id': 1});

      expect(task.title, '');
      expect(task.completed, false);
      expect(task.userId, 1);
    });

    test('toJson returns the same values', () {
      final json = Task(id: 3, title: 'Read', completed: true).toJson();

      expect(json['id'], 3);
      expect(json['title'], 'Read');
      expect(json['completed'], true);
      expect(json['userId'], 1);
    });

    test('toJson leaves out the id when it is null', () {
      final json = Task(title: 'New task').toJson();

      expect(json.containsKey('id'), false);
    });

    test('copyWith changes only the given fields', () {
      final task = Task(id: 1, title: 'Old');
      final updated = task.copyWith(title: 'New');

      expect(updated.title, 'New');
      expect(updated.id, 1);
    });
  });
}
