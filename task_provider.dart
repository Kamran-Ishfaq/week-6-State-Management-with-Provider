import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  bool _isLoading = false;
  String _filter = 'all';

  List<Task> get tasks => _tasks;
  bool get isLoading => _isLoading;
  String get filter => _filter;

  List<Task> get filteredTasks {
    switch (_filter) {
      case 'completed':
        return _tasks.where((task) => task.isCompleted).toList();
      case 'pending':
        return _tasks.where((task) => !task.isCompleted).toList();
      case 'high':
        return _tasks.where((task) => task.priority == Priority.high).toList();
      case 'today':
        final now = DateTime.now();
        return _tasks.where((task) =>
        task.dueDate.year == now.year &&
            task.dueDate.month == now.month &&
            task.dueDate.day == now.day
        ).toList();
      default:
        return _tasks;
    }
  }

  List<Task> get tasksDueToday {
    final now = DateTime.now();
    return _tasks.where((task) =>
    task.dueDate.year == now.year &&
        task.dueDate.month == now.month &&
        task.dueDate.day == now.day &&
        !task.isCompleted
    ).toList();
  }

  int get completedTasksCount {
    return _tasks.where((task) => task.isCompleted).length;
  }

  int get pendingTasksCount {
    return _tasks.where((task) => !task.isCompleted).length;
  }

  void setFilter(String filter) {
    _filter = filter;
    notifyListeners();
  }

  Future<void> loadTasks() async {
    _setLoading(true);

    // Simulate loading from local storage/API
    await Future.delayed(const Duration(seconds: 1));

    final prefs = await SharedPreferences.getInstance();
    final tasksString = prefs.getStringList('tasks');

    if (tasksString != null) {
      _tasks = tasksString.map((taskStr) {
        // Simplified parsing - use proper serialization in production
        return Task.fromMap({}); // Replace with actual parsing
      }).toList();
    } else {
      // Sample initial tasks
      _tasks = [
        Task(
          id: '1',
          title: 'Complete Flutter Project',
          description: 'Finish the task management app with Provider',
          dueDate: DateTime.now().add(const Duration(days: 2)),
          priority: Priority.high,
          category: 'Work',
          createdAt: DateTime.now().subtract(const Duration(days: 1)),
        ),
        Task(
          id: '2',
          title: 'Buy Groceries',
          description: 'Milk, Eggs, Bread, Fruits',
          dueDate: DateTime.now().add(const Duration(days: 1)),
          priority: Priority.medium,
          category: 'Personal',
          createdAt: DateTime.now().subtract(const Duration(days: 2)),
        ),
        Task(
          id: '3',
          title: 'Gym Session',
          description: '1 hour workout at the gym',
          dueDate: DateTime.now(),
          priority: Priority.low,
          category: 'Health',
          createdAt: DateTime.now().subtract(const Duration(days: 3)),
          isCompleted: true,
        ),
      ];
    }

    _setLoading(false);
  }

  Future<void> addTask(Task task) async {
    _tasks.add(task);
    notifyListeners();
    await _saveTasks();
  }

  Future<void> updateTask(String id, Task updatedTask) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      _tasks[index] = updatedTask;
      notifyListeners();
      await _saveTasks();
    }
  }

  Future<void> deleteTask(String id) async {
    _tasks.removeWhere((task) => task.id == id);
    notifyListeners();
    await _saveTasks();
  }

  Future<void> toggleTaskCompletion(String id) async {
    final index = _tasks.indexWhere((task) => task.id == id);
    if (index != -1) {
      _tasks[index] = _tasks[index].copyWith(isCompleted: !_tasks[index].isCompleted);
      notifyListeners();
      await _saveTasks();
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    // Simplified saving - use proper serialization in production
    final tasksString = _tasks.map((task) => task.toMap().toString()).toList();
    prefs.setStringList('tasks', tasksString);
  }

  void _setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }
}