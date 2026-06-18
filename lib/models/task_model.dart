import 'dart:convert';

enum TaskStatus { pending, completed }

class Task {
  final String id;
  final String title;
  final String description;
  TaskStatus status;
  final DateTime createdAt;
  final bool isFromApi;

  Task({
    required this.id,
    required this.title,
    this.description = '',
    this.status = TaskStatus.pending,
    DateTime? createdAt,
    this.isFromApi = false,
  }) : createdAt = createdAt ?? DateTime.now();

  bool get isCompleted => status == TaskStatus.completed;

  Task copyWith({
    String? id,
    String? title,
    String? description,
    TaskStatus? status,
    DateTime? createdAt,
    bool? isFromApi,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      isFromApi: isFromApi ?? this.isFromApi,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'status': status.name,
      'createdAt': createdAt.toIso8601String(),
      'isFromApi': isFromApi,
    };
  }

  factory Task.fromJson(Map<String, dynamic> json) {
    return Task(
      id: json['id'] as String,
      title: json['title'] as String,
      description: json['description'] as String? ?? '',
      status: TaskStatus.values.firstWhere(
        (e) => e.name == json['status'],
        orElse: () => TaskStatus.pending,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
      isFromApi: json['isFromApi'] as bool? ?? false,
    );
  }

  /// Factory for creating a Task from the JSONPlaceholder API response
  factory Task.fromApiJson(Map<String, dynamic> json) {
    return Task(
      id: 'api_${json['id']}',
      title: json['title'] as String,
      description: 'User ID: ${json['userId']}',
      status: (json['completed'] as bool) ? TaskStatus.completed : TaskStatus.pending,
      isFromApi: true,
    );
  }

  String toJsonString() => jsonEncode(toJson());

  factory Task.fromJsonString(String jsonString) =>
      Task.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);

  @override
  String toString() =>
      'Task(id: $id, title: $title, status: ${status.name})';
}