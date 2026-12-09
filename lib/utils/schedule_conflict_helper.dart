import '../models/schedule_model.dart';
import 'date_helper.dart';

class ScheduleConflictHelper {
  ScheduleConflictHelper._();

  /// Mendeteksi seluruh jadwal lain pada hari yang sama yang waktunya bertabrakan
  /// dengan kandidat jadwal (`dayOfWeek`, `startTime`, `endTime`).
  ///
  /// Dua rentang waktu [startA, endA) dan [startB, endB) bertabrakan apabila:
  /// `startA < endB && startB < endA`.
  static List<ScheduleModel> findConflicts({
    required List<ScheduleModel> existingSchedules,
    required int dayOfWeek,
    required String startTime,
    required String endTime,
    String? excludeScheduleId,
  }) {
    final int candidateStart = DateHelper.timeStringToMinutes(startTime);
    final int candidateEnd = DateHelper.timeStringToMinutes(endTime);
    if (candidateStart < 0 ||
        candidateEnd < 0 ||
        candidateEnd <= candidateStart) {
      return const <ScheduleModel>[];
    }

    return existingSchedules.where((ScheduleModel item) {
      if (excludeScheduleId != null && item.id == excludeScheduleId) {
        return false;
      }
      if (item.dayOfWeek != dayOfWeek) {
        return false;
      }
      final int itemStart = item.startMinutes;
      final int itemEnd = item.endMinutes;
      if (itemStart < 0 || itemEnd < 0) return false;

      return candidateStart < itemEnd && itemStart < candidateEnd;
    }).toList();
  }
}
