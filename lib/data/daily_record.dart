import 'package:hive/hive.dart';

part 'daily_record.g.dart';

@HiveType(typeId: 0)
class DailyRecord extends HiveObject {
  @HiveField(0)
  final String dateKey; // yyyy-MM-dd

  @HiveField(1)
  int targetMl;

  @HiveField(2)
  int consumedMl;

  DailyRecord({
    required this.dateKey,
    required this.targetMl,
    this.consumedMl = 0,
  });

  bool get isCompleted => consumedMl >= targetMl;

  static String dateKeyFromDateTime(DateTime d) {
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }
}
