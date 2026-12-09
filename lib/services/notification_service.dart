import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/task_model.dart';

class NotificationService {
  static final NotificationService instance = NotificationService._internal();
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  static const String _channelId = 'kampusku_deadline_channel';
  static const String _channelName = 'Pengingat Tenggat Tugas';
  static const String _channelDesc =
      'Notifikasi pengingat H-1 dan 1 jam sebelum tenggat tugas kuliah';

  Future<void> initialize() async {
    if (_isInitialized || kIsWeb) return;
    try {
      tz.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
      } catch (_) {
        // Gunakan zona waktu default apabila lokasi spesifik tidak tersedia.
      }

      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');

      const InitializationSettings settings = InitializationSettings(
        android: androidSettings,
      );

      await _plugin.initialize(settings: settings);
      _isInitialized = true;
    } catch (_) {
      // Aman diabaikan pada lingkungan unit test non-perangkat.
      _isInitialized = false;
    }
  }

  Future<bool> requestPermissionsIfNeeded() async {
    if (!_isInitialized || kIsWeb) return false;
    try {
      final AndroidFlutterLocalNotificationsPlugin? androidImplementation =
          _plugin
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >();
      final bool? granted = await androidImplementation
          ?.requestNotificationsPermission();
      return granted ?? true;
    } catch (_) {
      return false;
    }
  }

  int _notificationIdFor(String taskId, int slot) {
    return (taskId.hashCode.abs() % 1000000) * 10 + slot;
  }

  /// Menjadwalkan notifikasi H-1 (24 jam) dan H-1 jam sebelum tenggat tugas.
  Future<void> scheduleTaskReminders(
    TaskModel task, {
    required bool enabled,
    bool remindOneDayBefore = true,
    bool remindOneHourBefore = true,
  }) async {
    if (!_isInitialized || kIsWeb) return;
    await cancelTaskReminders(task.id);

    if (!enabled || task.isCompleted) return;

    final DateTime now = DateTime.now();

    if (remindOneDayBefore) {
      final DateTime h1Day = task.deadline.subtract(const Duration(days: 1));
      if (h1Day.isAfter(now)) {
        await _scheduleSingle(
          id: _notificationIdFor(task.id, 1),
          title: 'Pengingat Tugas Besok: ${task.title}',
          body: 'Mata kuliah ${task.courseName} jatuh tempo dalam 24 jam.',
          scheduledAt: h1Day,
        );
      }
    }

    if (remindOneHourBefore) {
      final DateTime h1Hour = task.deadline.subtract(const Duration(hours: 1));
      if (h1Hour.isAfter(now)) {
        await _scheduleSingle(
          id: _notificationIdFor(task.id, 2),
          title: 'Segera Jatuh Tempo (1 Jam): ${task.title}',
          body: 'Segera kumpulkan tugas ${task.courseName} sebelum tenggat!',
          scheduledAt: h1Hour,
        );
      }
    }
  }

  Future<void> _scheduleSingle({
    required int id,
    required String title,
    required String body,
    required DateTime scheduledAt,
  }) async {
    try {
      final tz.TZDateTime tzDate = tz.TZDateTime.from(scheduledAt, tz.local);
      const NotificationDetails details = NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
        ),
      );

      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tzDate,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } catch (_) {
      // Jangan pernah membuat aplikasi crash apabila alarm perangkat dibatasi OEM.
    }
  }

  Future<void> cancelTaskReminders(String taskId) async {
    if (!_isInitialized || kIsWeb) return;
    try {
      await _plugin.cancel(id: _notificationIdFor(taskId, 1));
      await _plugin.cancel(id: _notificationIdFor(taskId, 2));
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    if (!_isInitialized || kIsWeb) return;
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
