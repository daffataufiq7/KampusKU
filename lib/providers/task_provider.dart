import 'package:flutter/foundation.dart';

import '../models/task_model.dart';
import '../repositories/schedule_repository.dart';
import '../repositories/task_repository.dart';
import '../services/notification_service.dart';
import '../utils/date_helper.dart';

class TaskProvider extends ChangeNotifier {
  final TaskRepository _repository;
  final NotificationService _notificationService;

  List<TaskModel> _tasks = <TaskModel>[];
  bool _isLoading = false;
  bool _isFromCache = false;
  String? _syncNotice;
  String? _loadedUid;

  // State pencarian & filter
  String _searchQuery = '';
  TaskStatus? _statusFilter;
  TaskPriority? _priorityFilter;
  String? _courseFilter;

  // Preferensi pengingat disinkronkan dari SettingsProvider
  bool _remindersEnabled = true;
  bool _remindH1Day = true;
  bool _remindH1Hour = true;

  TaskProvider({
    TaskRepository? repository,
    NotificationService? notificationService,
  }) : _repository = repository ?? TaskRepository(),
       _notificationService =
           notificationService ?? NotificationService.instance;

  bool get isLoading => _isLoading;
  bool get isFromCache => _isFromCache;
  String? get syncNotice => _syncNotice;
  String get searchQuery => _searchQuery;
  TaskStatus? get statusFilter => _statusFilter;
  TaskPriority? get priorityFilter => _priorityFilter;
  String? get courseFilter => _courseFilter;

  /// Seluruh tugas terurut dari tenggat terdekat.
  List<TaskModel> get allTasks {
    final List<TaskModel> sorted = List<TaskModel>.from(_tasks);
    sorted.sort(_compareByUrgencyAndDeadline);
    return sorted;
  }

  // ==================== STATISTIK DASHBOARD REAL-TIME ====================

  int get totalCount => _tasks.length;

  int get completedCount => _tasks.where((TaskModel t) => t.isCompleted).length;

  int get activeCount => _tasks.where((TaskModel t) => !t.isCompleted).length;

  double get completionRate =>
      totalCount == 0 ? 0.0 : completedCount / totalCount;

  int get completionPercentage => (completionRate * 100).round();

  List<TaskModel> get overdueTasks {
    final DateTime now = DateTime.now();
    final List<TaskModel> list = _tasks
        .where((TaskModel t) => t.dynamicStatus(now) == TaskStatus.overdue)
        .toList();
    list.sort((TaskModel a, TaskModel b) => a.deadline.compareTo(b.deadline));
    return list;
  }

  List<TaskModel> get upcomingActiveTasks {
    final DateTime now = DateTime.now();
    final List<TaskModel> list = _tasks
        .where((TaskModel t) => !t.isCompleted && !t.deadline.isBefore(now))
        .toList();
    list.sort((TaskModel a, TaskModel b) => a.deadline.compareTo(b.deadline));
    return list;
  }

  List<TaskModel> get dueTodayTasks {
    final DateTime today = DateHelper.dateOnly(DateTime.now());
    return _tasks
        .where(
          (TaskModel t) =>
              !t.isCompleted &&
              DateHelper.isSameDay(t.deadline, today) &&
              !t.deadline.isBefore(DateTime.now()),
        )
        .toList()
      ..sort((TaskModel a, TaskModel b) => a.deadline.compareTo(b.deadline));
  }

  List<TaskModel> get dueTomorrowTasks {
    final DateTime tomorrow = DateHelper.dateOnly(DateTime.now())
        .add(const Duration(days: 1));
    return _tasks
        .where(
          (TaskModel t) =>
              !t.isCompleted && DateHelper.isSameDay(t.deadline, tomorrow),
        )
        .toList()
      ..sort((TaskModel a, TaskModel b) => a.deadline.compareTo(b.deadline));
  }

