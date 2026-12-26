# Vaktinde — Proje Haritası

Flutter ezan vakti uygulaması (Play Store: `com.mmdigital.vaktinde`). Bu dosya mimarinin tek kaynağıdır; projeyi baştan taramak yerine buraya bakın. Güncel durum ve yapılacaklar listesi: `docs/DURUM_ANALIZI.md`.

## Teknoloji
- Flutter (Dart SDK >=3.10), state: `provider` (ChangeNotifier), mimari: feature-based MVVM (gevşek).
- Dil: tr/en/de/fr/ar — `lib/l10n/*.arb` → `flutter gen-l10n` (`generate: true`), çıktı `lib/l10n/app_localizations*.dart` (elle düzenleme yok).
- Android-only fiilen (`AdHelper` iOS'ta `UnsupportedError` atar). iOS/macOS klasörleri şablon.
- Firebase (core + analytics + crashlytics), AdMob (`google_mobile_ads`), home_widget, flutter_local_notifications, adhan_dart, workmanager (arka plan yenileme). Ön plan servisi YOK (1.4.0; kalıcı bildirim native NotificationUpdater).
- Fontlar: pubspec `fonts:` ile gömülü — `Poppins` (400-700, `assets/google_fonts/`, italik yok; ExtraBold/Black boyut için çıkarıldı) ve Arapça metin için `Amiri` (`assets/fonts/amiri/`); OFL lisansları main.dart'ta LicenseRegistry'ye kayıtlı. Tema `google_fonts` kullanmaz.

## Arayüz (lib/core/ui) — her ekran buradan beslenir
- Tek import: `package:ezan_saati/core/ui/ui.dart`.
- `app_tokens.dart`: `AppSpacing` (xs4 sm8 md12 lg16 xl24 xxl32), `AppRadius` (sm8 md12 lg16 xl24), `AppSizes` (dokunma 48, satır 56, buton 52), `AppColors` (palet; ekranlarda doğrudan değil tema üzerinden).
- `app_theme.dart`: `AppTheme.light()/dark({hasBackgroundImage})` — `ColorScheme.fromSeed(#00796B)` + copyWith (mor M3 yedeği yok), Poppins tip ölçeği (en küçük 13sp, yedek `sans-serif` = sistem fontu, Arapça arayüz metni buna düşer), tek AppBar stili (açıkta teal, koyuda #161D1C), opak kartlar (r16, açıkta 1px çerçeve), NavigationBar, Switch, FilledButton (52dp), input, yüzen SnackBar. TabBar teması AppBar.bottom içindir. Arka plan resmi seçiliyse Scaffold şeffaf, resim `MaterialApp.builder`'da.
- `prayer_colors.dart`: `PrayerColors.of(context)` tema uzantısı — hero yazı/karartma, sıradaki/şu anki/geçmiş vakit, Güneş, uyarı (kerahat), başarı.
- Bileşenler: `AppScaffold` (AppBar + altta banner), `AppCard`, `SectionHeader` (arka plan resminde koyu kapsül + beyaz yazı; `onImage` ile zorlanabilir), `AppListTile`/`AppListSection`, `PrayerTimeRow` (+`PrayerRowState`), `EmptyState`/`ErrorState`/`LoadingState`, `InfoBanner` (+`InfoTone`), `StatTile`, `ToolTile`, `CounterStepper`, `showConfirmDialog`, `TabularText` (Poppins'te tnum yok → sayaçlar bununla), `app_format.dart` (`formatPrayerTime`: en/ar 12 saat sıfırsız, diğerleri 24 saat; `formatClockTime`; `formatCountdown`).
- Erişilebilirlik: sayaçlar TalkBack'te dakikalık tek etiket (`formatSpokenDuration`, saniyelik rakamlar gizli), kıblede
  `spokenTurnDegrees` (5°) ve sadece hizalanınca canlı bölge; takip hücreleri "Gün, Vakit: durum" düğmesi; ikon düğmelerinde
  tooltip. Test: test/accessibility_test.dart; ekran görüntülerinde `<dil>_200_*` (%200 yazı; Dualar/sureler setUpAll'da yüklenir).
- Kurallar: sabit renk/boyut yazma (token + `Theme.of(context)`), yazı ≥13sp, fotoğraf üstünde opak kart/karartma, RTL için `EdgeInsetsDirectional`, %130 yazıda taşma yok. Uçtan uca: alt sayfa içeriği alt boşluğa `MediaQuery.paddingOf(context).bottom` ekler (`useSafeArea` sadece üstü korur); sistem çubuğu stili `AppTheme.lightBars` (renksiz; `SystemUiOverlayStyle.light/.dark` gezinme çubuğunu siyaha boyar). Test: `test/core_ui_test.dart`.

## Giriş akışı
`lib/main.dart` → Firebase init + Crashlytics hata yakalayıcıları → `InstallGuard.run` (3 sn) → `AdHelper.loadInterstitialAd` (rıza gelince yükler) → `BackgroundManager.initializeService` → Workmanager periyodik görev (6 sa, `keep`; `callbackDispatcher` → `PrayerRefreshService.runHeadless`) → `MultiProvider` (HomeViewModel, LanguageProvider, ThemeProvider, ZikirViewModel) → `runApp` → `AdConsent.gatherAndStartAds()` (beklemez) → dil seçilmemişse `OnboardingLanguageView` → `MainWrapper`, yoksa `ShowCaseWidget(MainWrapper)` (tur bitince bildirim + konum izni).
- Reklam rızası: `common/ad_consent.dart` — AdMob UMP (`requestConsentInfoUpdate` 10 sn zaman aşımı → `loadAndShowConsentFormIfRequired`), `canRequestAds()` true ise önce `updateRequestConfiguration(maxAdContentRating: PG)` (aile dostu; hata olursa yine başlar), sonra `MobileAds.initialize` (10 sn) ve `AdConsent.canRequestAds` (ValueNotifier) true; banner'lar/interstitial bunu bekler (`whenAdsStarted`; rıza geri çekilirse yeniden verilene kadar bekler). `getPrivacyOptionsRequirementStatus` → `AdConsent.privacyOptionsRequired`; gerekliyse Ayarlar > Destek'te "Reklam gizlilik ayarları" satırı (`AdConsent.showPrivacyOptions` → `ConsentForm.showPrivacyOptionsForm`). Hata/ağ yokluğu açılışı bekletmez, çökertmez.
- Güncelleme: tek akış, Play esnek güncelleme (`_checkForUpdate`): iner, "Yeniden başlat" SnackBar'ı (`scaffoldMessengerKey`) ile kullanıcı onaylayınca `completeFlexibleUpdate`. UpgradeAlert yok.
- Kurulum denetimi (`onboarding/install_guard.dart`): Android yedeği / cihazdan cihaza aktarım prefs'i yeni kuruluma taşır. 'install_marker' ≠ `PackageInfo.installTime` (firstInstallTime) → `InstallGuard.deviceKeys` silinir ('permissions_primed', 'battery_optimization_asked', 'alarms_scheduled_date', 'qibla_calibration_dialog_seen', 'exact_alarms_allowed', 'alarm_plan_meta', 'schedule_mode_v2', 'notifications_enabled', 'last_headless_run'; yeni cihaza özgü bayrak buraya ve test/install_guard_test.dart fikstürüne eklenir). İşaretsiz eski veri: kurulum bu cihazda güncellenmişse sessizce işaretlenir, hiç güncellenmemişse (yedek) silinir.
- Analytics: tek kapı `common/app_analytics.dart` (`AppAnalytics.logEvent`; sadece `allowedParameters` = {'tip','sonuc'}, konum/vakit gönderilmez). `FirebaseAnalytics` başka yerde kullanılmaz (testli). İlk açılış hunisi: dil_secildi, tur_basladi, tur_bitti, bildirim_izni / konum_izni {sonuc: verildi|reddedildi} (kurulum başına bir kez), test_ezani {sonuc: istendi|istenmedi}.
  Debug derlemesi Analytics'e veri göndermez (android/app/src/debug/AndroidManifest.xml firebase_analytics_collection_enabled=false).
  Manifest Consent Mode varsayılanı: google_analytics_default_allow_* = false (UMP sonucuna kadar kapalı; GDPR dışında AdConsent açar).
  AB rızası (Consent Mode v2): `AnalyticsConsent.fromTcf` + `AppAnalytics.applyConsent`; TCF değerleri 'vaktinde/device' `tcfConsent`
  (UMP'nin IABTCF_*); amaç 1 → analytics/ad storage, 1+3+4 → ad user data/personalization, gdprApplies 0 → hepsi açık. AdConsent
  açılışta (AB'de önce ret), form sonrası ve "Reklam gizlilik ayarları" sonrası yeniden uygular.

`MainWrapper` (alt menü + ana banner + showcase turu; `app_showcase.dart`: tur anahtarları + `AppShowcase`): 5 sekme `MainTab` (`main_tabs.dart`; sekme içinden geçiş `MainTabRequests.show`, çerçeve yoksa false) — HomeView,
QuranView(asTab: true; kendi banner/geri düğmesi yok), QiblaView, ZikirView, ToolsView ("Araçlar"; Kur'an satırı yok). Turda Kur'an adımı var. Sekmeler IndexedStack'te ilk ziyarette kurulur (kıble pusulası/konum açılışta başlamaz). Sekme geçişinde reklam yok. Geçiş reklamı sadece kullanıcının açtığı ekrana geçişte: Araçlar'daki araçlar, ana ekranda "Bugün için" Cuma mesajları/dini günler ve "Bugün" takip satırı. Kur'an (Hatim dahil), Kıble, Zikir, Dualar/Tesbihat, Namaz Hocası, Ayarlar, Bildirim Kontrolü, Yakındaki Camiler reklamsız. Sıklık `AdHelper.canShowInterstitial`: 4 dk soğuma + günde en çok 8 (zekat dahil ortak; 'interstitial_log' ile süreç kapansa da korunur). `HomeViewModel.initializeApp` sadece buradan, tek sefer (`_initRun`). Alt menü etiketleri kısa (`navZikir`) ve tek satır (tema: `overflow: ellipsis`).
Açılış sırası (`_runStartupFlow`, yükleme bitince bir kez; pencereler üst üste binmez): tur hiç görülmediyse (`tourSeenKey` = 'is_first_launch_showcase_v3', tur BAŞLARKEN yazılır) → ekranda olan hedeflerle tur (`ShowcaseView.get().isTargetRendered`; eksik hedef 5.x'te turu bitirir), izinler turun `onFinish`'inde. Aksi halde → `primePermissionsIfNeeded` ('permissions_primed' yoksa: izinler zaten verilmişse sadece işaretlenir, değilse açıklama + bildirim + konum; tur yarıda kalsa bile Android 13+ bildirim izni sonraki açılışta istenir; elle seçilen şehir GPS ile ezilmez) → `requestBatteryOptimizationOnce`. Sonra bu sürüme güncelleyene bir kez "Yenilikler" (app_guide/whats_new.dart, 'whats_new_seen' = WhatsNew.version; yeni kurulumda tur görülür, liste görüldü sayılır; yeni sürümde liste + version değişir). Akış bitince (tur yolunda da) `StreakReviewPrompt.start()`: `PrayerTrackerService.changes` ile seri 7+'ya çıkınca bir kez `InAppReview.requestReview` ('review_requested'; isAvailable, ön plan, izin/rıza/tur penceresi yokken). SettingsView araçlar ekranındaki karttan açılır ("Bize Puan Ver" = openStoreListing).
`ToolsView` (gruplu kutucuk ızgarası: Namaz / Bilgi / Hesap + en altta Ayarlar satırı; üst çubukta Ayarlar dişlisi; core/ui `ToolTile`: ortalı başlık, açıklama `hint` = ekran okuyucu ipucu; sütun sayısı en uzun başlık kelimesi bölünmeden, en çok 3; `_ToolGrid` satırları eşit yükseklik) → Imsakiye, PrayerTracker (Takip | Kaza; ayrı Kaza aracı yok), Dualar, Namaz Hocası, Yakındaki Camiler (`tools/nearby_mosques.dart`: `geo:lat,lng?q=<nearbyMosquesQuery>`, olmazsa Google Haritalar web araması; uygulamadan çıkar, reklam yok), ReligiousDays, EsmaulHusna, Kıssalar (reklamlı), FridayMessages, Zakat, Fitre.
Bildirimden yönlendirme (`core/notification_routes.dart`): 'open|<hedef>' gövde yükünde ya da showsUserInterface düğmesinin kimliğinde (prayed|/stop_ezan|/"Kıldım" değil); NotificationService.init `onDidReceiveNotificationResponse: NotificationRoutes.handle` + uygulamayı açan bildirim süreç başına bir kez (getNotificationAppLaunchDetails) → `NotificationRoutes.pending`; MainWrapper `_openNotificationRoute` açılış akışından sonra, tur/izin/rıza kapalıyken (1 sn'de yeniden dener) switch ile açar: friday → FridayMessagesView, surah:<n> → `openSurahReader` (common/open_surah.dart, trackLastRead: false; Namaz Hocası da), hatim → `openHatimReading`, tracker → PrayerTrackerView (haftalık özet). Geçiş reklamı yok. Yeni hedef = bir case.

## Klasörler
```
lib/
  data/
    models/   prayer_times_model (6 vakit, String "HH:mm", TARİHSİZ), hadith_model
    services/
      prayer_time_service   calculate(lat,lng,{date,offsets}): adhan_dart ile cihazda hesaplama (Diyanet/turkiye yöntemi, internetsiz).
                            forDate(date): kayıtlı koordinat + ince ayar (offsets) ile; vakit hesaplayan her yer bunu/offsets'i kullanır
                            getPrayerTimes(city): yedek Aladhan API (timingsByCity, 10 sn timeout)
      storage_service       SharedPreferences sarmalayıcı (konum adı + koordinat 'saved_lat/lng', günlük cache 'cached_prayer_times'+'cached_prayer_date', ayarlar, kaza, hadis)
      location_service      geolocator + geocoding → {city: administrativeArea, district: subAdministrativeArea|locality}; getCoordinatesFromAddress(il, ilçe)
      location_catalog      internetsiz şehir listesi: assets/data/locations.json (~90 KB) — Türkiye 81 il + 922 ilçe ("Merkez" ilçeler
                            = il satırı "İl merkezi"), Avrupa 10 ülke ~726 şehir (≥50 bin + başkent/bölge merkezi), KKTC 6; koordinatlar
                            GeoNames (CC BY 4.0) + dr5hn CSC (ODbL) → atıf assets/data/locations_LICENSE.txt (main.dart LicenseRegistry).
                            Arama: QuranService normalizasyonu (aksan/büyük-küçük; å ø æ œ), büyük şehirlerde çok dilli takma ad
                            (Münih, Londra, كولونيا). Ülke → IANA dilimi: telefonun farkından farklıysa saat dilimi uyarısı.
                            location_search_dialog: açılışta liste (Türkiye → il → ilçe, Avrupa/KKTC → ülke → şehir; geri tuşu bir üst
                            seviye), arama önce gömülü liste, sonra "İnternette ara" (bulunamazsa çevrimiçi kendiliğinden);
                            kayıt changeCityAndDistrict + koordinat ("İlçe, İl" / il adı / şehir adı)
      notification_service  flutter_local_notifications, tz; ezan/hatırlatma alarmları (namaz ID 0-71 = vaktin tarihine bağlı
                            PrayerRefreshService.alarmId: epochDay%6 × 12 + vakit×2 (+1 hatırlatma), vakit çıkış 100-124, günlük içerik 1000/1900, hatim hatırlatması 1100-1106, test ezanı 1999, dini gün 2000-2399, Cuma 2400-2403, haftalık özet 2500, kalıcı 888).
                            Her initialize'a onDidReceiveBackgroundNotificationResponse: onNotificationActionBackground verilir ("Kıldım", "Durdur")
                            "Durdur" (stopAction) sadece sesli ezanda (Güneş, sahur/iftar, alarm kanalı, test ezanı dahil): cancelNotification ile
                            ses anında kesilir; başlık+metin eylem kimliğinde JSON ('stop_ezan|[..]'), arka planda showSilentCopy aynı ID/metin/
                            yükü sessiz kanalda (channel_silent_prayer, silent) yeniden gösterir, "Kıldım" korunur. Eylemler fingerprint'e girmez
                            Kip: scheduleModeFor(NotificationKind, exactAllowed:, notificationsEnabled:). alarmClock (durum çubuğunda alarm
                            simgesi + kilit ekranında "sonraki alarm") SADECE kullanıcının açtığı ezan (prayer) için, tam zamanlı izin ve bildirimler
                            açık/bilinmiyorken; hatırlatma (tek ID) ve vakit çıkış (100-124) exactAllowWhileIdle (simgesiz); günün ayeti/hadisi
                            (1000/1900) ve dini gün (religiousDay, 2000-2399) her zaman inexactAllowWhileIdle. İzin false → hepsi inexactAllowWhileIdle (çalar ama Android 12/12L'de
                            pencere 1 saate kadar + Doze'da 9 dk kota: ~1 saat gecikebilir, imsak/sahur dahil; uyarı alarmHealthExactOff); tam
                            zamanlı kip 'exact_alarms_not_permitted' ile reddedilirse aynı bildirim gecikmeli kurulur. Son durumlar
                            'exact_alarms_allowed', 'notifications_enabled' (refreshNotificationsEnabled, her kurulum turundan önce).
                            Gecikmeli kipte (buildAlarmPlan/buildEndReminderPlan exact:false) göreli metin yok: hatırlatma "X dk kaldı" yerine
                            vaktin saati, vakit çıkışı "çıkmasına X dk" yerine çıkış saati (nötr başlık), Ramazan imsakı "sahur HH:mm itibarıyla
                            sona erdi" — geç gelse de yanıltmaz (atlamak yerine; sahur hatırlatması kaybolmasın)
                            "Sessiz modda da çal" ('ezan_alarm_stream', varsayılan kapalı): sesli ezan 'alarm_channel_<ses>' kanalında
                            (AudioAttributesUsage.alarm; kanal sesi sonradan değişmediği için ayrı kanal); hatırlatma/yazılı bildirim değişmez.
                            Ses türü sadece kanalla verilir → Android 8+ (API 26); 7.x'te anahtar gizli (alarmStreamSupported: MainActivity
                            'vaktinde/device' kanalı 'sdkInt'; okunamazsa gösterilir)
      prayer_tracker        saf: namaz takibi (tarih→5 vakit bit maskesi, seri, oran, kaza adayları), aksiyon yükü "prayed|yyyy-MM-dd|Öğle",
                            vakit çıkış ID'si (hatırlatma günü epochDay%5 → ID 100-124, günden bağımsız sabit)
      prayer_tracker_service kayıt + kaza ekleme (SerialQueue ile sıralı), "Kıldım" arka plan işleyicisi (ayrı isolate; prefs.reload şart),
                            kılınan vaktin hatırlatmasını iptal eder; kazaya eklenmiş vakit işaretlenmez (takipte hücreye dokununca
                            removeFromKaza: kılındı + kaza sayacı −1, sayaç >0 ise onay; Kaza Takibi sayacı geçmiş işareti
                            değiştirmez, yoksa aynı vakit yeniden kazaya eklenirdi). Ekranlar 30 sn'de bir kaydı yeniden okur.
                            Özel gün (hayız/nifas): 'tracker_excused' (tarih kümesi; loadExcused/setExcused; saf isExcused/withExcused/
                            pruneExcused) → streak/completionRate/kazaCandidates `excused:` ile o günü atlar; işaretlenince o günün
                            kazaya eklenmiş namazları çıkarılır (sayaç −, onaylı). Gün adına/“Bugün” başlığına uzun basınca; oruç kazası
                            etkilenmez (kaza orucu gerekir). BUGÜN işaretlenince dönem açılır ('tracker_excused_open' = başlangıç): sonraki
                            günler kendiliğinden özel gün, en fazla 10 gün (saf excusedThrough/completeExcused/withExcusedPeriod; loadExcused
                            bugüne kadar tamamlar); bugüne yine uzun bas = bitir; geçmiş gün tek gün. excusedChanges → HomeViewModel yeniden kurar.
                            'excused_silent_ezan' (varsayılan açık, Ayarlar): özel günlerde (dönemin gelecek günleri dahil) vakit bildirimleri
                            sessiz kanalda yüksüz (Kıldım/Durdur yok, alarm_plan_meta'ya girmez), hatırlatma ve vakit çıkış kurulmaz.
                            addToKazaCounters: "Kaza hesapla" (missed_prayers/kaza_estimate.dart KazaEstimate: yıl×365+ay×30, özel gün düşümü
                            sadece namazdan, ay/özel gün elle de girilebilir; oruç gün gün fastDays + "+1 Ramazan (+30 gün)" kısayolu) sayaçlara ekler
      background_manager    Kalıcı bildirim (888) — ön plan servisi YOK (1.4.0): sadece native NotificationUpdater çizer (vakitte
                            alarmla kendini yeniler; BOOT_COMPLETED ve MY_PACKAGE_REPLACED + 60 sn sonra ikinci çizim). Çizemezse
                            sadece bildirim düşer, uygulama kapanmaz. initializeService eski 'bg_display'i siler.
                            İSTEĞE BAĞLI: 'persistent_notification_enabled' (Ayarlar "Kalıcı Bildirim"; yeni kurulumda kapalı, eski kullanıcıda
                            açık — StorageService.ensurePersistentNotification, dil/konum/cache işaretlerine bakar, bir kez yazar; yedekte).
                            BackgroundManager.apply (SerialQueue): HomeWidget 'persistent_notification' bayrağı → kanal
                            (vaktinde_sticky_channel) → NotificationUpdater güncellemesi (açıkken çizer, kapalıyken 888 + yenileme alarmını
                            kaldırır). Kotlin: bayrak false → NotificationUpdater 888 çizmez, WidgetRefresher/heal geri getirmez; bayrak yoksa
                            açık sayılır (güncelleyip açmamış eski kullanıcı)
      prayer_refresh_service BuildContext'siz ortak mantık: widget/kalıcı bildirim verisi, 5 günlük alarm planı (buildAlarmPlan),
                            günlük ayet/hadis bildirimi, hicri tarih (de/fr → en). runHeadless(): WorkManager görevi — bugünün
                            vakitleri → cache + widget; alarmlar günde bir ('alarms_scheduled_date', en az biri kurulunca), toplu iptal yok.
                            buildEndReminderPlan/syncEndReminders: "vakit çıkmadan hatırlat" (ayar: end_reminder_*). Alarm işleri SerialQueue ile sıralı.
                            Ramazan günlerinde (gün gün, loadRamadanCalendar; olmazsa hijriOnly) imsak/akşam ezanı sahur/iftar metniyle
                            Kurulum hatası yutulmaz: alarm başına yakalanır, diğerleri kurulur, tur sonunda tek Crashlytics kaydı; bekleyenler
                            okunamazsa da kurulur (gün kaydedilmez). Tam zamanlı ya da bildirim izni değişince ve kip geçişi
                            ('schedule_mode_v2': 1.1.0 her şeyi alarmClock kurdu) bitene kadar runHeadless aynı gün de yeniden kurar;
                            geçişte bekleyen 1000/1900 aynı metinle yeniden yazılır (pendingTexts). Günün ayeti/hadisi ayarı
                            'daily_content_enabled' (varsayılan açık; kapalıyken kurulmaz, bekleyen iptal; _dailyQueue ile sıralı).
                            İçerik çalacağı günün içeriği (dailyContentDay: saati geçtiyse yarın); bugün çalacaksa ana ekrandakiyle aynı;
                            başlıklar l10n (dailyAyahTitle / hadithTitle)
                            Dini gün/kandil: buildReligiousDayPlan + syncReligiousDays (_religiousQueue, her rescheduleAlarms
                            turunda; sonucu 'alarms_scheduled_date' koşulunda). Kaynak DiniGunlerService.loadBildirimGunleri
                            (sadece json; 2028 sonrası json uzatılmalı). O gün 10:00, Ramazan başlangıcı bir gün önce, aynı
                            gün tek bildirim (Üç Aylar + Regaib ortak metin), bayramda arefe + 1. gün; 60 gün ileri; ID
                            religiousDayId = 2000 + epochDay%400; ayar 'religious_days_enabled' (varsayılan açık).
                            Cuma: buildFridayPlan + syncFridayNotifications (_religiousQueue; rescheduleAlarms/runHeadless turunda,
                            'alarms_scheduled_date' koşulunda; dini gün anahtarı da eşitler). Her Cuma 09:00, bugünden itibaren 4
                            hafta, ID 2400-2403 = 2400 + (epochDay ~/ 7) % 4; religious_days_channel, NotificationKind.religiousDay
                            (hep gecikmeli); başlık fridayGreeting, gövde yükü open|friday, "Kehf Suresi" düğmesi open|surah:18.
                            Dini gün bildirimi olan Cuma atlanır (o gün bekleyen Cuma da iptal; günde tek bildirim); ayar
                            'friday_notif_enabled' (varsayılan açık, yedekte; FridayNotificationSetting, Bildirim Ayarları'nda).
                            Haftalık namaz özeti: showWeeklySummaryIfDue (ID 2500, hemen gösterilir; weekly_summary_channel, yük
                            open|tracker): Pzt–Salı 09:00–21:00 arasında ilk koşuda (runHeadless + uygulama açılışı/resume) geçen
                            haftanın (Pzt–Paz) PrayerTracker.weekSummary'si (takip başlangıcı ve özel günler hariç; hiç işaret yoksa
                            yok), haftada bir ('weekly_summary_shown' = o haftanın Pazartesisi); kayıtları sadece okur. Ayar
                            'weekly_summary_enabled' (varsayılan açık, yedekte, Bildirim Ayarları). Metin weeklySummaryBody/Full
                            localizationsFor(dil): kayıtlı dilin metinleri, desteklenmiyorsa Türkçe (hatim de kullanır)
                            Test ezanı: scheduleTestEzan (ID 1999, ilk açık vaktin sesi/kanalı; temizlik dokunmaz).
                            nextScheduledEzan (bekleyen çift ID 0-71). 'last_headless_run': runHeadless başarı zamanı.
                            Geç ezan: vakti son 90 dk'da (lateWindow) girmiş, açık farz ezanı aynı "Kıldım" yüküyle hâlâ bekliyorsa
                            (gecikmeli kip, henüz çalmadı) ve kurulduğu saat + ayarlar bugünkü hesapla aynıysa yeniden kurulumda iptal
                            edilmez (recentlyDueEzans). Kayıt: 'alarm_plan_meta' (ID → alarmFingerprint: saat, başlık, ses, kanal, alarm
                            akışı, yük; gövde yok, kip sadece metni değiştirir) her kurulumda yazılır; ince ayar/konum/ses/dil değiştiyse
                            ya da kayıt yoksa (güncelleme, yedekten dönüş) eskisi iptal edilir. ID tarihe bağlı olduğundan üzerine başka
                            günün alarmı da yazılmaz. Güneş, hatırlatma ve vakit çıkış hatırlatması korunmaz
      widget_service        home_widget → Android widget'larına veri yazar (+ gün dönümü: times_date, tomorrow_*;
                            koordinat yoksa silinir; vakte kalan başlıkları title_imsak…title_yatsi = loc.toX, titleKeys).
                            Her vakit anahtarının yanında '<anahtar>_text' (formatPrayerTime: en/ar 12 saat; bugün + tomorrow_*;
                            dil değişince hepsi yeniden yazılır); hesap hep "HH:mm"den.
                            updateHomeWidget yazımları SerialQueue ile sıralı. Ramazan widget'ı: ramadanData (saf) → 'ramadan_start/_end/
                            _next_start' (+ _text), başlıklar, 'ramadan_day_text' (%d) — 4. sağlayıcı VaktindeWidgetRamadanProvider
      tracker_widget_service  Namaz takibi widget'ı (VaktindeWidgetTrackerProvider) verisi: 'tracker_date', 'tracker_mask' (sadece
                            kendi gününde geçerli), 'tracker_excused_days' (açık dönemin sonraki günleri dahil), başlık/etiket/durum
                            metinleri. Hücre dokunuşu → HomeWidgetBackgroundIntent → trackerWidgetCallback (arka plan isolate;
                            registerInteractivityCallback): "Kıldım" kurallarıyla (sıralı, kazaya eklenmiş/özel gün/vakti girmemiş
                            işaretlenmez, geri alınca vakit çıkış hatırlatması eşitlenir). PrayerTrackerService.changes, "Kıldım"
                            ve updateHomeWidget (WorkManager dahil) widget'ı yeniler
      hadith_service        hadeethenc.com API (7 ana kök kategori: 2, 5, 3, 4, 7, 1, 6; meta.last_page sayfalama; hadith_category_pages) + yerel yedek;
                            görülen kimlikler 'seen_hadith_ids' (son 1000, yedekte) ile kalıcı korunur → ardışık tekrar ve güncellemede başa sarma yok;
                            günlük atama 'daily_hadith_assignments' (14 gün) dil değişiminde aynı hadisi dener; önbellek 'daily_hadith_cache'
      ayah_service          api.alquran.cloud (meal eşlemesi tek yer: quran_service.dart QuranEdition — tr.diyanet, en.sahih,
                            de.aburida, fr.hamidullah; ar sadece Arapça); getDailyAyah(dil, {day}): aday listesi
                            assets/data/daily_ayahs.json (644 ayet: Diyanet mealinde kendi başına anlaşılan, 90-330 harf,
                            bağlam/diyalog ile başlamayan, gruplu meal hariç; tool/daily_ayahs.py fawazahmed0 tur-diyanetisleri
                            verisinden üretir; liste okunamazsa 6236 ayet); taban adım epochDay×3853, görülen ayetler 'seen_ayah_numbers'
                            (yedekte) ile kalıcı korunur (liste bitince son 30 gün atlanarak yeni döngü), günlük atama
                            'daily_ayah_assignments' (14 gün, dilden bağımsız). Önbellek 'daily_ayah_cache' ("yyyy-MM-dd|dil", yedeğe girmez)
      quran_service         sure çekme (alquran.cloud, quran-uthmani + meal), Besmele 1. ayetten ayrılır (1 ve 9 hariç),
                            önbellek SharedPreferences (en çok 10 sure / 400k karakter, LRU; yer imli sure korunur),
                            'quran_bookmark' {surah, ayah}, 'quran_font_scale' 0.8–1.6
      economy_service       Sıfır API anahtarlı zekât kur servisi: GitHub Actions ile günde 4 kez TCMB + açık piyasa (XAU/XAG)
                            verisinden üretilen statik JSON (`https://mahir2772.github.io/vaktinde-rates/rates.json` + GitHub Raw
                            yedek) üzerinden 14 altın/ziynet türü, gram gümüş (`silverGramKey`) ve 15 dövizi hesaplar; çevrimdışı
                            durumda `SharedPreferences` (`zakat_rates_cache_v1`) içindeki en fazla 7 günlük önbelleği kullanır.
                            Zekât tutar alanları AmountInputFormatter (zakat_view.dart): yazarken binlik ayraç (tr/de/fr "100.000,5",
                            en/ar "100,000.5"), kurlar format() ile; okuma parseAmount (her iki biçim)
      http_client           httpGet(): tüm dış isteklerde 10 sn timeout
      error_reporter        reportNonFatal(): Crashlytics ölümcül olmayan kayıt; Firebase yoksa (WorkManager isolate) başlatmayı dener, fırlatmaz.
                            installCrashlyticsHandlers(): Flutter/Dart hataları ÖLÜMCÜL OLMAYAN kayıt (uygulamayı kapatmayan hata çökme sayılmaz)
      json_service          assets/data/*.json (esma, dini günler, cuma mesajları)
      dini_gunler_service   dini günler: religious_days.json (Diyanet, 2025-2028) öncelikli, yoksa hijri hesap (turFromName, parseResmiGunler, yilinGunleri);
                            bildirim için parseBildirimGunleri/bildirimMetniOf (DiniGunTuru ucAylar/ramazanArefesi/kurbanArefesi sadece
                            bildirimde). json tutarlılık testi test/dini_gunler_test.dart (gün adı, Kadir = Ramazan+25, Arefe = bayram−1)
  features/<özellik>/{view,view_model,widgets}
    home/view_model/home_view_model.dart   ANA MANTIK: init (kayıtlı koordinattan hesapla → yoksa cache → yoksa geocode), gün değişince
                                           yeniden hesaplama (resume + gece yarısı zamanlayıcısı; ayet/hadis de yenilenir), konum,
                                           alarm planlama (koordinat varsa 5 gün; üst üste gelen istekler tek koşuda birleşir;
                                           toplu iptal yok, sadece plandan çıkan bekleyenler iptal → çekmecedeki bildirimler kalır),
                                           arka plan servisine/widget'a veri gönderme, günlük hadis/ayet
                                           (widget/alarm/günlük içerik → PrayerRefreshService'e delege; applyTimeOffsets())
                                           initializeApp tek sefer; pil optimizasyonu izni en fazla bir kez ('battery_optimization_asked';
                                           MainWrapper izin akışından sonra çağırır; manifest'te REQUEST_IGNORE_BATTERY_OPTIMIZATIONS
                                           olmadığından şu an pencere açılmaz)
    settings/view/time_adjust_view.dart    vakit ince ayarı (-30..+30 dk) → StorageService.saveTimeOffsets + applyTimeOffsets
    home/view/home_view.dart               hero (sıradaki vakte göre gradyan + karartma; dokunulabilir konum → LocationSearchDialog,
                                           miladi · hicri tarih, sayaç, kerahat/Ramazan kapsülleri) + tek parça zemin (DecoratedSliver)
                                           üstünde ızgara, Bugün, günün ayet/hadisi; "Alarmlar" sekmesi; yükleniyor/hata/veri yok
                                           durumları (çevirili ErrorState + "Konum Değiştir"). Üst çubuk: Ayarlar dişlisi (reklamsız) +
                                           konum; ızgarada vakte dokun → o vaktin alarm alt sayfası (alarm_settings_list: PrayerAlarmControls,
                                           showPrayerAlarmSheet; kapanınca HomeViewModel.stopPreview). HomeView.clock (test)
    home/widgets/today_hub.dart            "Bugün için": Cuma → Cuma mesajı; dini gün −3..+3 gün → başa + "Tebrik gönder"
                                           (religious_days_view: greetingGroupsFor/showGreetingsSheet); hatim sürüyorsa "Hatim · Bugün
                                           a / b sayfa" (openHatimReading), yoksa Kur'an kaldığın yer (Kur'an sekmesine geçer, okuyucu
                                           üstüne açılır → geri = sure listesi); Tesbihat; yoksa sıradaki dini
                                           gün sonda. 3, en çok 4 satır; dönüşte/resume/30 sn'de yenilenir; Cuma/dini gün geçiş reklamlı
    home/prayer_schedule.dart              saf: upcomingPrayer (yatsıdan sonra yarının imsakı), prayerRowStates (sıradaki/şu an/
                                           geçmiş; güneşten öğleye "şu an" yok), localizedPrayerName — test/prayer_schedule_test.dart
    home/widgets/countdown_widget.dart     sıradaki vakit adı + saati + 44sp TabularText sayaç (saniyelik)
    home/widgets/prayer_times_grid.dart    2×3 ızgara (Güneş ikonla ayrık, 5 sn'de bir durum kontrolü)
    home/widgets/daily_content.dart        ayet/hadis tek kart + okuma alt sayfası (Amiri, kopyala/paylaş; kendiliğinden kapanmaz)
    home/widgets/alarm_settings_list.dart  vakit başına açılır alarm kartı (ezan/sessiz/ses seçimi/önceden uyar)
    home/alarm_health.dart                 AlarmHealth (HomeViewModel.alarmHealth): bildirim + tam zamanlı alarm izni; açılışta ve her
                                           resume'da okunur, izin değişince/bildirim açılınca alarmlar yeniden kurulur. Pencere açmaz;
                                           butonlar: requestExactAlarmsPermission / requestNotificationsPermission (pencere çıkmazsa ayarlar)
    home/widgets/alarm_health_banner.dart  ana ekran + Alarmlar sekmesi InfoBanner uyarısı (alarm açıksa; önce bildirim; "Ayrıntılar" →
                                           NotificationHealthView). HomeView.openAlarmsTab: Alarmlar sekmesine geçiş. Alarmlar
                                           sekmesinin başında "Sessiz modda da çal" (HomeViewModel.setEzanAlarmStream; 8.0 altında gizli:
                                           checkAlarmStreamSupport → alarmStreamSupported)
    home/widgets/hero_chip.dart            hero bilgi kapsülü
    home/widgets/ramadan_card.dart         sadece Ramazan'da sahur/iftar sayacı (hero kapsülü) + resimli paylaşım (ramadanShareContent)
    home/kerahat_logic.dart + widgets/kerahat_card.dart   kerahat (45 dk) sürüyorsa/60 dk içindeyse; onHero: kapsül, değilse InfoBanner
    home/widgets/prayer_tracker_row.dart   "Bugün" 5 vakit işareti (resume'da yenilenir) → prayer_tracker/view/prayer_tracker_view.dart
                                           Takip | Kaza sekmeleri (`TrackerTab`, `initialTab`; geçiş reklamsız). Takip: 7 gün ızgara,
                                           30 gün oran, seri, Hedefler kartı, kılınmayanları kazaya ekle. Kaza: missed_prayers/view/
                                           missed_prayers_tab.dart `MissedPrayersTab` (eski MissedPrayersView; AppFeature.kaza → kaza sekmesi)
                                           Seri hedefleri: `PrayerTracker.badgeGoals` [7, 40], 'tracker_badges' {gün: yyyy-MM-dd} (yedekte);
                                           `PrayerTrackerService._earnBadges` setPrayed/removeFromKaza/setExcused içinde (bildirim/widget
                                           isolate'i dahil; vakitsiz → imsak öncesi dünün yatsısı eksik sayılır), takip ekranı `_load`'da
                                           yeni hedefe ulaşılmışsa `earnBadges(yesterdayYatsiOngoing)`. Tebrik: `badgeEarned` (bu isolate,
                                           en büyük hedef) → `showBadgeEarned` sadece görünen sayfada (ana ekran satırı / takip ekranı)
    settings/view/end_reminder_setting.dart vakit çıkış hatırlatması anahtarı + 15/30/45 dk
    settings/view/settings_view.dart       kısa liste, anahtar yok: GÖRÜNÜM & DİL (Dil, Görünüm Ayarları = `showAppearanceSettings`:
                                           tema + yazı boyutu + arka plan, Widget ekle) · KONUM & VAKİTLER (Konum, İnce ayar) ·
                                           BİLDİRİMLER ("Bildirim Ayarları", "Bildirim Kontrolü") · YEDEKLEME · DESTEK (Uygulamayı Tanı,
                                           Paylaş, Puan Ver, İletişim, "Gizlilik ve Reklamlar")
    settings/view/notification_settings_view.dart  (banner yok) "Ezan Alarmları" (popUntil isFirst + HomeView.openAlarmsTab) +
                                           EndReminderSetting, günün ayeti/hadisi, dini gün/kandil, Cuma, haftalık özet, özel günde sessiz ezan,
                                           kalıcı bildirim anahtarları (HomeViewModel.set…)
    settings/view/privacy_ads_view.dart    (banner yok) Gizlilik Politikası (core/app_links.dart AppLinks.privacyPolicy = Google Sites,
                                           harici tarayıcı; SettingsView.privacyPolicyUrl → parametre, boşsa gizli; metnin kaynağı
                                           docs/gizlilik_politikasi.md), Reklamlar Hakkında, Reklam gizlilik ayarları
                                           (AdConsent.privacyOptionsRequired; Ayarlar satırının alt yazısı o zaman bunu söyler).
                                           Banner'sız liste sayfası alt boşluğa MediaQuery.paddingOf(context).bottom ekler
                                           Play linki tek yer: AppLinks.playStore / playStoreLink(kampanya) (utm_source=app_share)
    notification_health/notification_health.dart  saf: HealthStatus, DeviceStatus, vendorOf (üretici), guideSteps, volumeIssue,
                                           dndStatus, backgroundStatus (son WorkManager koşusu 48 sa'ten eskiyse uyarı)
    notification_health/view/notification_health_view.dart  Bildirim Kontrolü: durum kartı (açık ezan, sıradaki ezan, bildirim,
                                           alarm izni, ses, Rahatsız Etmeyin, pil, arka plan), üretici rehberi + dontkillmyapp, "1 dk sonra
                                           test ezanı"; resume'da yeniden okur
    settings/view/language_sheet.dart      dil seçimi (Ayarlar'da ilk satır); sürüm package_info_plus ile
    qibla/qibla_math.dart                  kıble açısı (adhan_dart, COĞRAFİ kuzey) + dönüş yönü; trueHeading (manyetik + sapma),
                                           Geomagnetic.tryParse, dairesel süzgeç (HeadingFilter, 0,25/olay), parazit (alan beklenenden
                                           >%25 sapma 1,5 sn → uyarı, <%15 1 sn → kapanır), calibrationPoor (manyetometre durumu biliniyorsa
                                           0/1 zayıf, yoksa eklentinin doğruluğu). flutter_compass MANYETİK kuzey verir: qibla_view pusula
                                           açılınca konum başına bir kez 'vaktinde/device' geomagnetic sorar (hata → sapma 0, parazit denetimi
                                           yok); 'vaktinde/magnetic' akışı pusulayla aynı yaşam döngüsünde (sekme görünür + ön plan); altta
                                           her zaman "yaklaşık yön" notu + "Doğru sonuç için" alt sayfası (ipuçları, kıble açısı, sapma)
    zikirmatik/view/dhikr_names.dart       zikir adı: hazır zikirde duas.json "dhikrs" başlığı (35 zikir, Arapça + anlam + kaynak;
                                           eski 10 kimlik aynı → sayaç/hedef korunur), esmada ARB, yoksa kimlik
    zikirmatik/view/zikir_view.dart        altta "Sayacı Düzenle" + "Bugün: N" (todayCount, 'dhikr_daily_stats'; dokununca
                                           DhikrStatsView aylık/yıllık)
    zikirmatik/{zikir_logic,volume_keys}.dart  hedef halkası (27 / 33), tur ('zikir_round_mode', 'dhikr_round_<id>'), başlıkta
                                           kaydır/oklarla zikir değiştir, Sıfırla üst çubukta (onaylı), boş alana dokun = say. Ses tuşları
                                           ('zikir_volume_keys', varsayılan kapalı): 'vaktinde/device' setVolumeKeyCounting + EventChannel
                                           'vaktinde/volume_keys'; MainActivity.dispatchKeyEvent (VolumeKeyCounter) sadece bayrak açık ve
                                           dinleyici varken tüketir; sekme değişimi/pause/dispose/onStop'ta kapanır. Kıble: hizalanınca
                                           bir kez mediumImpact (8° uzaklaşınca, ≥1,5 sn arayla yeniden)
    onboarding/view/onboarding_language_view.dart  dil seçimi + requestPermissionsWithPriming (açıklama penceresi → bildirim → konum;
                                           bildirim izni verildiyse "Ezan telefonunuzda çalıyor mu?" → offerTestEzan: 1 dk sonra test ezanı;
                                           oturumda bir kez, bitince 'permissions_primed') + primePermissionsIfNeeded;
                                           main.dart turu da aynı fonksiyonu navigatorKey bağlamıyla kullanır
    onboarding/install_guard.dart          yedekten / başka telefondan gelen prefs'te cihaza özgü bayrakları siler (main.dart)
    prayer_tracker/streak_review.dart      StreakReviewPrompt: 7 günlük tam seride tek değerlendirme isteği (MainWrapper) +
                                           UsageReviewPrompt: 3 farklı kullanım günü (goalDays) ('usage_days_count', 'usage_last_day'),
                                           açılışta/yeni güne dönüşte; ikisi 'review_requested' ve süreç kilidini paylaşır
    fitre/view/fitre_view.dart             Fitre & Fidye (Araçlar > Hesap): data/services/fitre_service.dart — assets/data/fitre.json
                                           + uzak [https://mahir2772.github.io/fitre.json](https://mahir2772.github.io/fitre.json) (docs/site/fitre.json yüklenir; prefs
                                           'fitre_remote_json'); validFrom ≤ bugün olan en yeni tutar; TRY için doğrudan '₺' simgesi. Yeni yıl: girdi EKLE, silme
    prayer_tracker/widgets/ramadan_fast_card.dart  Ramazan orucu kartı (Ramazan + bitişten 30 gün): data/services/
                                           fast_tracker(.dart|_service.dart), 'fast_log', 'fast_kaza_added' → kaza_Oruç (tekil, geri alınır)
    quran/view/{quran_view,surah_reader_view}.dart  Kur'an (Araçlar > Bilgi): assets/data/surahs.json (114, 6236 ayet);
                                           liste: Sureler | Cüzler sekmesi (30 cüz başı QuranService'te, quran-meta ile teyitli),
                                           aksan/harekeden bağımsız arama; okuyucu kipleri 'quran_view_mode': Sayfa (varsayılan;
                                           API'nin `page` alanıyla gerçek mushaf sayfası, ﴿١٢﴾, ayete dokun → alt sayfa: meal, yer imi,
                                           kopyala, resimli paylaş) / Ayet ayet / Meal (ar'da yok). 'quran_last_read' kendiliğinden (QuranService.lastReadChanges → liste hemen yenilenir)
                                           ("Kaldığın yerden devam"), 'quran_bookmark' = Yer imi; Görünüm alt sayfası: A-/A+ Arapça,
                                           'quran_translation_scale'; Ayete git; önceki/sonraki sure (düğme ya da reels gibi
                                           kenardan çekme ≥120 px: sonda yukarı → sonraki baştan, başta aşağı → önceki sonundan;
                                           sadece kenarda başlayan sürükleme, AlwaysScrollableScrollPhysics). Önbellek sürüm 2 (page/juz/hizb/
                                           sajda); sürüm 1 açılınca 5 sn'de yenilenir, olmazsa ≤10 ayetlik gruplar. widgets/: mushaf_page,
                                           translation_page, quran_page_frame, ayah_sheet, view_settings_sheet… Sonda Tanzil + mütercim notu
    quran/widgets/hatim_card.dart          Hatim kartı (Kur'an listesinin başı, reklamsız): yok → açıklama + "Hatim Başlat"; sürüyor →
                                           ilerleme, "Bugün a / b sayfa", Devam Et, "Okudum" (HatimService.markTodayRead); dokununca HatimView
    quran/view/hatim_view.dart             HatimView: ilerleme halkası (şu anki cüz), bugünün sayfa aralığı (Devam Et / Okudum / Sayfa Gir),
                                           30 cüz ızgarası (onaylı işaretle/kaldır: withJuzToggled; sayfa ortası cüzde ayet atlanmaz),
                                           niyet notu (≤80), hatırlatma, plan (chooseHatimPlan: günde 20/10/5 sayfa = bugün+30/60/120 gün;
                                           "Ramazan'da hatim" Ramazan'da / ≤15 gün kala), toplu hatim (juzShares: kişi başına cüz, shareAsText),
                                           Hatmi Sil; bitince tarih + sayaç + hatim duası (duas.json 'tekabbel', Bakara 127). openHatimReading:
                                           Kur'an sekmesi + okuyucu sonraki sayfanın başından (hatim: true). Okuyucu: görünen ayetin
                                           sayfasından öncekiler bitmiş sayılır, Nâs'ın sonunda 604; kaydırarak ilerleme (sıradayken) her
                                           adımda, atlamada en çok 2 sayfa (uzak atlama sıradan çıkarır, geri dönünce girer)
    (Kur'an dinleme ASKIDA, 24.10.2026)    Kod git geçmişinde (23cabfc, b5685ac, 52c06f2, 4eed065 — kaldırma: sonraki commit):
                                           Quran Foundation Content API + server/quran-audio (Cloudflare Worker, anahtar orada) +
                                           just_audio_background; tam Kur'an için QF üretim onayı ve Play mediaPlayback FGS beyanı gerekir.
                                           Talep gelirse geri alınır; uygulamada şu an ses/FGS yok
    data/services/hatim(_service).dart     saf HatimPlan (position = bitirilen son sayfa; günlük hedef = bugünün başında kalan / kalan gün,
                                           en az 1; 60 gün kayıt) + QuranPages (assets/data/quran_pages.json, quran-meta MIT, alquran.cloud
                                           page ile aynı; 4 cüz sayfa ortasında). 'hatim_plan', 'hatim_count', 'hatim_reminder_enabled'/
                                           '_time' (yedekte). Hatırlatma: 7 gün ileriye tek seferlik (ID 1100 + epochDay%7; eklentinin
                                           tekrarı tarihi yok sayar), hedefi tamam olan bugün yok; sadece hedef/bitiş durumu değişince ve
                                           alarm turunda / yedekten dönüşte eşitlenir; gecikmeli, kanal hatim_reminder_channel, yük open|hatim
    prayer_guide/                          Namaz Hocası (Araçlar > Namaz, Dualar altı, reklamsız): assets/data/prayer_guide.json
                                           (5 dil, Diyanet ilmihali/Hanefî) + prayer_guide_data.dart; sekmeler Abdest | Farzlar | Rekâtlar |
                                           Kılınış (2/3/4 rekât, Vitir; adım kartları). Dualar DuaLibrary.byId → DuaDetailView; Fâtiha →
                                           SurahReaderView(trackLastRead: false: kaldığın yer ezilmez). Arapça sadece 8 kısa zikir (testli)
    duas/                                  Dualar (Araçlar > Namaz): assets/data/duas.json (10 kategori, 87 dua + tesbihat + 35 zikir:
                                           Arapça + tr/Latin okunuş + 5 dil anlam, not, kaynak = kitap + hadis no / sure:ayet) + dua_data.dart
                                           (DuaLibrary.search: başlık/okunuş/anlam/Arapça, harekesiz); DuasView (arama, Tesbihat, kategori
                                           satırları) → DuaCategoryView → DuaDetailView; tesbihat_view.dart: namaz sonrası adım adım sayaç
                                           (Âyetü'l-Kürsî, 33×3, tevhid). Eski kimlikler sabit (Namaz Hocası, tesbihat, zikir kayıtları).
                                           Arapça standart imla, harekeli; yeni dua/zikir Arapçası kaynak metinle (sunnah.com / Tanzil) harf
                                           harf doğrulanır; not/sayı sadece kaynakta geçeni söyler. Türkçe anlamlar ve kıssalar 23.10.2026'da
                                           Diyanet İşleri/Vakfı mealleri, Kütüb-i Sitte Türkçesi (github fawazahmed0 quran-api/hadith-api)
                                           ve DİA ile karşılaştırıldı; yeni içerik aynı yolla denetlenir. Esmâ: her dilde 99, Arapça tekil
                                           ve ar dosyasıyla aynı (testli)
    stories/                               Kıssalar (Araçlar > Bilgi, geçiş reklamlı): assets/data/stories.json — 4 kategori (25 peygamber,
                                           Peygamberimizin Hayatı, Sahabe, İslam Âlimleri), kıssa: başlık, kısa tanım, metin (\n\n paragraf),
                                           ibret, kaynak (5 dil); story_data.dart StoryLibrary.load (tek sefer); StoriesView → StoryCategoryView
                                           → StoryDetailView. Peygamber kıssaları sadece Kur'an'ın anlattığı (ayet aralıkları Tanzil'de ad
                                           geçişiyle doğrulandı), hadisler Buhârî numarasıyla; âlimler ve gençlik yılları DİA maddeleri.
                                           Test: test/stories_test.dart
    common/share_card*.dart                ShareCard 2.0 (`share_card.dart`, `share_card_style.dart`, `share_card_sheet.dart`):
                                           6 `CustomPainter` teması (Zümrüt, Fildişi, Gece, Adaçayı, Toprak, Antrasit) × 2 oran
                                           (Gönderi 1080×1350, Hikâye 1080×1920), canlı önizleme alt sayfası (`showShareCardSheet`:
                                           tema seçici, Karıştır, Gönderi/Hikâye geçişi, uzun metinde Hikâye önerisi, tercihler
                                           `share_card_theme`/`share_card_format`), Amiri + 5 dil/RTL. 6 paylaşım noktası bağlı:
                                           Günün Ayeti/Hadisi, MessageCard (Cuma/tebrik), Dualar, Ramazan kartı, Sure okuyucu, Ayet
                                           alt sayfası. `shareAsImage`/`shareAsText` sonuna `AppLinks.playStoreLink(kampanya)` ekler.
    religious_days/view/religious_days_view.dart  "Tebrik gönder" alt sayfası (assets/data/greetings_<dil>.json,
                                           JsonService.getGreetings; gün yaklaşırken ve 3 gün sonrasına kadar; Regaib + Üç Aylar)
    settings/view/backup_setting.dart      Ayarlar > Yedekleme: data/services/backup_service.dart — {app, version 1, created, data};
                                           BEYAZ LİSTE `BackupService._fields` (yeni kullanıcı verisi anahtarı buraya, cihaza özgü olan
                                           InstallGuard.deviceKeys'e). Dışa: share_plus dosya; içe: 'vaktinde/device' `pickBackupFile`
                                           (MainActivity, ACTION_OPEN_DOCUMENT, ≤1 MB) → doğrula → onay → yaz → PrayerTrackerService.
                                           replaceRecords + HomeViewModel.reloadFromStorage (vakit, widget, bildirim, alarmlar)
    settings/view/add_widget_sheet.dart    "Ana Ekrana Widget Ekle" (6 widget; HomeWidget.requestPinWidget, sağlayıcı adı manifestle aynı;
                                           satır sadece başlatıcı destekliyorsa)
    imsakiye/imsakiye_logic.dart           saf hesaplar: RamadanCalendar (Diyanet tarihleri religious_days.json'dan, yoksa hijri paketi),
                                           Türkçe tarih ayrıştırma, ay günleri, Ramazan sayacı; ramadan_calendar_loader.dart tek sefer yükler
    imsakiye/view/imsakiye_view.dart       aylık/Ramazan imsakiyesi (forDate ile); paylaşım = ekran dışı RepaintBoundary → PNG
    common/ad_helper.dart                  interstitial singleton (ilk kurulumdan 24 sa yok — InstallGuard.firstInstallTime → installTime;
                                           4 dk soğuma + günde 8, 'interstitial_log'; rıza yoksa AdConsent.whenAdsStarted ile bekler).
                                           İlk uygun fırsatta reklam YERİNE bir kez "Reklamlar hakkında" (widgets/ad_info_sheet.dart,
                                           'ad_info_seen'; fırsat reklam molası sayılır → açıklama ile reklam aynı dokunuşa bağlanmaz;
                                           zekat da uyar; startupWindowOpen = tur/izin/rıza açıkken ikisi de yok). Ayarlar > Destek
                                           "Reklamlar Hakkında". Metinde tıklama/izleme/destek çağrısı YOK (AdMob; testli)
    common/ad_consent.dart                 AdMob UMP rızası + MobileAds.initialize + gizlilik seçenekleri formu; kendi
                                           reklamını yükleyen ekran önce AdConsent.canRequestAds.value'ya bakmalı
    common/app_analytics.dart              Firebase Analytics tek kapısı (izinli parametre listesi)
    common/widgets/ad_banner_widget.dart   banner (adUnitId; varsayılan innerBanner), rıza gelince yüklenir
    main_wrapper/app_showcase.dart         tanıtım turu anahtarları + AppShowcase (marka renkli balon); tur 8 adım: dil/Ayarlar,
                                           "Bugün" satırı, ayet, Alarmlar, Kur'an, Kıble, Zikir, Araçlar (TourRequests.replays: tekrar izle)
    core/ui/feature_tip.dart               FeatureTip: ilk ziyaret ipucu (bir kez, 'tip_<id>_seen', aynı anda tek; MainWrapper kapısı:
                                           açılış akışı bitti + tur/izin/rıza kapalı). Yerler: Namaz Takibi, Zikirmatik, Kur'an okuyucu,
                                           Alarmlar, ana ekran widget ipucu (usage_days_count ≥ 2), üretici ipucu 'vendor_guide' (NotificationHealth
                                           vendorOf ≠ generic: Xiaomi/Huawei/OPPO/vivo/Samsung/Transsion → Bildirim Kontrolü rehberi)
    app_guide/                             Uygulamayı Tanı (Ayarlar > Destek ilk satır): "Tanıtım turunu tekrar izle" + Yazı Boyutu,
                                           gruplu özellik listesi (Bildirim Ayarları, Hatim dahil), satır ilgili ekranı açar (AppFeature);
                                           whats_new.dart Yenilikler 1.6.0: Paylaşım Kartı 2.0, Güncel Zekât/Gümüş Kurları,
                                           Namazdayım, Şehir Saati (4-6 satır; yeni sürümde liste + version değişir)
    common/{language,theme}_provider.dart  ThemeProvider: arka plan listesi tek yer (plainBackgrounds = sade: renk geçişi + silik 8 köşeli
                                           yıldız, ~8 KB webp, Görünüm'de ilk sırada; mosqueBackgrounds/kaabaBackgrounds); validBackground:
                                           eski .jpg → .webp, bilinmeyen (bg_quran) silinir; main.dart arka planı errorBuilder ile düşer.
                                           Yazı boyutu: textScale ('app_text_scale', textScales 1.0/1.15/1.3, yedekte; seçenek dışı → 1.0).
                                           MaterialApp.builder: 1.0'da MediaQuery'ye dokunulmaz (Android 14 doğrusal olmayan ölçek), değilse
                                           sistem × seçim doğrusal, en çok maxTextScale 2.0 (sistem ≥2.0 ise dokunulmaz). Paylaşım resimleri
                                           ölçeği sıfırlar; widget/bildirim yerel. Test: test/text_scale_test.dart
android/app/src/main/
  AndroidManifest.xml   application android:name=".VaktindeApplication"; AdMob APP ID, izinler (FOREGROUND_SERVICE yok), receiver/widget tanımları
                        (showWhenLocked/turnScreenOn YOK: kilit ekranı üstünde açılmaz); widget'lar + NotificationUpdater
                        TIME_SET/TIMEZONE_CHANGED dinler
  kotlin/com/mmdigital/vaktinde/ — MainActivity: FlutterFragmentActivity; onCreate'te super'den SONRA enableEdgeToEdge()
                                   (API 30 altı gezinme çubuğu siyah: Flutter eski bayrakları her resume'da sıfırlar).
                                   DeviceChannels.kt: 'vaktinde/device' playSound/stopSound (SoundPreview: res/raw önizleme,
                                   MediaPlayer, geçici ses odağı; assets/sounds'ta sadece click.mp3) + sdkInt + geomagnetic {lat,lng} → {declination doğu+,
                                   strength µT} + deviceInfo {manufacturer, brand, sdkInt, batteryOptimized, interruptionFilter,
                                   notificationVolume, alarmVolume, ringerMode} + openSettings {app|notifications|battery|dnd|sound}
                                   (bağlam DeviceMethods.appContext, VaktindeApplication'da); EventChannel 'vaktinde/magnetic'
                                   [µT, doğruluk 0..3/-1] ≤5/sn, no_sensor; onStop'ta durur), 3 widget provider, NotificationUpdater (kalıcı bildirim 888;
                                   HomeWidgetPreferences'tan çizer, her vakitte PrayerWidgetData.setRefreshAlarm ile kendini yeniler)
    PrayerWidgetData.kt   ortak vakit mantığı: 'times_date' (yazılan setin günü) + 'tomorrow_*' (yarının vakitleri,
                          'tomorrow_hijri_date_text'): yatsıdan sonra yarının imsakı, gün dönmüşse yarının seti;
                          yeni anahtar yoksa eski davranış. Sağlayıcı başına tek alarm (requestCode 0), onDisabled'da iptal.
                          setRefreshAlarm: tam zamanlı (setExactAndAllowWhileIdle); izin yoksa (Android 12/12L) uyandırmayan
                          setWindow(RTC, 10 dk): izinsiz setAlarmClock SecurityException atar, setAndAllowWhileIdle ise Doze'da
                          ezanla aynı "9 dk'da bir" kotasını paylaşıp ezanı geciktirir. O dakikada ezan alarmClock kipindeyse
                          (Dart'ın 'alarm_clock_times') yenileme de setAlarmClock. ≥2 dk geç gelen yenileme 'refresh_late_at/_ms'
                          (Bildirim Kontrolü son 7 gün uyarısı). NextPrayer(time, label, index);
                          title(): Dart'ın title_<vakit> anahtarı ("İkindiye"), yoksa title_text (±60 sn) / vakit adı; label(), epochDay();
                          displayTime (metin vakitle tutmuyorsa "HH:mm"), styledTime (AM/PM 0.8)
    VaktindeWidgetRamadanProvider.kt  Ramazan widget'ı (2x2): Ramazan'da iftar/sahur Chronometer + "N. gün", dışında
                          "Ramazan'a N gün"; gün sayısını tarihten kendisi hesaplar; yenileme imsak/akşam/gece yarısı
    VaktindeWidgetRingProvider.kt  Vakit halkası (2x2): ProgressBar + widget_ring (saat 12'den saat yönünde, önceki vakitten
                          sıradakine geçen süre, 60 adım; imsaktan önce dünün yatsısından), ortada ad + saat + Chronometer.
                          Android 12+ halka kısa kenara sığar. WidgetRefresher dakika denetimi halka adımını da karşılaştırır
    VaktindeWidgetTrackerProvider.kt  Namaz takibi (4x1): 5 hücre (kılındı / kılınmadı / vakti girmedi / özel gün), "Bugün n/5";
                          manifest'te home_widget arka plan alıcısı + JobIntentService (exported=false); gece yarısı sıfırlanır
    VaktindeApplication.kt + WidgetRefresher.kt  kendini onaran sayaç (alarm geç/hiç gelmeyen üreticiler): onCreate'te tek dinamik
                          alıcı (TIME_TICK, SCREEN_ON, USER_PRESENT; 33+ NOT_EXPORTED) + açılışta bir denetim. Her yüzey (6 widget
                          türü + 888, sağlayıcı başına beklenen durum) çizdiği hedef + günü 'vaktinde_widget_state'e yazar (markWidgetsDrawn/markNotificationDrawn);
                          hesaplanandan farklıysa sadece o yüzey süreç içinde yeniden çizilir (888 sadece açıksa). Hiçbir yol
                          fırlatmaz. Widget yenilemede setAlarmClock sadece aynı dakikada alarmClock ezanı varsa (simge zaten ezanın).
                          Çizilen hedefi geçmiş ama kapalı 888 (setTimeoutAfter kaldırdı / servis durdu) geri getirilir;
                          hedef geçmeden kapatılan dokunulmaz. Dinleyici: TIME_TICK, SCREEN_ON, USER_PRESENT, USER_UNLOCKED
    NotificationUpdater.kt  888'e setTimeoutAfter(hedef + 5 sn): yenileme alarmı gelmezse sistem bildirimi kaldırır, eksi
                          sayaç kalmaz; vakit verisi yoksa 888 çizilmez. Görünüm custom_notification.xml (kapalı = açık):
                          konum · hicri + sıradaki vakit ve sayaç, altında 6 vakit (label_* + *_text; sıradaki kalın
                          StyleSpan, autoSize 8-13sp; yatsıdan sonra imsak sütunu yarının imsakı)
    WidgetHealJobService.kt  JobScheduler periyodik iş (15 dk, kalıcı, JOB_ID 0x56414B54 — WorkManager kimliklerinden uzak):
                          süreç yokken WidgetRefresher.refreshStale; VaktindeApplication.onCreate kurar (kuruluysa dokunmaz)
  res/layout/vaktinde_widget_*.xml, custom_notification.xml (sistem TextAppearance.Material.Notification*, sabit renk ve
  yer tutucu yok); drawable/widget_background #F200504A (her duvar kâğıdında AA); res/xml/widget_info_* (30 dk, açıklama, previewLayout);
  res/values*/strings.xml (widget adları/açıklamaları, tr varsayılan + en/de/fr/ar)
assets/data/  esma/cuma mesajları (dil başına json), religious_days.json
assets/google_fonts/ (Poppins), assets/fonts/amiri/ (Amiri + OFL)
```

## Reklam birimleri (AdMob, yayıncı ca-app-pub-4975388193054410)
| Yer | Dosya | Gerçek ID |
|---|---|---|
| App ID | AndroidManifest.xml | `~3263720480` |
| Interstitial (genel) | `AdIds.interstitial` | `/8232165658` |
| Interstitial (zekat) | `AdIds.zakatInterstitial` | `/2151461471` |
| Banner (iç ekranlar) | `AdIds.innerBanner` | `/6543014509` |
| Banner (alt menü) | `AdIds.mainBanner` | `/3285554173` |
app-ads.txt: `docs/site/` (app-ads.txt + index.html) GitHub Pages `mahir2772.github.io` kökünde; Play "Web sitesi" bu adres olmalı
(Google Sites alan adı app-ads.txt'de desteklenmez). Gizlilik politikası Google Sites'ta kalır.
Tüm ID'ler `common/ad_helper.dart` → `AdIds` içinde; `kReleaseMode` ile debug'da otomatik Google test ID'si, release'de gerçek ID. Yeni ID eklerken buraya ekle, sayfalara sabit yazma.

## Build / yayın
- `pubspec.yaml` version `x.y.z+build` → versionCode. Play'e her yüklemede build numarası artmalı.
- İmza: `android/key.properties` (+ .jks) git'te yok, yerelde olmalı. `flutter build appbundle --release` (ek `--dart-define` gerekmez; zekât kurları `vaktinde-rates` statik JSON'undan gelir).
- Crashlytics gradle plugin: root `build.gradle.kts` classpath + app `plugins`.
- R8 (1.1.2+): release'de `isMinifyEnabled = true` (küçültme + optimizasyon + karartma; Play "DEX kodu optimizasyonu",
  son tarih Şub 2027), `proguard-android-optimize.txt` + `android/app/proguard-rules.pro`: `-keep class com.dexterous.** { *; }`
  (flutter_local_notifications kurulu bildirimleri Gson ile saklar; stil alt türü sınıfın kısa adıyla, enum alan adıyla
  kaydedilir → ad değişirse eski kayıt okunamaz, yeni bildirim kurulamaz) + Gson kuralları + Play Core/annotation dontwarn.
  `isShrinkResources = true` (1.2.0+): adla çağrılan kaynaklar res/raw/keep.xml tools:keep'te (@raw/ezan*, @raw/bildirim*,
  @mipmap/launcher_icon); adla çağrılan yeni ses/simge buraya eklenir, yoksa ezan sessiz kalır. androidx.activity.EdgeToEdge
  R8'de korunur (Play çağrıyı arar). Eşleme dosyası AAB'ye
  girer; Crashlytics eklentisi derlemede yükler (internet gerekir). Burada R8 çalıştırılamıyor → her R8 değişikliği dahili
  testte cihazda denenir. "Missing classes detected while running R8" çıkarsa
  build/app/outputs/mapping/release/missing_rules.txt satırları proguard-rules.pro'ya eklenir.
- Test: `TZ=Europe/Istanbul flutter test test/prayer_time_service_test.dart` (Diyanet referansıyla ±1 dk). Tüm testler: `TZ=Europe/Istanbul flutter test`.
- Ekran görüntüleri: `SCREENSHOT_DIR=<klasör> TZ=Europe/Istanbul flutter test test/screenshots/` → tüm ana ekranlar PNG (tr açık/koyu/arka plan/%130 yazı, de, ar) + `_errors.txt`. Env yoksa atlanır. "tr uçtan uca: sistem çubukları" çeşidi (üst 24 / alt 48 boşluk, `tr_edge_*`) çubuk altında kalan metin/düğmeyi `_errors.txt`'ye yazar.
- Pazarlama görselleri: `docs/marketing/make_store_assets.py <ekran_klasörü> <çıkış>` → Play (5 dil, 8 ekran + öne çıkan görsel),
  Instagram (üçlü ızgara, karusel, hikâye), sessiz dikey/yatay video. Ekranlar `SCREENSHOT_MARKETING=<dil> SCREENSHOT_DPR=3
  SCREENSHOT_DIR=<klasör> TZ=<dilim> flutter test test/screenshots/ --plain-name "<dil>: pazarlama"` (tr/ar Europe/Istanbul, en
  London, de Berlin, fr Paris). Widget ve bildirim kartı res/layout + l10n ile çizilir. Çıktılar repoya girmez.
- Sosyal medya Kasım paketi: `docs/marketing/make_kasim.py <ekran_klasörü> <çıkış>` → 16 parça (kıssa/abdest/esma
  karuselleri, dua kartları, "Biliyor muydun?" videoları, etkileşim hikâyeleri, 1.4.0 duyurusu) + kasim_<n>.zip;
  ekranlar tr pazarlama çeşidinden (06_hatim, 12_duas, 13_dua_travel, 17_stories, 18_story_bilal dahil). Dini metin
  betikte yazılmaz, json'lardan okunur. Takvim + açıklamalar docs/marketing/kasim_takvimi.md.
- Bulut ortamında Flutter SDK hazır gelmiyor (gerekirse scratchpad'e indirilir); Android SDK indirilemiyor (dl.google.com kapalı) → APK derlenemez. api.aladhan.com ve diyanet.gov.tr erişimi kapalı.
- `flutter pub get` farklı SDK ile SDK-pinli paketleri (characters, meta, intl…) değiştirir; lock'a sadece gerçek bağımlılık değişikliklerini al. `flutter analyze` analysis_options.yaml'a exclude ekler → geri al.

## Kurallar
- Kullanıcı min token istiyor: projeyi baştan tarama, bu dosyayı kullan; mimari değişince burayı güncelle.
- Kullanıcı Windows + PowerShell'de çalışır (yerel klasör adı ezan_saati): komutları ona göre ver (grep/open/sed yok;
  findstr, explorer). Adımları sohbette tek tek ver; sürüm numarasını (pubspec version) sen ayarla, kullanıcıya düzenletme.
- Commit mesajları Türkçe.