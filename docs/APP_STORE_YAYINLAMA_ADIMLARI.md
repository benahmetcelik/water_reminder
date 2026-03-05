# App Store’a Yayınlama – Adım Adım

Bu rehber, uygulamayı App Store’a sizin göndermeniz için hazırlanmıştır. Yayınlama işlemi Apple Developer hesabınızla yapılır.

---

## Ön koşul

- **Apple Developer Program** üyeliği (99 USD/yıl): https://developer.apple.com/programs/
- Mac’te **Xcode** (güncel sürüm) ve projede **Team** seçilmiş olmalı

---

## 1. App Store Connect’te uygulama oluştur

1. **https://appstoreconnect.apple.com** → Giriş yap
2. **My Apps** → sol üst **+** → **New App**
3. Doldur:
   - **Platforms:** iOS
   - **Name:** Su Hatırlatıcı 2026 - Yapay Zeka
   - **Primary Language:** Turkish (veya English)
   - **Bundle ID:** Listeden seç – Xcode’daki ile aynı olmalı: **`com.waterreminder.waterReminde`** (Developer hesabında bu ID’yi daha önce oluşturduysan seç; yoksa Xcode’da bu ID ile bir App ID oluşturulur)
   - **SKU:** Örn. `water-reminder-2026`
   - **User Access:** Full Access
4. **Create** ile kaydet

---

## 2. Uygulama bilgilerini doldur (App Information)

- **Category:** Health & Fitness veya Lifestyle
- **Content Rights:** Gerekirse işaretle
- **Age Rating:** Sorusunu yanıtla (bu uygulama için genelde 4+)

---

## 3. Fiyatlandırma ve satılabilirlik

- **Price:** Free (Ücretsiz)
- **Availability:** Tüm ülkeler veya seçtiğin ülkeler

---

## 4. Hazırlanacak varlıklar

### Ekran görüntüleri (zorunlu)

- **iPhone 6.7" (örn. iPhone 15 Pro Max):** 1290 x 2796 px
- **iPhone 6.5" (örn. iPhone 14 Plus):** 1284 x 2778 px  
- **iPhone 5.5":** 1242 x 2208 px  

