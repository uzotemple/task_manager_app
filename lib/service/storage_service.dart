import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/task_model.dart';

class StorageService {
  static const String _tasksKey = 'local_tasks';

  /// Load all locally created tasks from SharedPreferences
  Future<List<Task>> loadTasks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final rawList = prefs.getStringList(_tasksKey);
      if (rawList == null || rawList.isEmpty) return [];

      return rawList.map((jsonStr) {
        try {
          return Task.fromJsonString(jsonStr);
        } catch (_) {
          return null;
        }
      }).whereType<Task>().toList();
    } catch (e) {
      // If anything goes wrong, return empty list gracefully
      return [];
    }
  }

  /// Persist the full list of local tasks to SharedPreferences
  Future<void> saveTasks(List<Task> tasks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = tasks.map((t) => t.toJsonString()).toList();
      await prefs.setStringList(_tasksKey, jsonList);
    } catch (_) {
      // Silently fail — storage errors shouldn't crash the app
    }
  }

  /// Clear all persisted tasks
  Future<void> clearTasks() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tasksKey);
  }
}