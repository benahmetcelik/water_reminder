# Google Play Store’a Güncelleme Yayınlama

## 1. Sürüm numarasını artır (her güncellemede)

`pubspec.yaml` içinde:

```yaml
version: 1.0.1+2
#         ^^^^^ ^^
#         │     └── versionCode (tam sayı, her yüklemede artmalı)
#         └──────── versionName (kullanıcının gördüğü, örn. 1.0.1 veya 1.1.0)
```

- **versionCode** (+, sonraki sayı): Her Play’e yüklediğin yeni APK/AAB için bir öncekinden **büyük** olmalı (örn. 1 → 2 → 3).
- **versionName**: İstersen 1.0.0 → 1.0.1 (küçük güncelleme) veya 1.1.0 (yeni özellik) yap.

Bu güncelleme için: `1.0.1+2` ayarlandı (önceki 1.0.0+1 idi).

---

## 2. Release imzalama (ilk kez yayınladıysan)

Play Console’da uygulama **zaten yayındaysa** ve ilk yayında kullandığın anahtarla imzaladıysan, aynı imzayı kullanmalısın.

- **Play App Signing** açıksa: Genelde **upload key** ile imzalarsın; Play kendi anahtarıyla son imzayı yapar.  
- Projede `android/key.properties` ve `signingConfig` yoksa, şu an **debug** ile imzalı (build.gradle.kts’te `signingConfig = signingConfigs.getByName("debug")`).  
  - İlk uygulamayı debug ile yüklediysen, güncellemeyi de **aynı debug keystore** ile imzalamalısın.  
  - İlk uygulamayı release keystore ile yüklediysen, güncellemeyi de **aynı release keystore** ile imzalamalısın.

Release keystore kullanacaksan:

1. `android/key.properties` oluştur (projeye commit etme, `.gitignore`’a ekle):

```properties
storePassword=<keystore-şifresi>
keyPassword=<key-şifresi>
keyAlias=<alias-adı>
storeFile=<keystore-dosyasının-yolu>
```

2. `android/app/build.gradle.kts` içinde `android { ... }` bloğunda signing config’i tanımla ve `buildTypes.release` içinde kullan.

Şu an projede release için debug imzası kullanılıyor; ilk yayını da böyle yaptıysan aynen `flutter build appbundle` yeterli.

---

## 3. App Bundle (AAB) oluştur

Terminalde proje kökünde:

```bash
flutter clean
flutter pub get
flutter build appbundle
```

Çıktı:

- `build/app/outputs/bundle/release/app-release.aab`

Bu dosyayı Google Play’e yükleyeceksin.

---

## 4. Play Console’da güncelleme yayınlama

1. **play.google.com/console** → Giriş yap → Uygulamanı seç.
2. Sol menüden **Yayınlama** → **Üretim** (veya **İç sürüm testi** / **Kapalı test**).
3. **Yeni sürüm oluştur**.
4. **Uygulama paketleri** alanında **AAB yükle** → `app-release.aab` dosyasını seç.
5. **Sürüm notları** ekle (örn. Türkçe):
   - "Android cihazlarda bildirimlerin gelmemesi sorunu giderildi. Bildirim kanalı iyileştirildi."
6. **İncele** → **Sürümü başlat** (veya önce **İncelemeye gönder**).

İnceleme birkaç saat ile birkaç gün sürebilir. Onaydan sonra güncelleme kullanıcılara kademeli veya tam rollout ile sunulur.

---

## Özet komutlar

```bash
# Sürüm pubspec.yaml'da zaten 1.0.1+2 yapıldı
flutter clean
flutter pub get
flutter build appbundle
# AAB: build/app/outputs/bundle/release/app-release.aab
```

Sonrası: Play Console → Uygulama → Üretim (veya test) → Yeni sürüm → AAB yükle → Sürüm notu → Başlat.
