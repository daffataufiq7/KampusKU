import 'package:flutter_test/flutter_test.dart';
import 'package:kampusku/models/schedule_model.dart';
import 'package:kampusku/models/task_model.dart';
import 'package:kampusku/services/database_service.dart';
import 'package:kampusku/services/preferences_service.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  tearDownAll(() async {
    await DatabaseService.instance.close();
  });

  group('SQLite Cache & Multi-User Isolation Tests', () {
    test('data jadwal dan tugas tersimpan per user_id dan tidak bocor ke akun lain', () async {
      final DatabaseService db = DatabaseService.instance;
      final DateTime now = DateTime(2026, 12, 8, 14, 0);

      final ScheduleModel userASchedule = ScheduleModel(
        id: 'sch_a1',
        userId: 'user_A',
        courseName: 'Pengembangan Aplikasi Mobile',
        lecturer: 'Dzul Fadli Rahman, M.Sc.',
        dayOfWeek: 2,
        startTime: '07:30',
        endTime: '10:50',
        classroom: 'Lab Mobile',
        color: 0xFF254B83,
        createdAt: now,
        updatedAt: now,
      );

      final ScheduleModel userBSchedule = ScheduleModel(
        id: 'sch_b1',
        userId: 'user_B',
        courseName: 'Kecerdasan Buatan',
        lecturer: 'Dosen AI',
        dayOfWeek: 3,
        startTime: '13:00',
        endTime: '14:40',
        classroom: 'Lab AI',
        color: 0xFF4F86EF,
        createdAt: now,
        updatedAt: now,
      );

      await db.replaceUserSchedules('user_A', <ScheduleModel>[userASchedule]);
      await db.replaceUserSchedules('user_B', <ScheduleModel>[userBSchedule]);

      final List<ScheduleModel> cachedA = await db.getCachedSchedules('user_A');
      final List<ScheduleModel> cachedB = await db.getCachedSchedules('user_B');

      expect(cachedA.length, 1);
      expect(cachedA.first.courseName, 'Pengembangan Aplikasi Mobile');
      expect(cachedB.length, 1);
      expect(cachedB.first.courseName, 'Kecerdasan Buatan');

      final TaskModel taskA = TaskModel(
        id: 'tsk_a1',
        userId: 'user_A',
        title: 'Tugas KampusKu',
        courseName: 'Pengembangan Aplikasi Mobile',
        description: 'Implementasi cache SQLite',
        deadline: now.add(const Duration(days: 2)),
        priority: TaskPriority.high,
        isCompleted: false,
        createdAt: now,
        updatedAt: now,
      );

      await db.replaceUserTasks('user_A', <TaskModel>[taskA]);
      await db.replaceUserTasks('user_B', const <TaskModel>[]);

      expect((await db.getCachedTasks('user_A')).length, 1);
      expect(await db.getCachedTasks('user_B'), isEmpty);
    });
  });

  group('SharedPreferences Persistence Tests', () {
    test('PreferencesService menyimpan tema dan preferensi pengingat secara persisten', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final PreferencesService prefs = PreferencesService();

      expect(await prefs.getThemeMode(), ThemeMode.light);
      await prefs.setThemeMode(ThemeMode.dark);
      expect(await prefs.getThemeMode(), ThemeMode.dark);

      await prefs.setReminderEnabled(false);
      expect(await prefs.getReminderEnabled(), isFalse);
    });
  });
}
