import 'package:flutter/foundation.dart';

import '../models/schedule_model.dart';
import '../repositories/schedule_repository.dart';
import '../utils/schedule_conflict_helper.dart';

class ScheduleProvider extends ChangeNotifier {
  final ScheduleRepository _repository;

  List<ScheduleModel> _schedules = <ScheduleModel>[];
  bool _isLoading = false;
  bool _isFromCache = false;
  String? _errorMessage;
  String? _syncNotice;
  String? _loadedUid;

  /// `0` = Semua Hari (Tampilan Mingguan), `1..7` = Senin..Minggu.
  int _selectedDayFilter = 0;

  ScheduleProvider({ScheduleRepository? repository})
    : _repository = repository ?? ScheduleRepository();

  List<ScheduleModel> get allSchedules {
    final List<ScheduleModel> sorted = List<ScheduleModel>.from(_schedules);
    sorted.sort(_compareSchedules);
    return sorted;
  }

  bool get isLoading => _isLoading;
  bool get isFromCache => _isFromCache;
  String? get errorMessage => _errorMessage;
  String? get syncNotice => _syncNotice;
  int get selectedDayFilter => _selectedDayFilter;

  /// Daftar unik nama mata kuliah dari jadwal pengguna (berguna untuk form tugas).
  List<String> get uniqueCourseNames {
    final Set<String> set = _schedules
        .map((ScheduleModel s) => s.courseName.trim())
        .where((String s) => s.isNotEmpty)
        .toSet();
    final List<String> list = set.toList()..sort();
    return list;
  }

  List<ScheduleModel> get filteredSchedules {
    if (_selectedDayFilter == 0) {
      return allSchedules;
    }
    return schedulesForDay(_selectedDayFilter);
  }

  /// Jadwal perkuliahan untuk hari tertentu (1=Senin .. 7=Minggu), terurut jam mulai.
  List<ScheduleModel> schedulesForDay(int dayOfWeek) {
    final List<ScheduleModel> items = _schedules
        .where((ScheduleModel s) => s.dayOfWeek == dayOfWeek)
        .toList();
    items.sort(
      (ScheduleModel a, ScheduleModel b) =>
          a.startMinutes.compareTo(b.startMinutes),
    );
    return items;
  }

  /// Jadwal hari ini berdasarkan hari lokal saat ini.
  List<ScheduleModel> get todaySchedules =>
      schedulesForDay(DateTime.now().weekday);

  /// Mengelompokkan jadwal per hari (1..7) untuk tampilan mingguan.
  Map<int, List<ScheduleModel>> get weeklyGroupedSchedules {
    final Map<int, List<ScheduleModel>> map = <int, List<ScheduleModel>>{};
    for (int day = 1; day <= 7; day++) {
      final List<ScheduleModel> items = schedulesForDay(day);
      if (items.isNotEmpty) {
        map[day] = items;
      }
    }
    return map;
  }

  void setDayFilter(int day) {
    if (_selectedDayFilter != day) {
      _selectedDayFilter = day;
      notifyListeners();
    }
  }

  List<ScheduleModel> detectConflicts({
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    String? excludeScheduleId,
  }) {
    return ScheduleConflictHelper.findConflicts(
      existingSchedules: _schedules,
      dayOfWeek: dayOfWeek,
      startTime: startTime,
      endTime: endTime,
      excludeScheduleId: excludeScheduleId,
    );
  }

  Future<void> loadSchedules(String uid, {bool forceRefresh = false}) async {
    if (!forceRefresh && _loadedUid == uid && _schedules.isNotEmpty) {
      return;
    }

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final RepositoryLoadResult<ScheduleModel> result = await _repository
        .fetchSchedules(uid);

    _loadedUid = uid;
    _schedules = result.items;
    _isFromCache = result.isFromCache;
    _syncNotice = result.warningMessage;
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addSchedule({
    required String uid,
    required String courseName,
    required String lecturer,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    required String classroom,
    required int color,
    String? notes,
  }) async {
    final DateTime now = DateTime.now();
    final ScheduleModel newItem = ScheduleModel(
      id: _repository.generateId(uid),
      userId: uid,
      courseName: courseName.trim(),
      lecturer: lecturer.trim(),
      dayOfWeek: dayOfWeek,
      startTime: startTime.trim(),
      endTime: endTime.trim(),
      classroom: classroom.trim(),
      color: color,
      notes: (notes != null && notes.trim().isNotEmpty) ? notes.trim() : null,
      createdAt: now,
      updatedAt: now,
    );

    await _repository.createSchedule(newItem);
    _schedules = <ScheduleModel>[..._schedules, newItem];
    _isFromCache = false;
    _syncNotice = null;
    notifyListeners();
  }

  Future<void> updateSchedule(ScheduleModel updated) async {
    final ScheduleModel stamped = updated.copyWith(updatedAt: DateTime.now());
    await _repository.updateSchedule(stamped);
    _schedules = _schedules
        .map((ScheduleModel s) => s.id == stamped.id ? stamped : s)
        .toList();
    _isFromCache = false;
    _syncNotice = null;
    notifyListeners();
  }

  Future<void> deleteSchedule(String uid, String scheduleId) async {
    await _repository.deleteSchedule(uid, scheduleId);
    _schedules = _schedules
        .where((ScheduleModel s) => s.id != scheduleId)
        .toList();
    notifyListeners();
  }

  void clearState() {
    _schedules = <ScheduleModel>[];
    _loadedUid = null;
    _isLoading = false;
    _isFromCache = false;
    _errorMessage = null;
    _syncNotice = null;
    _selectedDayFilter = 0;
    notifyListeners();
  }

  int _compareSchedules(ScheduleModel a, ScheduleModel b) {
    final int dayComp = a.dayOfWeek.compareTo(b.dayOfWeek);
    if (dayComp != 0) return dayComp;
    return a.startMinutes.compareTo(b.startMinutes);
  }
}
