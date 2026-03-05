import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsRepository extends ChangeNotifier {
  static const _keyOnboarding = 'onboarding_done';
  static const _keyGoalMl = 'goal_ml';
  static const _keyGlassMl = 'glass_ml';
  static const _keyNotificationsEnabled = 'notifications_enabled';
  static const _keyNotificationTimes = 'notification_times'; // JSON list of "HH:mm"
  static const _keyThemeMode = 'theme_mode'; // light, dark, system
  static const _keyLocale = 'locale'; // tr, en

  bool _hasCompletedOnboarding = false;
  int _goalMl = 2000;
  int _glassMl = 250;
  bool _notificationsEnabled = true;
  List<TimeOfDay> _notificationTimes = [
    const TimeOfDay(hour: 9, minute: 0),
    const TimeOfDay(hour: 12, minute: 0),
    const TimeOfDay(hour: 15, minute: 0),
    const TimeOfDay(hour: 18, minute: 0),
  ];
  ThemeMode _themeMode = ThemeMode.system;
  Locale? _locale;

  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  int get goalMl => _goalMl;
  int get glassMl => _glassMl;
  bool get notificationsEnabled => _notificationsEnabled;
  List<TimeOfDay> get notificationTimes => List.unmodifiable(_notificationTimes);
  ThemeMode get themeMode => _themeMode;
  Locale? get locale => _locale;

  set hasCompletedOnboarding(bool v) {
    _hasCompletedOnboarding = v;
    _save();
    notifyListeners();
  }

  set goalMl(int v) {
    _goalMl = v.clamp(500, 5000);
    _save();
    notifyListeners();
  }

  set glassMl(int v) {
    _glassMl = v.clamp(100, 500);
    _save();
    notifyListeners();
  }

  set notificationsEnabled(bool v) {
    _notificationsEnabled = v;
    _save();
    notifyListeners();
  }

  set notificationTimes(List<TimeOfDay> v) {
    _notificationTimes = List.from(v);
    _save();
    notifyListeners();
  }

  set themeMode(ThemeMode v) {
    _themeMode = v;
    _save();
    notifyListeners();
  }

  set locale(Locale? v) {
    _locale = v;
    _save();
    notifyListeners();
  }

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _hasCompletedOnboarding = prefs.getBool(_keyOnboarding) ?? false;
    _goalMl = prefs.getInt(_keyGoalMl) ?? 2000;
    _glassMl = prefs.getInt(_keyGlassMl) ?? 250;
    _notificationsEnabled = prefs.getBool(_keyNotificationsEnabled) ?? true;
    final timesJson = prefs.getString(_keyNotificationTimes);
    if (timesJson != null) {
      try {
        final list = jsonDecode(timesJson) as List<dynamic>;
        _notificationTimes = list
            .map((e) => _timeFromString(e as String))
            .whereType<TimeOfDay>()
            .toList();
        if (_notificationTimes.isEmpty) _notificationTimes = _defaultTimes();
      } catch (_) {}
    }
    final theme = prefs.getString(_keyThemeMode);
    if (theme == 'light') _themeMode = ThemeMode.light;
    else if (theme == 'dark') _themeMode = ThemeMode.dark;
    else _themeMode = ThemeMode.system;
    final loc = prefs.getString(_keyLocale);
    if (loc != null && loc.isNotEmpty) _locale = Locale(loc);
  }

  List<TimeOfDay> _defaultTimes() => [
        const TimeOfDay(hour: 9, minute: 0),
        const TimeOfDay(hour: 12, minute: 0),
        const TimeOfDay(hour: 15, minute: 0),
        const TimeOfDay(hour: 18, minute: 0),
      ];

  static String _timeToString(TimeOfDay t) =>
      '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
  static TimeOfDay? _timeFromString(String s) {
    final parts = s.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null || h < 0 || h > 23 || m < 0 || m > 59) return null;
    return TimeOfDay(hour: h, minute: m);
  }

  /// Ayarları varsayılana döndürür (onboarding durumu değişmez).
  Future<void> resetToDefaults() async {
    _goalMl = 2000;
    _glassMl = 250;
    _notificationsEnabled = true;
    _notificationTimes = _defaultTimes();
    _themeMode = ThemeMode.system;
    _locale = null;
    await _save();
    notifyListeners();
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_keyOnboarding, _hasCompletedOnboarding);
    await prefs.setInt(_keyGoalMl, _goalMl);
    await prefs.setInt(_keyGlassMl, _glassMl);
    await prefs.setBool(_keyNotificationsEnabled, _notificationsEnabled);
    await prefs.setString(
      _keyNotificationTimes,
      jsonEncode(_notificationTimes.map(_timeToString).toList()),
    );
    await prefs.setString(
      _keyThemeMode,
      _themeMode == ThemeMode.light
          ? 'light'
          : _themeMode == ThemeMode.dark
              ? 'dark'
              : 'system',
    );
    await prefs.setString(_keyLocale, _locale?.languageCode ?? '');
  }
}
