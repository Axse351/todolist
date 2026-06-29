// lib/models/task.dart

class Task {
  final int? id;
  final String title;
  final String? description;
  final bool isDone;
  final DateTime? reminderTime;
  final DateTime createdAt;
  final String priority; // 'low', 'medium', 'high'

  Task({
    this.id,
    required this.title,
    this.description,
    this.isDone = false,
    this.reminderTime,
    DateTime? createdAt,
    this.priority = 'medium',
  }) : createdAt = createdAt ?? DateTime.now();

  Task copyWith({
    int? id,
    String? title,
    String? description,
    bool? isDone,
    DateTime? reminderTime,
    bool clearReminder = false,
    DateTime? createdAt,
    String? priority,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isDone: isDone ?? this.isDone,
      reminderTime: clearReminder ? null : (reminderTime ?? this.reminderTime),
      createdAt: createdAt ?? this.createdAt,
      priority: priority ?? this.priority,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isDone': isDone ? 1 : 0,
      'reminderTime': reminderTime?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'priority': priority,
    };
  }

  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'] as int?,
      title: map['title'] as String,
      description: map['description'] as String?,
      isDone: (map['isDone'] as int) == 1,
      reminderTime: map['reminderTime'] != null
          ? DateTime.parse(map['reminderTime'] as String)
          : null,
      createdAt: DateTime.parse(map['createdAt'] as String),
      priority: map['priority'] as String? ?? 'medium',
    );
  }
}
