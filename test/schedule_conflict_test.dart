import 'package:flutter_test/flutter_test.dart';
import 'package:kampusku/models/schedule_model.dart';
import 'package:kampusku/utils/schedule_conflict_helper.dart';

void main() {
  group('ScheduleConflictHelper Unit Tests', () {
    final DateTime now = DateTime(2026, 12, 8);
    final List<ScheduleModel> sampleSchedules = <ScheduleModel>[
      ScheduleModel(
        id: 's1',
        userId: 'u1',
        courseName: 'Pengembangan Aplikasi Mobile',
        lecturer: 'Dzul Fadli Rahman, M.Sc.',
        dayOfWeek: 2, // Selasa
        startTime: '07:30',
        endTime: '10:50',
        classroom: 'Lab RPL',
        color: 0xFF254B83,
        createdAt: now,
        updatedAt: now,
      ),
      ScheduleModel(
        id: 's2',
        userId: 'u1',
        courseName: 'Keamanan Jaringan',
        lecturer: 'Dosen TI',
        dayOfWeek: 2, // Selasa
        startTime: '13:00',
        endTime: '14:40',
        classroom: 'Lab Jaringan',
        color: 0xFF4F86EF,
        createdAt: now,
        updatedAt: now,
      ),
    ];

    test('mendeteksi jadwal yang beririsan jam pada hari yang sama', () {
      final List<ScheduleModel> conflicts =
          ScheduleConflictHelper.findConflicts(
            existingSchedules: sampleSchedules,
            dayOfWeek: 2,
            startTime: '09:20',
            endTime: '11:00',
          );
      expect(conflicts.length, 1);
      expect(conflicts.first.id, 's1');
    });

    test('tidak menganggap bentrok jika jam selesai tepat sama dengan jam mulai berikutnya', () {
      final List<ScheduleModel> conflicts =
          ScheduleConflictHelper.findConflicts(
            existingSchedules: sampleSchedules,
            dayOfWeek: 2,
            startTime: '10:50',
            endTime: '12:30',
          );
      expect(conflicts, isEmpty);
    });

    test(
      'mengabaikan jadwal diri sendiri saat mode edit (excludeScheduleId)',
      () {
        final List<ScheduleModel> conflicts =
            ScheduleConflictHelper.findConflicts(
              existingSchedules: sampleSchedules,
              dayOfWeek: 2,
              startTime: '07:30',
              endTime: '10:50',
              excludeScheduleId: 's1',
            );
        expect(conflicts, isEmpty);
      },
    );
  });
}
