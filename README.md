# Su Hatırlatıcı (Water Reminder)

Su içmeyi hatırlatan mobil uygulama. Susamış bir karakter seni bildirimlerle uyarır; 5, 7, 15 ve 30 günlük zincir serilerini kırmadan tamamlayabilirsin.

## Özellikler

- **Günlük hedef**: Günlük su hedefi (ml) ve bardak başına ml ayarı
- **Susamış karakter**: Ana sayfada animasyonlu karakter, bildirimlerde “susadım” mesajları
- **Bildirimler**: Seçtiğin saatlerde zamanlanmış hatırlatmalar (flutter_local_notifications)
- **Zincir serileri**: 5, 7, 15 ve 30 günlük seriler; ardışık günlerde hedefi tamamlayınca seri tamamlanır
- **Profil / İstatistik**: Toplam tamamlanan gün, mevcut ve en uzun zincir, tamamlanan seriler
- **Ayarlar**: Hedef, bardak ml, bildirimler aç/kapa, tema (açık/koyu/sistem), dil (TR/EN)

## Kurulum

1. [Flutter SDK](https://flutter.dev) kurulumunu yapın.
2. Proje dizininde:
   ```bash
   flutter pub get
   ```
3. Android/iOS platform dosyaları eksikse (ilk kurulumda):
   ```bash
   flutter create . --project-name water_reminder
   ```
   (Mevcut `lib/` ve `pubspec.yaml` korunur, platform klasörleri güncellenir.)
4. **Android release imzalama (store’a yüklemek için):**  
   `android/key.properties.example` dosyasını `android/key.properties` olarak kopyalayıp kendi şifre ve keystore bilgilerinizi girin. `key.properties` ve `*.jks` dosyaları `.gitignore`’da olduğu için GitHub’a **yüklenmez**.
5. Çalıştırma:
   ```bash
   flutter run
   ```

## Gizli dosyalar (GitHub’a yüklenmez)

Aşağıdaki dosyalar `.gitignore` ile hariç tutulur; **asla** repoya commit etmeyin:

- `android/key.properties` – Keystore şifreleri
- `android/app/*.jks` – İmza keystore dosyaları
- `.env`, `.env.*` – Ortam değişkenleri / API anahtarları (ileride kullanırsanız)

Şablon: `android/key.properties.example` → bunu kopyalayıp `key.properties` yapıp kendi değerlerinizi yazın.

## Proje yapısı

- `lib/main.dart` – Giriş noktası, Hive ve Provider kurulumu
- `lib/app.dart` – MaterialApp, tema, dil, onboarding kontrolü
- `lib/data/` – `DailyRecord` (Hive), `SettingsRepository`, `WaterRepository` (streak mantığı)
- `lib/services/notification_service.dart` – Zamanlanmış bildirimler, susamış mesajları
- `lib/screens/` – Onboarding, Ana sayfa, Seriler, Ayarlar, Profil
- `lib/widgets/thirsty_character.dart` – Susamış karakter (CustomPaint + hafif animasyon)
- `lib/theme/app_theme.dart` – Açık/koyu tema
- `lib/l10n/app_strings.dart` – TR/EN metinler

## Bağımlılıklar

- **provider** – State yönetimi
- **hive / hive_flutter** – Günlük kayıt ve streak verisi
- **shared_preferences** – Ayarlar (hedef, bildirim saatleri, tema, dil)
- **flutter_local_notifications** – Zamanlanmış bildirimler
- **timezone** – Bildirim zamanlaması
- **intl** – Tarih formatı
- **lottie** – (İsteğe bağlı) Karakter animasyonu için kullanılabilir

## “İlk 100 kişi” listesi

Bu özellik backend (sunucu) gerektirir. Şu an tüm veri cihazda; ileride Firebase veya Supabase ile leaderboard eklenebilir.
