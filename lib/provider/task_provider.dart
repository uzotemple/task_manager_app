import 'package:flutter/foundation.dart';
import 'package:task_management_app/service/api_service.dart';
import 'package:task_management_app/service/storage_service.dart';
import 'package:uuid/uuid.dart';
import '../models/task_model.dart';

enum ApiLoadState { idle, loading, loaded, error }

class TaskProvider extends ChangeNotifier {
  final StorageService _storageService;
  final ApiService _apiService;
  final _uuid = const Uuid();

  TaskProvider({
    StorageService? storageService,
    ApiService? apiService,
  })  : _storageService = storageService ?? StorageService(),
        _apiService = apiService ?? ApiService();

  // ── Local tasks ──────────────────────────────────────────────────────────────
  List<Task> _localTasks = [];
  List<Task> get localTasks => List.unmodifiable(_localTasks);

  int get pendingCount =>
      _localTasks.where((t) => t.status == TaskStatus.pending).length;
  int get completedCount =>
      _localTasks.where((t) => t.status == TaskStatus.completed).length;

  // ── API tasks ────────────────────────────────────────────────────────────────
  List<Task> _apiTasks = [];
  List<Task> get apiTasks => List.unmodifiable(_apiTasks);

  ApiLoadState _apiLoadState = ApiLoadState.idle;
  ApiLoadState get apiLoadState => _apiLoadState;

  String _apiError = '';
  String get apiError => _apiError;

  // ── Initialisation ───────────────────────────────────────────────────────────

  Future<void> init() async {
    _localTasks = await _storageService.loadTasks();
    notifyListeners();
  }

  // ── Local CRUD ───────────────────────────────────────────────────────────────

  Future<void> addTask({
    required String title,
    String description = '',
  }) async {
    assert(title.trim().isNotEmpty, 'Title must not be empty.');
    final task = Task(
      id: _uuid.v4(),
      title: title.trim(),
      description: description.trim(),
    );
    _localTasks.insert(0, task);
    notifyListeners();
    await _persist();
  }

  Future<void> toggleTaskStatus(String id) async {
    final index = _localTasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final task = _localTasks[index];
    _localTasks[index] = task.copyWith(
      status: task.isCompleted ? TaskStatus.pending : TaskStatus.completed,
    );
    notifyListeners();
    await _persist();
  }

  Future<void> deleteTask(String id) async {
    _localTasks.removeWhere((t) => t.id == id);
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() => _storageService.saveTasks(_localTasks);

  // ── API integration ──────────────────────────────────────────────────────────

  Future<void> fetchApiTasks() async {
    if (_apiLoadState == ApiLoadState.loading) return;

    _apiLoadState = ApiLoadState.loading;
    _apiError = '';
    notifyListeners();

    try {
      _apiTasks = await _apiService.fetchTodos();
      _apiLoadState = ApiLoadState.loaded;
    } catch (e) {
      _apiError = e is ApiException ? e.message : e.toString();
      _apiLoadState = ApiLoadState.error;
    }

    notifyListeners();
  }

  /// Allow user to toggle completion on an API task (in-memory only, not
  /// persisted since we don't own that data).
  void toggleApiTaskStatus(String id) {
    final index = _apiTasks.indexWhere((t) => t.id == id);
    if (index == -1) return;

    final task = _apiTasks[index];
    _apiTasks[index] = task.copyWith(
      status: task.isCompleted ? TaskStatus.pending : TaskStatus.completed,
    );
    notifyListeners();
  }
}