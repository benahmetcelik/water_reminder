# iOS IPA – Dağıtım İmzası (409 Invalid Signature) Çözümü

Transporter'da **"Invalid Signature" (409)** veya **"App.framework is not properly signed"** hatası alıyorsan, IPA'yı **Xcode ile Archive** edip yüklemen gerekir. Xcode, tüm framework'leri (App.framework dahil) dağıtım sertifikasıyla doğru imzalar.

---

## Adım 1: Projeyi hazırla

Terminalde:

```bash
cd /Users/benahmetcelik/Desktop/projects/water_reminder
flutter clean
flutter pub get
```

---

## Adım 2: Xcode'da aç

```bash
open ios/Runner.xcworkspace
```

*(`.xcworkspace` kullan, `.xcodeproj` değil.)*

---

## Adım 3: İmza ayarlarını kontrol et

1. Sol taraftan **Runner** projesini seç (mavi ikon).
2. Ortada **TARGETS** → **Runner** seçili olsun.
3. Üstten **Signing & Capabilities** sekmesine geç.
4. **Team:** Apple Developer hesabın seçili olsun (25TA6879NG).
5. **Automatically manage signing** işaretli olsun.
6. **Release** için de aynı Team’in seçili olduğundan emin ol (Debug/Release aynı takım).

---

## Adım 4: Archive al

1. Üstteki cihaz seçiciden **"Any iOS Device (arm64)"** seç (simulator değil).
2. Menüden **Product** → **Clean Build Folder** (Shift+Cmd+K).
3. **Product** → **Archive**.
4. Archive bitince **Organizer** penceresi açılır.

---

## Adım 5: App Store Connect’e yükle

1. Organizer’da oluşan archive’ı seç.
2. **Distribute App** butonuna tıkla.
3. **App Store Connect** → **Next**.
4. **Upload** → **Next**.
5. Seçenekleri varsayılan bırak (e.g. "Upload your app’s symbols", "Manage Version and Build Number" işaretli kalabilir) → **Next**.
6. İmza için **Automatically manage signing** → **Next**.
7. **Upload** ile yüklemeyi başlat.
8. Başarılı olunca **Done**.

---

## Adım 6: Transporter’a gerek kalmaz

Bu akışta IPA’yı Xcode kendisi App Store Connect’e yükler; **Transporter** kullanmana gerek kalmaz. Birkaç dakika sonra App Store Connect → My Apps → uygulaman → ilgili sürüm → **Build** bölümünde yeni build görünür.

---

## Hâlâ imza hatası alırsan

- **Xcode** → **Settings** (Cmd+,) → **Accounts** → Apple ID’ni seç → **Manage Certificates** → **"Apple Distribution"** sertifikanın listede olduğundan emin ol. Yoksa **+** → **Apple Distribution** ile oluştur.
- **developer.apple.com** → **Certificates, Identifiers & Profiles** → **Profiles** → Bundle ID’n (com.waterreminder.waterReminde) için **App Store** tipinde bir provisioning profile olduğundan emin ol. Xcode “Automatically manage signing” ile bunu senin için oluşturabilir; bazen ilk Archive’da bir kez giriş yapman gerekir.

Bu adımlarla 409 imza hatası genelde çözülür; sorun devam ederse Xcode'daki hata mesajını paylaş.

---

## "The archive did not include a dSYM for the objective_c.framework" uyarısı

Bu uyarı Xcode 16+ ve Flutter ile sık görülür. Yapılanlar:

1. **Podfile güncellendi:** Tüm pod'lar için `DEBUG_INFORMATION_FORMAT = dwarf-with-dsym` ayarlandı; bir sonraki archive'da framework'lerin dSYM üretmesi hedefleniyor.

2. **Temiz build al:** Terminal'de `flutter clean` → `flutter pub get`. Xcode'da **Product** → **Clean Build Folder**, sonra **Product** → **Archive** ile yeniden archive alıp tekrar yükle.

3. **Uyarı vs hata:** Bazen mesaj sadece uyarıdır ve yükleme yine de tamamlanır. App Store Connect'te build görünüyorsa incelemeye göndermeyi deneyebilirsin.

4. **Hâlâ engelliyorsa:** Flutter'ı güncelle (`flutter upgrade`), sonra tekrar clean + pub get ve Xcode ile Archive al.
