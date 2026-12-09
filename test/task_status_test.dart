import 'package:flutter_test/flutter_test.dart';
import 'package:kampusku/models/task_model.dart';

void main() {
  group('TaskModel Dynamic Status Calculation Tests', () {
    final DateTime refNow = DateTime(2026, 12, 8, 12, 0);

    TaskModel buildTask({
      required DateTime deadline,
      bool isCompleted = false,
    }) {
      return TaskModel(
        id: 't1',
        userId: 'u1',
        title: 'Proyek Akhir KampusKu',
        courseName: 'Pengembangan Aplikasi Mobile',
        description: 'Implementasi aplikasi dan PPT',
        deadline: deadline,
        priority: TaskPriority.high,
        isCompleted: isCompleted,
        createdAt: refNow,
        updatedAt: refNow,
      );
    }

    test('status adalah Selesai apabila isCompleted == true walaupun lewat tenggat', () {
      final TaskModel task = buildTask(
        deadline: refNow.subtract(const Duration(days: 2)),
        isCompleted: true,
      );
      expect(task.dynamicStatus(refNow), TaskStatus.completed);
    });

    test(
      'status adalah Terlambat apabila belum selesai dan melewati tenggat',
      () {
        final TaskModel task = buildTask(
          deadline: refNow.subtract(const Duration(hours: 1)),
        );
        expect(task.dynamicStatus(refNow), TaskStatus.overdue);
      },
    );

    test('status adalah Mendekati Tenggat apabila sisa waktu <= 48 jam', () {
      final TaskModel task = buildTask(
        deadline: refNow.add(const Duration(hours: 24)),
      );
      expect(task.dynamicStatus(refNow), TaskStatus.approaching);
    });

    test('status adalah Belum Selesai apabila sisa waktu > 48 jam', () {
      final TaskModel task = buildTask(
        deadline: refNow.add(const Duration(days: 5)),
      );
      expect(task.dynamicStatus(refNow), TaskStatus.pending);
    });
  });
}
