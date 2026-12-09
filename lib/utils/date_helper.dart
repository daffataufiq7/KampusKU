import 'package:intl/intl.dart';

import 'app_constants.dart';

class DateHelper {
  DateHelper._();

  /// Menghilangkan komponen jam/menit/detik agar tanggal dapat dijadikan key Map.
  static DateTime dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  /// Memeriksa apakah dua DateTime jatuh pada tanggal kalender yang sama.
  static bool isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  /// Mengembalikan sapaan Bahasa Indonesia sesuai jam lokal perangkat.
  static String greetingByTime([DateTime? now]) {
    final int hour = (now ?? DateTime.now()).hour;
    if (hour >= 4 && hour < 11) {
      return 'Selamat Pagi';
    } else if (hour >= 11 && hour < 15) {
      return 'Selamat Siang';
    } else if (hour >= 15 && hour < 18) {
      return 'Selamat Sore';
    } else {
      return 'Selamat Malam';
    }
  }

  /// Mengembalikan nama hari Bahasa Indonesia dari angka 1 (Senin) - 7 (Minggu).
  static String dayName(int dayOfWeek) {
    return AppConstants.dayNames[dayOfWeek] ?? 'Senin';
  }

  /// Format tanggal lengkap: "Selasa, 8 Desember 2026".
  static String formatFullDate(DateTime date) {
    try {
      return DateFormat('EEEE, d MMMM yyyy', 'id_ID').format(date);
    } catch (_) {
      return '${dayName(date.weekday)}, ${date.day}/${date.month}/${date.year}';
    }
  }

  /// Format tanggal ringkas: "8 Des 2026".
  static String formatShortDate(DateTime date) {
    try {
      return DateFormat('d MMM yyyy', 'id_ID').format(date);
    } catch (_) {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  /// Format tanggal & jam tenggat: "8 Des 2026 • 23:59".
  static String formatDateTime(DateTime date) {
    try {
      return DateFormat('d MMM yyyy • HH:mm', 'id_ID').format(date);
    } catch (_) {
      final String hh = date.hour.toString().padLeft(2, '0');
      final String mm = date.minute.toString().padLeft(2, '0');
      return '${date.day}/${date.month}/${date.year} • $hh:$mm';
    }
  }

  /// Mengubah string jam "HH:mm" menjadi total menit sejak pukul 00:00.
  static int timeStringToMinutes(String hhmm) {
    final List<String> parts = hhmm.trim().split(':');
    if (parts.length != 2) return -1;
    final int? hour = int.tryParse(parts[0]);
    final int? minute = int.tryParse(parts[1]);
    if (hour == null || minute == null) return -1;
    if (hour < 0 || hour > 23 || minute < 0 || minute > 59) return -1;
    return (hour * 60) + minute;
  }

  /// Format dua digit jam dan menit "HH:mm".
  static String formatHourMinute(int hour, int minute) {
    return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
  }

  /// Menghitung tanggal pada minggu berjalan untuk sebuah `dayOfWeek` (1..7).
  static DateTime dateForWeekdayInCurrentWeek(
    int dayOfWeek, [
    DateTime? reference,
  ]) {
    final DateTime ref = dateOnly(reference ?? DateTime.now());
    final int diff = dayOfWeek - ref.weekday;
    return ref.add(Duration(days: diff));
  }

  /// Keterangan sisa waktu tenggat tugas secara manusiawi dalam Bahasa Indonesia.
  static String relativeDeadlineLabel(
    DateTime deadline, {
    required bool isCompleted,
    DateTime? now,
  }) {
    if (isCompleted) {
      return 'Telah diselesaikan';
    }
    final DateTime current = now ?? DateTime.now();
    final Duration diff = deadline.difference(current);

    if (diff.isNegative) {
      final Duration overdue = current.difference(deadline);
      if (overdue.inDays >= 1) {
        return 'Terlambat ${overdue.inDays} hari';
      } else if (overdue.inHours >= 1) {
        return 'Terlambat ${overdue.inHours} jam';
      } else {
        return 'Terlambat ${overdue.inMinutes.clamp(1, 59)} menit';
      }
    }

    if (diff.inDays >= 2) {
      return '${diff.inDays} hari lagi';
    } else if (diff.inHours >= 1) {
      return '${diff.inHours} jam lagi';
    } else {
      return '${diff.inMinutes.clamp(1, 59)} menit lagi';
    }
  }
}
