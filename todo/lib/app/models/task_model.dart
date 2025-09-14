import 'package:flutter/material.dart';

enum TaskPriority {
  high(1, 'Yüksek', Color(0xFFFF4444)),
  medium(2, 'Orta', Color(0xFFFF8800)),
  low(3, 'Düşük', Color(0xFF44AA44));

  const TaskPriority(this.value, this.label, this.color);
  final int value;
  final String label;
  final Color color;

  static TaskPriority fromValue(int value) {
    return TaskPriority.values.firstWhere((e) => e.value == value);
  }
}

class Task {
  int? id;
  String title;
  String description;
  bool isCompleted;
  TaskPriority priority;
  DateTime createdAt;
  DateTime? completedAt;

  Task({
    this.id,
    required this.title,
    required this.description,
    this.isCompleted = false,
    this.priority = TaskPriority.medium,
    DateTime? createdAt,
    this.completedAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'isCompleted': isCompleted ? 1 : 0,
      'priority': priority.value,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'completedAt': completedAt?.millisecondsSinceEpoch,
    };
  }

  static Task fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      isCompleted: map['isCompleted'] == 1,
      priority: TaskPriority.fromValue(map['priority']),
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt']),
      completedAt: map['completedAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['completedAt'])
          : null,
    );
  }

  Task copyWith({
    int? id,
    String? title,
    String? description,
    bool? isCompleted,
    TaskPriority? priority,
    DateTime? createdAt,
    DateTime? completedAt,
  }) {
    return Task(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      isCompleted: isCompleted ?? this.isCompleted,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      completedAt: completedAt ?? this.completedAt,
    );
  }
}
