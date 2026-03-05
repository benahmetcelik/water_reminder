import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'daily_record.dart';

class WaterRepository extends ChangeNotifier {
  static const List<int> seriesLengths = [5, 7, 15, 30];

  Box<DailyRecord> get _dailyBox => Hive.box<DailyRecord>('daily_records');
  Box get _streakBox => Hive.box('streaks');

  DailyRecord getTodayRecord(int defaultGoalMl) {
    final key = DailyRecord.dateKeyFromDateTime(DateTime.now());
    var r = _dailyBox.get(key);
    if (r == null) {
      r = DailyRecord(dateKey: key, targetMl: defaultGoalMl);
      _dailyBox.put(key, r);
    }
    return r;
  }

  Future<void> addWater(int ml, int defaultGoalMl) async {
    final key = DailyRecord.dateKeyFromDateTime(DateTime.now());
    var r = _dailyBox.get(key);
    if (r == null) {
      r = DailyRecord(dateKey: key, targetMl: defaultGoalMl);
      _dailyBox.put(key, r);
    }
    r.consumedMl += ml;
    await r.save();
    _updateStreaks();
    notifyListeners();
  }

  List<DailyRecord> getCompletedDatesOrdered() {
    final list = _dailyBox.values.where((r) => r.isCompleted).toList();
    list.sort((a, b) => a.dateKey.compareTo(b.dateKey));
    return list;
  }

  int get currentStreakDays {
    final completed = getCompletedDatesOrdered();
    if (completed.isEmpty) return 0;
    final keys = completed.map((e) => e.dateKey).toSet();
    final today = DailyRecord.dateKeyFromDateTime(DateTime.now());
    if (!keys.contains(today)) return 0;
    int count = 0;
    DateTime d = DateTime.now();
    while (true) {
      final k = DailyRecord.dateKeyFromDateTime(d);
      if (!keys.contains(k)) break;
      count++;
      d = d.subtract(const Duration(days: 1));
    }
    return count;
  }

  int get longestStreakEver {
    final completed = getCompletedDatesOrdered();
    if (completed.isEmpty) return 0;
    final keys = completed.map((e) => e.dateKey).toList()..sort();
    int maxRun = 1;
    int run = 1;
    for (int i = 1; i < keys.length; i++) {
      final prev = DateTime.parse(keys[i - 1]);
      final curr = DateTime.parse(keys[i]);
      final diff = curr.difference(prev).inDays;
      if (diff == 1) {
        run++;
        if (run > maxRun) maxRun = run;
      } else {
        run = 1;
      }
    }
    return maxRun;
  }

  void _updateStreaks() {
    final completed = getCompletedDatesOrdered();
    if (completed.isEmpty) return;
    final keys = completed.map((e) => e.dateKey).toSet();
    final today = DailyRecord.dateKeyFromDateTime(DateTime.now());
    if (!keys.contains(today)) return;

    for (final length in seriesLengths) {
      final key = 'series_$length';
      final existing = _streakBox.get(key);
      if (existing == true) continue; // already completed this series

      int consecutive = 0;
      DateTime d = DateTime.now();
      for (int i = 0; i < length; i++) {
        final k = DailyRecord.dateKeyFromDateTime(d);
        if (!keys.contains(k)) break;
        consecutive++;
        d = d.subtract(const Duration(days: 1));
      }
      if (consecutive >= length) {
        _streakBox.put(key, true);
        _streakBox.put('${key}_completed_at', DateTime.now().toIso8601String());
      }
    }
    notifyListeners();
  }

  bool isSeriesCompleted(int length) =>
      _streakBox.get('series_$length') == true;

  String? seriesCompletedAt(int length) =>
      _streakBox.get('series_${length}_completed_at') as String?;

  int seriesProgress(int length) {
    final completed = getCompletedDatesOrdered();
    if (completed.isEmpty) return 0;
    final keys = completed.map((e) => e.dateKey).toSet();
    final today = DailyRecord.dateKeyFromDateTime(DateTime.now());
    if (!keys.contains(today)) return 0;
    int count = 0;
    DateTime d = DateTime.now();
    for (int i = 0; i < length; i++) {
      final k = DailyRecord.dateKeyFromDateTime(d);
      if (!keys.contains(k)) break;
      count++;
      d = d.subtract(const Duration(days: 1));
    }
    return count;
  }

  int totalDaysCompleted() =>
      _dailyBox.values.where((r) => r.isCompleted).length;

  /// Bugün hedefe ulaşınca kutlama gösterildi mi?
  bool hasCelebratedToday() {
    final key = 'celebrated_${DailyRecord.dateKeyFromDateTime(DateTime.now())}';
    return _streakBox.get(key) == true;
  }

  /// Bugünkü kutlamayı gösterildi olarak işaretle.
  Future<void> markCelebratedToday() async {
    final key = 'celebrated_${DailyRecord.dateKeyFromDateTime(DateTime.now())}';
    await _streakBox.put(key, true);
    notifyListeners();
  }

  /// Tüm günlük su kayıtlarını ve zincir verilerini siler (sıfırla).
  Future<void> clearAllData() async {
    await _dailyBox.clear();
    await _streakBox.clear();
    notifyListeners();
  }
}