Simulator’da uygulamayı çalıştırıp (Cmd+S) veya gerçek cihazdan ekran görüntüsü al. En az bir set (örn. 6.7") zorunlu.

### Uygulama ikonu

- **1024 x 1024 px** – Projede: `assets/icon/app_icon.png` (varsa kullan)

### Önizleme / tanıtım (isteğe bağlı)

- Video veya ek görseller ekleyebilirsin

---

## 5. Sürüm bilgisi (Version Information)

Her yeni sürüm için bir “sürüm” oluşturursun (örn. 1.0.0).

- **What’s New in This Version (Sürüm notları):** Aşağıdaki “Sürüm notları” bölümünden kopyala
- **Promotional Text (isteğe bağlı):** Kısa tanıtım
- **Description:** Aşağıdaki “Tam açıklama” metnini kopyala
- **Keywords:** su, su içme, hatırlatıcı, su takibi, sağlık, hydration, water reminder (virgülle, boşluksuz; 100 karakter sınırı)
- **Support URL:** Destek için bir web sayfası (örn. GitHub repo veya e-posta sayfası)
- **Marketing URL (isteğe bağlı):** Uygulama tanıtım sayfası

---

## 6. Gizlilik

- **Privacy Policy URL:** Zorunlu. Örnek: “Tüm veriler cihazında saklanır, sunucuya veri gönderilmez.” içeren bir sayfa açıp URL’i buraya yaz.
- **App Privacy:** App Store Connect’te “Data collection” bölümünde veri toplamadığını işaretle (Data Not Collected seçeneği).

---

## 7. Build (IPA) yükleme

### Seçenek A: Xcode ile

1. Projeyi Xcode’da aç:  
   `open ios/Runner.xcworkspace`
2. **Product → Scheme → Runner** ve cihaz olarak **Any iOS Device**
3. **Product → Archive**
4. Archive tamamlanınca **Distribute App** → **App Store Connect** → **Upload**
5. Sıradaki adımları onayla; yükleme bitince App Store Connect’te birkaç dakika içinde build görünür.

### Seçenek B: Komut satırı (Flutter)

```bash
cd /Users/benahmetcelik/Desktop/projects/water_reminder
flutter build ipa
```

Çıkan IPA’yı **Transporter** uygulamasıyla (Mac App Store’dan indir) App Store Connect’e yükleyebilirsin.

---

## 8. İncelemeye gönderme

1. App Store Connect → Uygulaman → Sürüm sayfası
2. **Build** bölümünden yüklediğin build’i seç
3. **Export Compliance:** Şifreleme sadece standart (HTTPS) ise “No” seç
4. **Advertising Identifier:** Bu uygulama kullanmıyorsa “No”
5. Tüm zorunlu alanlar doluysa **Add for Review** / **Submit for Review**

Apple incelemesi genelde 24–48 saat sürer; onay sonrası “Ready for Sale” olur ve uygulama yayına girer.

---

## Kopyala-yapıştır metinleri

### Kısa açıklama / Alt başlık (Subtitle, ~30 karakter)

**Türkçe:**  
`Günlük su hedefi ve hatırlatmalar`

**İngilizce:**  
`Daily water goal & reminders`

---

### Tam açıklama (Description)

**Türkçe:** Aşağıdaki “Tam açıklama TR” kutusunu kullan.

**İngilizce:** Aşağıdaki “Tam açıklama EN” kutusunu kullan.

---

### Sürüm notları (What’s New) – 1.0.0

**Türkçe:**
```
İlk sürüm. Günlük su hedefi, susamış karakter, vücut kazanımları (9 aşama), zincir serileri (5/7/15/30 gün) ve hatırlatma bildirimleri. Türkçe ve İngilizce, açık/koyu tema.
```

**İngilizce:**
```
First release. Daily water goal, thirsty character, body gains (9 milestones), chain series (5/7/15/30 days), and reminder notifications. Turkish & English, light/dark theme.
```

---

## Tam açıklama TR (kopyala-yapıştır)

```
Su Hatırlatıcı 2026 – Yapay Zeka ile günlük su içme alışkanlığını kazan. Su hatırlatıcı ve su takibi tek uygulamada: hedef belirle, susamış karakterle birlikte su iç, kazanımları aç, zinciri kırma.

ÖZELLİKLER

• Günlük su hedefi – Günlük hedefini (ml) ve bardak başına miktarı kendin ayarla.

• Susamış karakter – Su seviyene göre değişen animasyonlu arkadaşın. Su içtikçe camı dolan karakter motivasyonunu artırır.

• Vücut kazanımları – Her bardak için vücuttaki faydalar: 250 ml’den 2500 ml’ye 9 kazanım (ağız-boğaz nemi, kan dolaşımı, enerji, cilt, konsantrasyon, toksin atılımı, eklem ve kaslar, hedefe yaklaşma, hedef aşımı).

• Zincir serileri – 5, 7, 15 ve 30 günlük serileri tamamla. Ardışık günlerde hedefe ulaş, zinciri kırma.

• Hatırlatma bildirimleri – Gün içinde seni su içmeye davet eden bildirimler.

• Gizlilik – Tüm veriler cihazında. Sunucuya veri gönderilmez.

• Türkçe ve İngilizce, açık ve koyu tema.

Su içme alışkanlığı için Su Hatırlatıcı 2026 – Yapay Zeka. Ücretsiz indir.
```

---

## Tam açıklama EN (kopyala-yapıştır)

```
Build a daily water drinking habit with Su Hatırlatıcı 2026 – AI. Water reminder and hydration tracker in one app: set your goal, drink with your thirsty character, unlock body gains, and don’t break the chain.

FEATURES

• Daily water goal – Set your daily target (ml) and amount per glass.

• Thirsty character – An animated friend that changes with your water level. As you drink, the character’s glass fills and keeps you motivated.

• Body gains – Benefits for every amount you drink: 9 milestones from 250 ml to 2500 ml (mouth & throat, circulation, energy, skin, focus, detox, joints & muscles, goal near, goal exceeded).

• Chain series – Complete 5, 7, 15 and 30-day series. Hit your goal on consecutive days and keep the streak.

• Reminder notifications – Notifications that invite you to drink throughout the day.

• Privacy – All data stays on your device. Nothing is sent to servers.

• Turkish & English, light & dark theme.

Su Hatırlatıcı 2026 – AI for your water drinking habit. Download free.
```

---

## Özet kontrol listesi

- [ ] Apple Developer Program üyeliği
- [ ] App Store Connect’te uygulama oluşturuldu
- [ ] Bundle ID eşleşiyor
- [ ] Kategori ve yaş derecesi seçildi
- [ ] Fiyat: Ücretsiz
- [ ] Ekran görüntüleri yüklendi (en az 6.7")
- [ ] 1024x1024 ikon
- [ ] Açıklama ve anahtar kelimeler
- [ ] Gizlilik politikası URL
- [ ] App Privacy (veri toplama yok)
- [ ] Build (IPA) yüklendi
- [ ] Export Compliance / reklam tanıtıcı cevaplandı
- [ ] Submit for Review tıklandı

Bu adımları tamamladığında uygulama incelemeye gider; onaydan sonra App Store’da yayında olur.
