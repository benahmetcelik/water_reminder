import 'package:flutter/material.dart';

class AppStrings {
  final Locale locale;

  AppStrings(this.locale) : _tr = locale.languageCode == 'tr';

  final bool _tr;

  String get appTitle => _tr ? 'Su Hatırlatıcı 2026 - Yapay Zeka' : 'Water Reminder 2026 - AI';
  String get start => _tr ? 'Başla' : 'Start';
  String get continue_ => _tr ? 'Devam' : 'Continue';
  String get getStarted => _tr ? 'Başlayalım' : "Let's Go";
  String get welcomeSubtitle => _tr
      ? 'Susamış arkadaşın seni su içmeye davet ediyor. Günlük hedefini belirle, zinciri kırma!'
      : 'Your thirsty friend invites you to drink water. Set your daily goal, don\'t break the chain!';
  String get dailyGoal => _tr ? 'Günlük hedef' : 'Daily goal';
  String get dailyGoalHint => _tr ? 'Günde kaç ml su içmek istiyorsun?' : 'How many ml of water per day?';
  String get oneGlassMl => _tr ? 'Bir bardak kaç ml?' : 'How many ml per glass?';
  String get readyTitle => _tr ? 'Hazırsın!' : "You're ready!";
  String readySubtitle(int goalMl, int glassMl) => _tr
      ? 'Günlük hedefin: $goalMl ml (bardak başına $glassMl ml). Bildirimlerle seni hatırlatacağız.'
      : 'Your daily goal: $goalMl ml ($glassMl ml per glass). We\'ll remind you with notifications.';
  String todayGlasses(int current, int target) => _tr ? 'Bugün $current / $target bardak' : 'Today $current / $target glasses';
  String get addOneGlass => _tr ? '1 bardak ekle' : 'Add 1 glass';
  String streakDays(int n) => _tr ? '$n günlük zincir!' : '$n day streak!';
  String get settings => _tr ? 'Ayarlar' : 'Settings';
  String get series => _tr ? 'Zincir Serileri' : 'Chain Series';
  String get seriesIntro => _tr
      ? 'Zinciri kırma! Ardışık günlerde hedefini tamamla, seriyi bitir.'
      : "Don't break the chain! Complete your goal on consecutive days to finish a series.";
  String seriesDays(int n) => _tr ? '$n günlük seri' : '$n day series';
  String get completed => _tr ? 'Tamamlandı' : 'Completed';
  String progress(int a, int b) => _tr ? '$a / $b gün' : '$a / $b days';
  String get profile => _tr ? 'Profil & İstatistik' : 'Profile & Stats';
  String get totalDaysCompleted => _tr ? 'Toplam tamamlanan gün' : 'Total days completed';
  String get currentStreak => _tr ? 'Mevcut zincir' : 'Current streak';
  String get longestStreak => _tr ? 'En uzun zincir' : 'Longest streak';
  String days(int n) => _tr ? '$n gün' : '$n days';
  String get notifications => _tr ? 'Bildirimler' : 'Notifications';
  String get notificationsSubtitle => _tr ? 'Susamış karakter seni hatırlatsın' : 'Let the thirsty character remind you';
  String get testNotification => _tr ? 'Test bildirimi gönder' : 'Send test notification';
  String get testNotificationSent => _tr ? 'Bildirim gönderildi!' : 'Notification sent!';
  String get testNotificationIn5 => _tr ? '5 saniye sonra gönder' : 'Send in 5 seconds';
  String testNotificationIn5Hint(int n) => _tr
      ? '$n saniye sonra bildirim gelecek. Uygulamayı kapatabilir veya arka plana alabilirsin.'
      : 'Notification in $n seconds. You can close or background the app.';
  String get theme => _tr ? 'Tema' : 'Theme';
  String get light => _tr ? 'Açık' : 'Light';
  String get dark => _tr ? 'Koyu' : 'Dark';
  String get system => _tr ? 'Sistem' : 'System';
  String get language => _tr ? 'Dil' : 'Language';
  String get home => _tr ? 'Ana Sayfa' : 'Home';
  String get navSeries => _tr ? 'Seriler' : 'Series';
  String get navProfile => _tr ? 'Profil' : 'Profile';
  String get resetValues => _tr ? 'Değerleri sıfırla' : 'Reset to defaults';
  String get resetConfirm => _tr
      ? 'Tüm ayarlar varsayılana dönecek. Emin misin?'
      : 'All settings will be reset to default. Are you sure?';
  String get resetDone => _tr ? 'Ayarlar sıfırlandı.' : 'Settings reset.';
  String get celebrationTitle => _tr ? 'Tebrikler!' : 'Congratulations!';
  String get celebrationSubtitle => _tr ? 'Hedefine ulaştın!' : "You've reached your goal!";
  String get todaysGains => _tr ? 'Bugünkü kazanımlar' : "Today's gains";
  String get benefitUnlocked => _tr ? 'Kazanım açıldı!' : 'Benefit unlocked!';
  String get great => _tr ? 'Harika!' : 'Great!';
  String unlocksAtMl(int ml) => _tr ? '$ml ml\'de açılır' : 'Unlocks at $ml ml';
}

extension AppStringsContext on BuildContext {
  AppStrings get strings => AppStrings( Localizations.localeOf(this));
}
