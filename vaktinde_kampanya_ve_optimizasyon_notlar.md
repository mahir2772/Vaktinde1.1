# Vaktinde — Regaib 2026 Kampanya ve Optimizasyon Notları

## 1. Kampanya Özeti ve Takvim
* **Kampanya Adı:** Vaktinde - Regaib 2026 (Google Ads Uygulama Kampanyası)
* **Başlangıç Tarihi:** 8 Aralık 2026
* **Günlük Bütçe:** ₺250,00 / gün
* **Hedef Yükleme Maliyeti (Target CPA):** ₺5,00
* **Kritik Kontrol Tarihleri:**
  * **9 Aralık 2026 (19:00):** İlk 24 saatlik Google Ads kontrolü ("Tüm zamanlar" filtresiyle).
  * **11 Aralık 2026 (Gece):** Kampanya bitişi.
  * **12–13 Aralık 2026:** Play Console ve AdMob verileri oturduktan sonra öncesi/sonrası kıyaslaması ve aşağıdaki teknik kontrollerin yapılması.

---

## 2. Başlangıç (Öncesi) Verileri — 8 Aralık 2026
Kampanya etkisini net ölçmek için kaydedilen temel metrikler:

| Platform | Kapsam | Başlangıç Değerleri |
| :--- | :--- | :--- |
| **Firebase Analytics** | Aktif Kullanıcı | 30 gün: **86** • 7 gün: **44** • 1 gün: **16** |
| **Google Play Console** | Son 28 Gün | Cihaz edinme: **46** (+%7) • İlk açılış: **18** (+%6) • Aylık etkin cihaz: **50** (+%22) • Puan: **5,00 ★** |
| **AdMob** | Kazanç Özeti | Bugün: **₺0,08** • Dün: **₺0,12** • Bu ay: **₺1,82** • Geçen ay: **₺11,03** |
| **AdMob** | Son 7 Gün | Kazanç: **₺1,74** • İstek: **809** • Gösterim: **242** • Eşleşme: **%83,68** • eBGBM: **₺7,18** |

---

## 3. İlk Ara Gözlem — 9 Aralık 2026 (Sabah 08:00)
* **Google Ads (8–9 Aralık):** **75 yükleme**, **₺329** toplam maliyet (**₺4,39 / yükleme**), 6,6 B gösterim, 253 tıklama, **%3,83 TO**, ₺1,30 Ort. TBM, ~%29,6 dönüşüm oranı.
* **AdMob (Kazanç):** Dün: **₺5,92**, Bugün (08:07): **₺2,91**, Bu ay: **₺10,56**.
* **AdMob Ağı Raporu (2–8 Aralık):** 1.711 istek, 1.147 eşleşen istek (**%67,04** eşleşme), 450 gösterim (**%39,23** gösterim oranı), 5 tıklama (**%1,11 TO — tamamen güvenli**), eBGBM **₺16,54**.

---

## 4. Kampanya Sonrası Teknik Kontrol Listesi (12–13 Aralık)

### [ ] 1. Firebase Tanıtım Turu Hunisi (`tur_basladi` vs `tur_bitti`)
* **Gözlem:** İlk anlık (Realtime) verilerde kullanıcılar `sehir_secildi` (11), `bildirim_izni` (5), `konum_izni` (5) ve `test_ezani` (5) adımlarını kullanmasına rağmen `tur_basladi` (7) ile `tur_bitti` (2) arasında belirgin fark görüldü.
* **Yapılacaklar:**
  * Birkaç günlük genel Firebase Events raporunda bu farkın kapanıp kapanmadığına bakılacak.
  * Fark açık kalmaya devam ederse, tanıtım turundaki **"Atla"** butonunun `tur_bitti` event'ini tetikleyip tetiklemediği ve kullanıcıların son adımda takılıp çıkmadığı kodda kontrol edilecek.

### [ ] 2. AdMob Gösterim Oranı (%39,23) ve Reklam Yükleme Zamanlaması
* **Gözlem:** 2–8 Aralık AdMob Ağı raporunda eşleşen **1.147** isteğin yalnızca **450**'si ekranda gösterilmiş (%39,23 gösterim oranı). Yüklenen her 10 reklamdan yaklaşık 6'sı gösterilmeden boşa gidiyor; bu durum eşleşme oranını (%67,04) da baskılayabiliyor.
* **Yapılacaklar:**
  * Geçiş reklamlarının (interstitial) kullanıcının hiç ulaşmadığı ekranlar için önceden gereksiz yere yüklenip yüklenmediği incelenecek.
  * Sayfa/sekme geçişlerinde banner reklamlarının fazladan istek atıp atmadığı kontrol edilip gereksiz istekler temizlenecek.

### [ ] 3. Öncesi / Sonrası Kıyaslama
* 12–13 Aralık'ta **Firebase Analytics**, **Google Play Console (Son 28 gün)** ve **AdMob** ekranlarından yeni veriler alınıp 2. bölümdeki başlangıç tablosuyla karşılaştırılacak.

---

## 5. Uzun Vadeli Strateji Notu
* **iOS Geliştirme:** Android tarafı düzenli ve yeterli gelir seviyesine ulaşana kadar ertelendi (Mac/iPhone maliyeti ve yüksek efor nedeniyle).