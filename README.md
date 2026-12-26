# Vaktinde

Ezan vakitleri, kıble pusulası, zikirmatik ve dini araçlar içeren Flutter uygulaması (Android, Play Store: `com.mmdigital.vaktinde`).

- Vakitler cihazda, internetsiz hesaplanır (Diyanet yöntemi, `adhan_dart`).
- Zekât kurları sıfır API anahtarıyla `vaktinde-rates` statik JSON uç noktasından çekilir (7 gün çevrimdışı önbellek).
- Mimari ve klasör yapısı: [`CLAUDE.md`](CLAUDE.md) · Durum/yapılacaklar: [`docs/DURUM_ANALIZI.md`](docs/DURUM_ANALIZI.md)

## Geliştirme
```bash
flutter pub get
flutter run                     # debug: reklamlar otomatik Google test ID'si
TZ=Europe/Istanbul flutter test # tüm testler (vakit hesaplama dahil)
```

## Yayın (Play Store)
1. `pubspec.yaml` → `version` build numarasını artır (Play'deki son sürümden büyük olmalı).
2. `android/key.properties` + keystore yerelde olmalı (git'te yok).
3. Derle (ek `--dart-define` ya da API anahtarı gerekmez):
```bash
flutter build appbundle --release
```