  List<TaskModel> get dueWithinWeekTasks {
    final DateTime now = DateTime.now();
    final DateTime afterTomorrow = DateHelper.dateOnly(now)
        .add(const Duration(days: 2));
    final DateTime sevenDays = DateHelper.dateOnly(now)
        .add(const Duration(days: 8));
    return _tasks
        .where(
          (TaskModel t) =>
              !t.isCompleted &&
              !t.deadline.isBefore(afterTomorrow) &&
              t.deadline.isBefore(sevenDays),
        )
        .toList()
      ..sort((TaskModel a, TaskModel b) => a.deadline.compareTo(b.deadline));
  }

  /// Jumlah tugas mendesak (terlambat + mendekati tenggat 48 jam) untuk badge pengingat.
  int get urgentCount {
    final DateTime now = DateTime.now();
    return _tasks.where((TaskModel t) {
      final TaskStatus status = t.dynamicStatus(now);
      return status == TaskStatus.overdue || status == TaskStatus.approaching;
    }).length;
  }

  /// Daftar mata kuliah unik yang tercatat pada tugas.
  List<String> get availableCourses {
    final Set<String> courses = _tasks
        .map((TaskModel t) => t.courseName.trim())
        .where((String c) => c.isNotEmpty)
        .toSet();
    final List<String> sorted = courses.toList()..sort();
    return sorted;
  }

  /// Tugas pada tanggal kalender tertentu.
  List<TaskModel> tasksForDate(DateTime date) {
    final List<TaskModel> list = _tasks
        .where((TaskModel t) => DateHelper.isSameDay(t.deadline, date))
        .toList();
    list.sort((TaskModel a, TaskModel b) => a.deadline.compareTo(b.deadline));
    return list;
  }

  // ==================== FILTER & PENCARIAN ====================

  List<TaskModel> get filteredTasks {
    final DateTime now = DateTime.now();
    final String q = _searchQuery.trim().toLowerCase();

    final List<TaskModel> result = _tasks.where((TaskModel t) {
      if (q.isNotEmpty) {
        final bool matchTitle = t.title.toLowerCase().contains(q);
        final bool matchCourse = t.courseName.toLowerCase().contains(q);
        final bool matchDesc = t.description.toLowerCase().contains(q);
        if (!matchTitle && !matchCourse && !matchDesc) return false;
      }

      if (_statusFilter != null && t.dynamicStatus(now) != _statusFilter) {
        return false;
      }

      if (_priorityFilter != null && t.priority != _priorityFilter) {
        return false;
      }

      if (_courseFilter != null &&
          _courseFilter!.isNotEmpty &&
          t.courseName.toLowerCase() != _courseFilter!.toLowerCase()) {
        return false;
      }

      return true;
    }).toList();

    result.sort(_compareByUrgencyAndDeadline);
    return result;
  }

  bool get hasActiveFilters =>
      _searchQuery.isNotEmpty ||
      _statusFilter != null ||
      _priorityFilter != null ||
      (_courseFilter != null && _courseFilter!.isNotEmpty);

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setStatusFilter(TaskStatus? status) {
    _statusFilter = status;
    notifyListeners();
  }

  void setPriorityFilter(TaskPriority? priority) {
    _priorityFilter = priority;
    notifyListeners();
  }

  void setCourseFilter(String? course) {
    _courseFilter = (course == null || course.isEmpty) ? null : course;
    notifyListeners();
  }

  void resetFilters() {
    _searchQuery = '';
    _statusFilter = null;
    _priorityFilter = null;
    _courseFilter = null;
    notifyListeners();
  }

