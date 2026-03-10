# App Store’a Yükleme – Hızlı Başlangıç

Bu dosya, uygulamayı App Store’a yüklemek için **sırayla** yapman gereken adımların kısa özetidir. Detay için `APP_STORE_YAYINLAMA_ADIMLARI.md` dosyasına bak.

---

## ✅ Önceden tamamlanması gerekenler

| Gereksinim | Durum |
|------------|--------|
| **Apple Developer Program** (99 USD/yıl) | [developer.apple.com/programs](https://developer.apple.com/programs/) |
| **Xcode** (güncel) Mac’te kurulu | App Store’dan indir |
| **Team** Xcode’da seçili | Projede `DEVELOPMENT_TEAM = 25TA6879NG` ayarlı |

---

## 1. Uygulama ikonu (zorunlu)

App Store **1024x1024 px** ikon ister.

1. **1024x1024** PNG dosyası oluştur (su damlası, bardak vb.).
2. Dosyayı şuraya koy: `assets/icon/app_icon.png`
3. Terminalde:
   ```bash
   cd /Users/benahmetcelik/Desktop/projects/water_reminder
   dart run flutter_launcher_icons
   ```

İkon yoksa mağaza listelemesi tamamlanamaz.

---

## 2. App Store Connect’te uygulama kaydı

1. [appstoreconnect.apple.com](https://appstoreconnect.apple.com) → **My Apps** → **+** → **New App**
2. **Bundle ID:** `com.waterreminder.waterReminde` (listeden seç; yoksa önce [developer.apple.com](https://developer.apple.com) → Identifiers’dan App ID oluştur)
3. **Name:** Su Hatırlatıcı 2026 - Yapay Zeka  
   **SKU:** `water-reminder-2026`  
   **Primary Language:** Turkish

---

## 3. Mağaza bilgileri

- **Kategori:** Health & Fitness veya Lifestyle  
- **Yaş:** 4+  
- **Fiyat:** Free  
- **Açıklama / anahtar kelimeler / sürüm notları:** `APP_STORE_YAYINLAMA_ADIMLARI.md` içindeki “Kopyala-yapıştır metinleri” bölümünden al.

---

## 4. Gizlilik politikası URL

- `docs/PRIVACY_POLICY.md` içeriğini bir web sayfasında yayınla (GitHub Pages, Notion, kendi siten vb.).
- App Store Connect → App Information → **Privacy Policy URL** alanına bu sayfanın URL’ini yaz.
- **App Privacy** bölümünde “Data Not Collected” seç (veri toplamıyorsun).

---

## 5. Ekran görüntüleri

- Simulator veya gerçek iPhone’da uygulamayı aç, güzel ekranları göster.
- **En az bir set zorunlu:** örn. iPhone 6.7" (1290 x 2796 px).  
- Xcode Simulator’da **Cmd+S** ile kaydedebilirsin.

---

## 6. IPA oluşturma ve yükleme

### Yöntem A: Flutter ile IPA (önerilen)

```bash
cd /Users/benahmetcelik/Desktop/projects/water_reminder
flutter build ipa
```

Çıkan IPA: `build/ios/ipa/water_reminder.ipa`  
Bunu **Transporter** uygulamasıyla (Mac App Store’dan indir) App Store Connect’e yükle.

### Yöntem B: Xcode ile

```bash
open ios/Runner.xcworkspace
```

Xcode’da: **Product → Scheme → Runner**, cihaz **Any iOS Device** → **Product → Archive** → **Distribute App** → **App Store Connect** → **Upload**.

---

## 7. İncelemeye gönderme

1. App Store Connect → Uygulaman → ilgili **sürüm** (örn. 1.0.0).
2. **Build** kısmından yüklediğin build’i seç.
3. **Export Compliance:** Sadece standart HTTPS kullanıyorsan **No**.
4. **Advertising Identifier:** Kullanmıyorsan **No**.
5. **Submit for Review**.

İnceleme genelde 24–48 saat sürer; onaydan sonra uygulama “Ready for Sale” olur.

---

## Özet kontrol

- [ ] Apple Developer üyeliği
- [ ] App Store Connect’te uygulama + Bundle ID `com.waterreminder.waterReminde`
- [ ] 1024x1024 ikon + `dart run flutter_launcher_icons`
- [ ] Gizlilik politikası URL’i
- [ ] Ekran görüntüleri (en az 6.7")
- [ ] Açıklama, anahtar kelimeler, kategori, yaş, fiyat
- [ ] `flutter build ipa` → Transporter ile yükleme
- [ ] Export Compliance / Advertising Identifier cevapları
- [ ] Submit for Review

Detaylı metinler ve kopyala-yapıştır içerikleri için: **APP_STORE_YAYINLAMA_ADIMLARI.md**
