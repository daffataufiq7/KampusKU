import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:kampusku/models/holiday_model.dart';
import 'package:kampusku/models/schedule_model.dart';
import 'package:kampusku/models/task_model.dart';
import 'package:kampusku/services/holiday_service.dart';

void main() {
  group('Models Serialization & HolidayService REST API Tests', () {
    test('ScheduleModel round-trip ke SQLite Map berhasil tanpa kehilangan atribut', () {
      final DateTime now = DateTime(2026, 12, 8, 9, 0);
      final ScheduleModel original = ScheduleModel(
        id: 'sch_101',
        userId: 'uid_abc',
        courseName: 'Basis Data',
        lecturer: 'Dosen Basis Data',
        dayOfWeek: 4,
        startTime: '09:20',
        endTime: '11:00',
        classroom: 'Lab DB',
        color: 0xFF27AE78,
        notes: 'Membawa laptop',
        createdAt: now,
        updatedAt: now,
      );

      final Map<String, dynamic> sqliteMap = original.toSqliteMap();
      final ScheduleModel restored = ScheduleModel.fromSqliteMap(sqliteMap);

      expect(restored.id, original.id);
      expect(restored.userId, original.userId);
      expect(restored.courseName, original.courseName);
      expect(restored.dayOfWeek, 4);
      expect(restored.notes, 'Membawa laptop');
    });

    test('TaskModel round-trip ke SQLite Map mengonversi bool ke integer 0/1 dengan benar', () {
      final DateTime now = DateTime(2026, 12, 8, 10, 0);
      final TaskModel original = TaskModel(
        id: 'tsk_202',
        userId: 'uid_abc',
        title: 'Presentasi Kelompok 6',
        courseName: 'Pengembangan Aplikasi Mobile',
        description: 'Menyiapkan 16 slide PPT',
        deadline: now.add(const Duration(days: 3)),
        priority: TaskPriority.high,
        isCompleted: true,
        completedAt: now,
        createdAt: now,
        updatedAt: now,
      );

      final Map<String, dynamic> map = original.toSqliteMap();
      expect(map['is_completed'], 1);

      final TaskModel restored = TaskModel.fromSqliteMap(map);
      expect(restored.isCompleted, isTrue);
      expect(restored.priority, TaskPriority.high);
      expect(restored.completedAt, isNotNull);
    });

    test(
      'HolidayService mem-parsing respons HTTP 200 JSON secara akurat',
      () async {
        final MockClient mockClient = MockClient((http.Request request) async {
          expect(request.url.scheme, 'https');
          return http.Response(
            jsonEncode(<String, dynamic>{
              'success': true,
              'data': <Map<String, dynamic>>[
                <String, dynamic>{
                  'date': '2026-08-17',
                  'day': 'Senin',
                  'name': 'Hari Kemerdekaan RI',
                  'type': 'holiday',
                },
                <String, dynamic>{
                  'date': '2026-12-24',
                  'day': 'Kamis',
                  'name': 'Cuti Bersama Natal',
                  'type': 'leave',
                },
              ],
            }),
            200,
          );
        });

        final HolidayService service = HolidayService(client: mockClient);
        final List<HolidayModel> holidays = await service.fetchHolidays(
          year: 2026,
        );

        expect(holidays.length, 2);
        expect(holidays.first.name, 'Hari Kemerdekaan RI');
        expect(holidays.first.isNationalHoliday, isTrue);
        expect(holidays.last.isNationalHoliday, isFalse);
      },
    );

    test('HolidayService melempar HolidayApiException pada HTTP non-200 atau JSON rusak', () async {
      final MockClient errorClient = MockClient((_) async {
        return http.Response('Internal Server Error', 500);
      });
      final HolidayService service500 = HolidayService(client: errorClient);
      expect(
        () => service500.fetchHolidays(year: 2026),
        throwsA(isA<HolidayApiException>()),
      );

      final MockClient badJsonClient = MockClient((_) async {
        return http.Response('{bukan_json_valid', 200);
      });
      final HolidayService serviceBadJson = HolidayService(
        client: badJsonClient,
      );
      expect(
        () => serviceBadJson.fetchHolidays(year: 2026),
        throwsA(isA<HolidayApiException>()),
      );
    });
  });
}
