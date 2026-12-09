import 'package:cloud_firestore/cloud_firestore.dart';

import '../utils/date_helper.dart';

class ScheduleModel {
  final String id;
  final String userId;
  final String courseName;
  final String lecturer;
  final int dayOfWeek; // 1 = Senin ... 7 = Minggu
  final String startTime; // Format HH:mm
  final String endTime; // Format HH:mm
  final String classroom;
  final int color;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  const ScheduleModel({
    required this.id,
    required this.userId,
    required this.courseName,
    required this.lecturer,
    required this.dayOfWeek,
    required this.startTime,
    required this.endTime,
    required this.classroom,
    required this.color,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  String get dayName => DateHelper.dayName(dayOfWeek);

  String get timeRange => '$startTime - $endTime';

  int get startMinutes => DateHelper.timeStringToMinutes(startTime);

  int get endMinutes => DateHelper.timeStringToMinutes(endTime);

  ScheduleModel copyWith({
    String? id,
    String? userId,
    String? courseName,
    String? lecturer,
    int? dayOfWeek,
    String? startTime,
    String? endTime,
    String? classroom,
    int? color,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ScheduleModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      courseName: courseName ?? this.courseName,
      lecturer: lecturer ?? this.lecturer,
      dayOfWeek: dayOfWeek ?? this.dayOfWeek,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      classroom: classroom ?? this.classroom,
      color: color ?? this.color,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Membaca dokumen dari Cloud Firestore.
  factory ScheduleModel.fromFirestore(
    Map<String, dynamic> map, {
    required String docId,
  }) {
    return ScheduleModel(
      id: (map['id'] as String?) ?? docId,
      userId: (map['userId'] as String?) ?? '',
      courseName: (map['courseName'] as String?) ?? '',
      lecturer: (map['lecturer'] as String?) ?? '',
      dayOfWeek: (map['dayOfWeek'] as num?)?.toInt() ?? 1,
      startTime: (map['startTime'] as String?) ?? '07:30',
      endTime: (map['endTime'] as String?) ?? '09:10',
      classroom: (map['classroom'] as String?) ?? '',
      color: (map['color'] as num?)?.toInt() ?? 0xFF254B83,
      notes: map['notes'] as String?,
      createdAt: _parseDate(map['createdAt']),
      updatedAt: _parseDate(map['updatedAt']),
    );
  }

  /// Membaca baris dari tabel cache SQLite (`schedules_cache`).
  factory ScheduleModel.fromSqliteMap(Map<String, dynamic> map) {
    return ScheduleModel(
      id: map['id'] as String,
      userId: map['user_id'] as String,
      courseName: map['course_name'] as String,
      lecturer: map['lecturer'] as String,
      dayOfWeek: (map['day_of_week'] as num).toInt(),
      startTime: map['start_time'] as String,
      endTime: map['end_time'] as String,
      classroom: map['classroom'] as String,
      color: (map['color'] as num).toInt(),
      notes: map['notes'] as String?,
      createdAt:
          DateTime.tryParse(map['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt:
          DateTime.tryParse(map['updated_at'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  factory ScheduleModel.fromJson(Map<String, dynamic> json) =>
      ScheduleModel.fromFirestore(json, docId: json['id'] as String? ?? '');

  /// Serialisasi ke Cloud Firestore.
  Map<String, dynamic> toFirestoreMap() {
    return <String, dynamic>{
      'id': id,
      'userId': userId,
      'courseName': courseName,
      'lecturer': lecturer,
      'dayOfWeek': dayOfWeek,
      'startTime': startTime,
      'endTime': endTime,
      'classroom': classroom,
      'color': color,
      'notes': notes,
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
    };
  }

  /// Serialisasi ke baris tabel SQLite (`schedules_cache`).
  Map<String, dynamic> toSqliteMap() {
    return <String, dynamic>{
      'id': id,
      'user_id': userId,
      'course_name': courseName,
      'lecturer': lecturer,
      'day_of_week': dayOfWeek,
      'start_time': startTime,
      'end_time': endTime,
      'classroom': classroom,
      'color': color,
      'notes': notes,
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
