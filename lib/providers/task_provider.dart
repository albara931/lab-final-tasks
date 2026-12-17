import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/task.dart';
import '../services/task_api_service.dart';

class TaskProvider extends ChangeNotifier {
  // The service can be replaced in tests with a fake one.
  final TaskApiService _apiService;

  // JSONPlaceholder does not really save new items: every POST returns
  // id 201, and its todos only go up to id 200. So new tasks get their own
  // local id (starting at 1000) and are kept only in the app.
  static const int _firstLocalId = 1000;
  int _nextLocalId = _firstLocalId;
  bool _isLocal(int id) => id >= _firstLocalId;

  List<Task> _tasks = [];
  bool _isLoading = false;
  String? _errorMessage;

  bool _isDarkMode = false;
  static const String _themeKey = 'is_dark_mode';

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  bool get isDarkMode => _isDarkMode;

  TaskProvider({TaskApiService? apiService})
      : _apiService = apiService ?? TaskApiService() {
    _loadThemePreference();
  }

  Future<void> _loadThemePreference() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _isDarkMode = prefs.getBool(_themeKey) ?? false;
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading theme preference: $e');
    }
  }

  Future<void> toggleTheme() async {
    _isDarkMode = !_isDarkMode;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_themeKey, _isDarkMode);
    } catch (e) {
      debugPrint('Error saving theme preference: $e');
    }
  }

  Future<void> loadTasks() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tasks = await _apiService.fetchTasks();
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> addTask(String title, bool completed) async {
    final newTask = Task(title: title, completed: completed);
    // The POST request is sent (this is the Create operation).
    // The id it returns is the same for every task, so we ignore it.
    await _apiService.createTask(newTask);
    _tasks.insert(0, newTask.copyWith(id: _nextLocalId++));
    notifyListeners();
  }

  Future<void> updateTask(Task updatedTask) async {
    // Local tasks do not exist on the server, so a PUT would fail.
    if (!_isLocal(updatedTask.id!)) {
      await _apiService.updateTask(updatedTask);
    }
    final index = _tasks.indexWhere((t) => t.id == updatedTask.id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
    }
  }

  Future<void> deleteTask(int id) async {
    if (!_isLocal(id)) {
      await _apiService.deleteTask(id);
    }
    _tasks.removeWhere((t) => t.id == id);
    notifyListeners();
  }

  /// Read one task (GET one). If the task is not in the list yet,
  /// it is fetched from the API and added to the list.
  Future<Task?> fetchTask(int id) async {
    final local = getTaskById(id);
    if (local != null) return local;
    if (_isLocal(id)) return null;
    final task = await _apiService.fetchTaskById(id);
    _tasks.add(task);
    notifyListeners();
    return task;
  }

  Task? getTaskById(int id) {
    try {
      return _tasks.firstWhere((t) => t.id == id);
    } catch (_) {
      return null;
    }
  }
}
