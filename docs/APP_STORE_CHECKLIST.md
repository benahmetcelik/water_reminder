# App Store’a Yayınlama Kontrol Listesi

## Zorunlu (olmadan yayınlayamazsın)

### 1. Apple Developer Program
- **Ücret:** 99 USD/yıl
- **Kayıt:** https://developer.apple.com/programs/
- Ücretsiz Apple ID ile sadece kendi cihazında test edebilirsin; mağazaya yüklemek için ücretli program şart.

### 2. App Store Connect’te uygulama kaydı
- developer.apple.com → App Store Connect → “My Apps” → “+” → New App
- **Bundle ID:** Xcode’daki ile aynı olmalı (örn. `com.waterreminder.waterreminder`)
- Platform: iOS

### 3. Gerekli bilgiler ve varlıklar
- **Uygulama adı** (Su Hatırlatıcı)
- **Alt başlık** (kısa tanıtım)
- **Açıklama** (Türkçe / İngilizce)
- **Anahtar kelimeler**
- **Kategori** (örn. Sağlık ve Fitness veya Yaşam Tarzı)
- **Screenshots:** iPhone 6.7", 6.5", 5.5" (Simulator’dan veya cihazdan alınabilir)
- **Uygulama ikonu:** 1024x1024 (zaten var)
- **Yaş derecesi:** Anketi doldur (bu uygulama için muhtemelen 4+)

### 4. Gizlilik
- **Gizlilik politikası URL’si:** Apple genelde ister. Veri sadece cihazda tutulduğu için kısa bir metin yeterli; bir web sayfasında yayınlayıp URL’i girmen gerekir.
- **App Privacy (App Store Connect):** Veri toplama yok diye işaretleyebilirsin (veri sadece cihazda).

### 5. Teknik
- **Export Compliance:** Şifreleme sadece standart HTTPS ise “No” seçilebilir.
- **Signing:** Dağıtım için Distribution certificate + App Store provisioning profile (Xcode / App Store Connect üzerinden).

---

## Projede Dikkat Edilecekler

### UIScene uyarısı
- Flutter build sırasında “UIScene lifecycle will soon be required” uyarısı çıkıyor.
- İlerideki iOS sürümleri için Flutter’ın önerdiği UIScene geçişini yapmak iyi olur (Flutter güncellemeleriyle gelecektir).

### Veri ve izinler
- Veri yalnızca cihazda (Hive, SharedPreferences). Sunucuya veri gönderilmiyor.
- Bildirim izni kullanılıyor; kullanım, sistem izin metniyle uyumlu.

---

## Özet

| Engel / Gereksinim        | Durum                          |
|---------------------------|--------------------------------|
| Apple Developer (99 USD)  | Sen kayıt olacaksın            |
| Bundle ID / Signing       | Xcode’da Team seçince hallolur  |
| Gizlilik politikası URL   | Bir sayfa hazırlayıp URL ekle  |
| Ekran görüntüleri         | Simulator/cihazdan alacaksın   |
| UIScene                   | İleride Flutter ile güncellenir|

Bu uygulama özelinde teknik bir “yayınlanamaz” engeli yok; ücretli hesap, mağaza bilgileri ve gizlilik sayfası tamamlandığında App Store’a gönderebilirsin.
