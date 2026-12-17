import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/task.dart';

class TaskApiService {
  static const String _baseUrl = 'https://jsonplaceholder.typicode.com/todos';

  // READ (List)
  Future<List<Task>> fetchTasks({int limit = 20}) async {
    final uri = Uri.parse('$_baseUrl?_limit=$limit');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.map((json) => Task.fromJson(json)).toList();
    } else {
      throw Exception('فشل تحميل المهام (كود: ${response.statusCode})');
    }
  }

  // READ (Single item)
  Future<Task> fetchTaskById(int id) async {
    final uri = Uri.parse('$_baseUrl/$id');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      return Task.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('فشل جلب تفاصيل المهمة (كود: ${response.statusCode})');
    }
  }

  // CREATE (POST)
  Future<Task> createTask(Task task) async {
    final uri = Uri.parse(_baseUrl);
    final response = await http.post(
      uri,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 201) {
      return Task.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('فشل إضافة المهمة (كود: ${response.statusCode})');
    }
  }

  // UPDATE (PUT)
  Future<Task> updateTask(Task task) async {
    if (task.id == null) {
      throw Exception('معرّف المهمة غير موجود للتعديل');
    }
    final uri = Uri.parse('$_baseUrl/${task.id}');
    final response = await http.put(
      uri,
      headers: {'Content-Type': 'application/json; charset=UTF-8'},
      body: jsonEncode(task.toJson()),
    );

    if (response.statusCode == 200) {
      return Task.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('فشل تعديل المهمة (كود: ${response.statusCode})');
    }
  }

  // DELETE
  Future<void> deleteTask(int id) async {
    final uri = Uri.parse('$_baseUrl/$id');
    final response = await http.delete(uri);

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception('فشل حذف المهمة (كود: ${response.statusCode})');
    }
  }
}
