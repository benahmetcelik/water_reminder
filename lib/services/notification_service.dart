import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:water_reminder/data/settings_repository.dart';

class NotificationService {
  NotificationService._();
  static final instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const List<String> thirstyMessages = [
    'Ben susadım, sen de bir yudum al! 💧',
    'Su zamanı! Benimle birlikte bir bardak içelim.',
    'Susadım... Sen de bir yudum alır mısın?',
    'Hatırlatma: Su içme zamanı! 💦',
    'Bir bardak su seni ferahlatır. Hadi!',
    'Su içmeyi unutma! Ben hatırlattım 😊',
    'Şimdi bir bardak su içmek iyi gelir.',
    'Su iç, seni güçlü tutar!',
  ];

  Future<void> init(SettingsRepository settings) async {
    try {
      tz_data.initializeTimeZones();
      try {
        tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
      } catch (_) {}
    } catch (_) {}

    const android = AndroidInitializationSettings('@android:drawable/sym_def_app_icon');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
    );
    const initSettings = InitializationSettings(android: android, iOS: ios);
    await _plugin.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onResponse,
    );

    if (Platform.isAndroid) {
      await _requestAndroidPermission();
      await _createAndroidChannel();
    }
    if (Platform.isIOS) {
      await _requestIosPermission();
    }
    await rescheduleAll(settings);
  }

  Future<void> _requestIosPermission() async {
    final iosPlugin = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    if (iosPlugin != null) {
      await iosPlugin.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  void _onResponse(NotificationResponse response) {}

  Future<void> _requestAndroidPermission() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
    }
  }

  /// Android 8+ için bildirim kanalını yüksek öncelikle oluşturur.
  /// Kanal bir kez oluşturulunca cihazda önceliği değiştirilemez; bu yüzden
  /// uygulama açılışında high importance ile oluşturuyoruz.
  Future<void> _createAndroidChannel() async {
    final androidPlugin = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    if (androidPlugin == null) return;
    const channel = AndroidNotificationChannel(
      'water_reminder_channel',
      'Su Hatırlatmaları',
      description: 'Günlük su içme hatırlatmaları',
      importance: Importance.high,
      playSound: true,
      enableVibration: true,
    );
    await androidPlugin.createNotificationChannel(channel);
  }

  static AndroidNotificationDetails get _androidDetails => const AndroidNotificationDetails(
    'water_reminder_channel',
    'Su Hatırlatmaları',
    channelDescription: 'Günlük su içme hatırlatmaları',
    importance: Importance.high,
    priority: Priority.high,
    playSound: true,
    enableVibration: true,
  );

  Future<void> rescheduleAll(SettingsRepository settings) async {
    await _plugin.cancelAll();
    if (!settings.notificationsEnabled) return;
    final messages = List<String>.from(thirstyMessages)..shuffle();
    int index = 0;
    for (final time in settings.notificationTimes) {
      final msg = messages[index % messages.length];
      index++;
      await _scheduleDaily(
        time.hour,
        time.minute,
        msg,
        id: time.hour * 60 + time.minute,
      );
    }
  }

  Future<void> _scheduleDaily(int hour, int minute, String body,
      {required int id}) async {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id,
      'Su Hatırlatıcı',
      body,
      scheduled,
      NotificationDetails(
        android: _androidDetails,
        iOS: const DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Hemen bir test bildirimi gösterir (Ayarlar'dan denemek için).
  Future<void> showTestNotification() async {
    final messages = List<String>.from(thirstyMessages)..shuffle();
    final body = messages.first;
    await _plugin.show(
      999999,
      'Su Hatırlatıcı',
      body,
      NotificationDetails(
        android: _androidDetails,
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );
  }

  /// [seconds] saniye sonra bir test bildirimi zamanlar. Uygulamayı kapatıp bildirimi görmek için kullanılır.
  Future<void> scheduleTestInSeconds(int seconds) async {
    final messages = List<String>.from(thirstyMessages)..shuffle();
    final body = messages.first;
    final scheduled = tz.TZDateTime.now(tz.local).add(Duration(seconds: seconds));
    await _plugin.zonedSchedule(
      999998,
      'Su Hatırlatıcı',
      body,
      scheduled,
      NotificationDetails(
        android: _androidDetails,
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }
}