  TaskModel? findById(String id) {
    for (final TaskModel t in _tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  // ==================== OPERASI DATA & NOTIFIKASI ====================

  Future<void> syncReminderPreferences({
    required bool enabled,
    required bool remindH1Day,
    required bool remindH1Hour,
  }) async {
    _remindersEnabled = enabled;
    _remindH1Day = remindH1Day;
    _remindH1Hour = remindH1Hour;

    if (!enabled) {
      await _notificationService.cancelAll();
      return;
    }

    for (final TaskModel task in _tasks) {
      await _notificationService.scheduleTaskReminders(
        task,
        enabled: _remindersEnabled,
        remindOneDayBefore: _remindH1Day,
        remindOneHourBefore: _remindH1Hour,
      );
    }
  }

  Future<void> loadTasks(String uid, {bool forceRefresh = false}) async {
    if (!forceRefresh && _loadedUid == uid && _tasks.isNotEmpty) {
      return;
    }

    _isLoading = true;
    notifyListeners();

    final RepositoryLoadResult<TaskModel> result = await _repository.fetchTasks(
      uid,
    );

    _loadedUid = uid;
    _tasks = result.items;
    _isFromCache = result.isFromCache;
    _syncNotice = result.warningMessage;
    _isLoading = false;
    notifyListeners();

    for (final TaskModel t in _tasks) {
      await _notificationService.scheduleTaskReminders(
        t,
        enabled: _remindersEnabled,
        remindOneDayBefore: _remindH1Day,
        remindOneHourBefore: _remindH1Hour,
      );
    }
  }

  Future<TaskModel> addTask({
    required String uid,
    required String title,
    required String courseName,
    required String description,
    required DateTime deadline,
    required TaskPriority priority,
  }) async {
    final DateTime now = DateTime.now();
    final TaskModel newTask = TaskModel(
      id: _repository.generateId(uid),
      userId: uid,
      title: title.trim(),
      courseName: courseName.trim(),
      description: description.trim(),
      deadline: deadline,
      priority: priority,
      isCompleted: false,
      completedAt: null,
      createdAt: now,
      updatedAt: now,
    );

    await _repository.createTask(newTask);
    _tasks = <TaskModel>[..._tasks, newTask];
    _isFromCache = false;
    _syncNotice = null;
    notifyListeners();

    await _notificationService.scheduleTaskReminders(
      newTask,
      enabled: _remindersEnabled,
      remindOneDayBefore: _remindH1Day,
      remindOneHourBefore: _remindH1Hour,
    );
    return newTask;
  }

  Future<TaskModel> updateTask(TaskModel updated) async {
    final TaskModel stamped = updated.copyWith(updatedAt: DateTime.now());
    await _repository.updateTask(stamped);
    _tasks = _tasks
        .map((TaskModel t) => t.id == stamped.id ? stamped : t)
        .toList();
    _isFromCache = false;
    _syncNotice = null;
    notifyListeners();

    await _notificationService.scheduleTaskReminders(
      stamped,
      enabled: _remindersEnabled,
      remindOneDayBefore: _remindH1Day,
      remindOneHourBefore: _remindH1Hour,
    );
    return stamped;
  }

  Future<void> toggleTaskCompletion(TaskModel task) async {
    final bool nextCompleted = !task.isCompleted;
    final DateTime now = DateTime.now();
    final TaskModel updated = task.copyWith(
      isCompleted: nextCompleted,
      completedAt: nextCompleted ? now : null,
      clearCompletedAt: !nextCompleted,
      updatedAt: now,
    );

    await _repository.updateTask(updated);
    _tasks = _tasks
        .map((TaskModel t) => t.id == updated.id ? updated : t)
        .toList();
    notifyListeners();

    if (nextCompleted) {
      await _notificationService.cancelTaskReminders(updated.id);
    } else {
      await _notificationService.scheduleTaskReminders(
        updated,
        enabled: _remindersEnabled,
        remindOneDayBefore: _remindH1Day,
        remindOneHourBefore: _remindH1Hour,
      );
    }
  }

  Future<void> deleteTask(String uid, String taskId) async {
    await _repository.deleteTask(uid, taskId);
    _tasks = _tasks.where((TaskModel t) => t.id != taskId).toList();
    notifyListeners();

    await _notificationService.cancelTaskReminders(taskId);
  }

  void clearState() {
    _tasks = <TaskModel>[];
    _loadedUid = null;
    _isLoading = false;
    _isFromCache = false;
    _syncNotice = null;
    resetFilters();
  }

  int _compareByUrgencyAndDeadline(TaskModel a, TaskModel b) {
    if (a.isCompleted != b.isCompleted) {
      return a.isCompleted ? 1 : -1;
    }
    final int deadlineCompare = a.deadline.compareTo(b.deadline);
    if (deadlineCompare != 0) return deadlineCompare;
    return b.priority.index.compareTo(a.priority.index);
  }
}
