// lib/services/task_provider.dart

import 'package:flutter/foundation.dart';
import '../models/task.dart';
import 'database_service.dart';
import 'notification_service.dart';

class TaskProvider extends ChangeNotifier {
  final _db = DatabaseService();
  final _notif = NotificationService();

  List<Task> _tasks = [];
  bool _showDone = true;

  List<Task> get tasks => _tasks;
  bool get showDone => _showDone;

  List<Task> get pendingTasks =>
      _tasks.where((t) => !t.isDone).toList();

  List<Task> get doneTasks =>
      _tasks.where((t) => t.isDone).toList();

  int get pendingCount => pendingTasks.length;

  Future<void> loadTasks() async {
    _tasks = await _db.getAllTasks();
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    final id = await _db.insertTask(task);
    final newTask = task.copyWith(id: id);
    _tasks.insert(0, newTask);

    if (newTask.reminderTime != null) {
      await _notif.scheduleTaskNotification(newTask);
    }

    notifyListeners();
  }

  Future<void> updateTask(Task task) async {
    await _db.updateTask(task);

    // Update notifikasi
    await _notif.cancelTaskNotification(task.id!);
    if (task.reminderTime != null && !task.isDone) {
      await _notif.scheduleTaskNotification(task);
    }

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = task;
    }
    notifyListeners();
  }

  Future<void> toggleDone(Task task) async {
    await _db.toggleDone(task);
    final updated = task.copyWith(isDone: !task.isDone);

    // Batalkan notifikasi jika sudah selesai
    if (updated.isDone && task.id != null) {
      await _notif.cancelTaskNotification(task.id!);
    } else if (!updated.isDone && updated.reminderTime != null) {
      await _notif.scheduleTaskNotification(updated);
    }

    final index = _tasks.indexWhere((t) => t.id == task.id);
    if (index != -1) {
      _tasks[index] = updated;
    }
    notifyListeners();
  }

  Future<void> deleteTask(Task task) async {
    await _db.deleteTask(task.id!);
    if (task.id != null) {
      await _notif.cancelTaskNotification(task.id!);
    }
    _tasks.removeWhere((t) => t.id == task.id);
    notifyListeners();
  }

  Future<void> deleteDoneTasks() async {
    for (final t in doneTasks) {
      if (t.id != null) await _notif.cancelTaskNotification(t.id!);
    }
    await _db.deleteDoneTasks();
    _tasks.removeWhere((t) => t.isDone);
    notifyListeners();
  }

  void toggleShowDone() {
    _showDone = !_showDone;
    notifyListeners();
  }
}
