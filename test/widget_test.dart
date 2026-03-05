import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:water_reminder/data/daily_record.dart';

void main() {
  group('DailyRecord', () {
    test('dateKeyFromDateTime formats correctly', () {
      final d = DateTime(2025, 2, 14);
      expect(DailyRecord.dateKeyFromDateTime(d), '2025-02-14');
    });

    test('isCompleted when consumedMl >= targetMl', () {
      final r = DailyRecord(dateKey: '2025-02-14', targetMl: 2000, consumedMl: 2000);
      expect(r.isCompleted, true);
      r.consumedMl = 1999;
      expect(r.isCompleted, false);
    });
  });
}
