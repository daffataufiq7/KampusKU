import 'package:flutter/material.dart';

import '../services/notification_service.dart';
import '../services/preferences_service.dart';

class SettingsProvider extends ChangeNotifier {
  final PreferencesService _preferencesService;
  final NotificationService _notificationService;

  ThemeMode _themeMode = ThemeMode.light;
  bool _reminderEnabled = true;
  bool _remindH1Day = true;
  bool _remindH1Hour = true;
  bool _isLoaded = false;

  SettingsProvider({
    PreferencesService? preferencesService,
    NotificationService? notificationService,
  }) : _preferencesService = preferencesService ?? PreferencesService(),
       _notificationService =
           notificationService ?? NotificationService.instance;

  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode => _themeMode == ThemeMode.dark;
  bool get reminderEnabled => _reminderEnabled;
  bool get remindH1Day => _remindH1Day;
  bool get remindH1Hour => _remindH1Hour;
  bool get isLoaded => _isLoaded;

  Future<void> loadSettings() async {
    _themeMode = await _preferencesService.getThemeMode();
    _reminderEnabled = await _preferencesService.getReminderEnabled();
    _remindH1Day = await _preferencesService.getReminderH1Day();
    _remindH1Hour = await _preferencesService.getReminderH1Hour();
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;
    _themeMode = mode;
    notifyListeners();
    await _preferencesService.setThemeMode(mode);
  }

  Future<void> toggleDarkMode(bool isDark) async {
    await setThemeMode(isDark ? ThemeMode.dark : ThemeMode.light);
  }

  Future<void> setReminderEnabled(bool enabled) async {
    _reminderEnabled = enabled;
    notifyListeners();
    await _preferencesService.setReminderEnabled(enabled);
    if (enabled) {
      await _notificationService.requestPermissionsIfNeeded();
    }
  }

  Future<void> setRemindH1Day(bool enabled) async {
    _remindH1Day = enabled;
    notifyListeners();
    await _preferencesService.setReminderH1Day(enabled);
  }

  Future<void> setRemindH1Hour(bool enabled) async {
    _remindH1Hour = enabled;
    notifyListeners();
    await _preferencesService.setReminderH1Hour(enabled);
  }
}
