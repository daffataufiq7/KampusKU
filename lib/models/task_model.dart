import 'package:cloud_firestore/cloud_firestore.dart';

enum TaskPriority {
  low('low', 'Rendah'),
  medium('medium', 'Sedang'),
  high('high', 'Tinggi');

  final String value;
  final String label;
  const TaskPriority(this.value, this.label);

  static TaskPriority fromString(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'high':
      case 'tinggi':
        return TaskPriority.high;
      case 'low':
      case 'rendah':
        return TaskPriority.low;
      default:
        return TaskPriority.medium;
    }
  }
}

enum TaskStatus {
  pending('Belum Selesai'),
  approaching('Mendekati Tenggat'),
  overdue('Terlambat'),
  completed('Selesai');

  final String label;
  const TaskStatus(this.label);
}

class TaskModel {
  final String id;
  final String userId;
  final String title;
  final String courseName;
  final String description;
  final DateTime deadline;
  final TaskPriority priority;
  final bool isCompleted;
  final DateTime? completedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  /// Ambang batas dinamis tugas dianggap "Mendekati Tenggat" (48 jam).
  static const Duration approachingThreshold = Duration(hours: 48);

  const TaskModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.courseName,
    required this.description,
    required this.deadline,
    required this.priority,
    required this.isCompleted,
    this.completedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Menghitung status tugas secara dinamis berdasarkan waktu saat ini dan penyelesaian.
  TaskStatus dynamicStatus([DateTime? referenceTime]) {
    if (isCompleted) {
      return TaskStatus.completed;
    }
    final DateTime now = referenceTime ?? DateTime.now();
    if (deadline.isBefore(now)) {
      return TaskStatus.overdue;
    }
    final Duration remaining = deadline.difference(now);
    if (remaining <= approachingThreshold) {
      return TaskStatus.approaching;
    }
    return TaskStatus.pending;
  }

  bool isOverdue([DateTime? referenceTime]) =>
      dynamicStatus(referenceTime) == TaskStatus.overdue;

  bool isApproaching([DateTime? referenceTime]) =>
      dynamicStatus(referenceTime) == TaskStatus.approaching;

  TaskModel copyWith({
    String? id,
    String? userId,
    String? title,
    String? courseName,
    String? description,
    DateTime? deadline,
    TaskPriority? priority,
    bool? isCompleted,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return TaskModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      courseName: courseName ?? this.courseName,
      description: description ?? this.description,
      deadline: deadline ?? this.deadline,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory TaskModel.fromFirestore(
    Map<String, dynamic> map, {
    required String docId,
  }) {
    return TaskModel(
      id: (map['id'] as String?) ?? docId,
      userId: (map['userId'] as String?) ?? '',
      title: (map['title'] as String?) ?? '',
      courseName: (map['courseName'] as String?) ?? '',
      description: (map['description'] as String?) ?? '',
      deadline: _parseDate(map['deadline']),
      priority: TaskPriority.fromString(map['priority'] as String?),
      isCompleted: (map['isCompleted'] as bool?) ?? false,
      completedAt: map['completedAt'] != null
          ? _parseDate(map['completedAt'])
          : null,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  factory TaskModel.fromSqliteMap(Map<String, dynamic> map) {
    final String? completedRaw = map['completed_at'] as String?;
    return TaskModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      title: map['title'] as String,
      courseName: map['course_name'] as String,
      description: (map['description'] as String?) ?? '',
      deadline: DateTime.parse(map['deadline'] as String),
      priority: TaskPriority.fromString(map['priority'] as String?),
      isCompleted: ((map['is_completed'] as num?)?.toInt() ?? 0) == 1,
      completedAt: completedRaw != null && completedRaw.isNotEmpty
          ? DateTime.tryParse(completedRaw)
          : null,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  factory TaskModel.fromJson(Map<String, dynamic> json) =>
      TaskModel.fromFirestore(json, docId: json['id'] as String? ?? '');

  Map<String, dynamic> toFirestoreMap() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'title': title,
      'courseName': courseName,
      'description': description,
      'deadline': Timestamp.fromDate(deadline),
      'priority': priority.value,
      'isCompleted': isCompleted,
      'completedAt': completedAt != null
          ? Timestamp.fromDate(completedAt!)
          : null,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  Map<String, dynamic> toSqliteMap() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'title': title,
      'course_name': courseName,
      'description': description,
      'deadline': deadline.toIso8601String(),
      'priority': priority.value,
      'is_completed': isCompleted ? 1 : 0,
      'completed_at': completedAt?.toIso8601String(),
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }

  static DateTime _parseDate(dynamic value) {
    if (value is Timestamp) return value.toDate();
    if (value is String) return DateTime.tryParse(value) ?? DateTime.now();
    return DateTime.now();
  }
}
