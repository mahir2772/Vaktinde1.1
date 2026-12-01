// Ekran görüntüsü düzeneği: ana ekranları gerçek fontlarla PNG'ye çizer.
//
// Sadece SCREENSHOT_DIR verilince çalışır (normal `flutter test` atlar):
//   SCREENSHOT_DIR=/tmp/shots TZ=Europe/Istanbul flutter test test/screenshots/
//
// Eklenti kanalları sahte yanıt verir (reklam yüklenmez, konum İstanbul, pusula
// sabit yön); ana ekran durumu FakeHomeViewModel ile verilir (ağ/izin yok).
// Tek ekran: --plain-name "tr koyu tema" gibi test adıyla süzülür.
//
// Çıktı: <ekran>.png (411x891 dp, 1.5x; SCREENSHOT_DPR=3 ile 3x) ve
// `_errors.txt` (ekran başına çerçeve hataları: taşma, yerleşim).
// Pazarlama (Play/sosyal medya, docs/marketing/make_store_assets.py):
// SCREENSHOT_MARKETING=<dil,…|1> ile yalnız "<dil>: pazarlama" çeşitleri çalışır;
// dil başına şehir ve saat dilimi _marketingCities'te (TZ o dilimle verilir).
// Sınırlar: Arapça için DejaVu Sans yedek fontu (pazarlamada Noto Naskh Arabic)
// kullanılır (cihazda sistem fontu); aile adı verilmemiş stiller (ör.
// DropdownButton.style) test motorunda siyah kutu olarak görünür.
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:ezan_saati/core/ui/feature_tip.dart';
import 'package:ezan_saati/data/models/hadith_model.dart';
import 'package:ezan_saati/data/models/prayer_times_model.dart';
import 'package:ezan_saati/data/services/dini_gunler_service.dart';
import 'package:ezan_saati/data/services/hatim.dart';
import 'package:ezan_saati/data/services/hatim_service.dart';
import 'package:ezan_saati/data/services/location_catalog.dart';
import 'package:ezan_saati/data/services/prayer_refresh_service.dart';
import 'package:ezan_saati/data/services/prayer_time_service.dart';
import 'package:ezan_saati/data/services/prayer_tracker.dart';
import 'package:ezan_saati/data/services/quran_service.dart';
import 'package:ezan_saati/features/app_guide/view/app_guide_view.dart';
import 'package:ezan_saati/features/app_guide/whats_new.dart';
import 'package:ezan_saati/features/common/ad_consent.dart';
import 'package:ezan_saati/features/common/language_provider.dart';
import 'package:ezan_saati/features/common/share_card.dart';
import 'package:ezan_saati/features/common/theme_provider.dart';
import 'package:ezan_saati/features/duas/dua_data.dart';
import 'package:ezan_saati/features/duas/view/duas_view.dart';
import 'package:ezan_saati/features/duas/view/tesbihat_view.dart';
import 'package:ezan_saati/features/esmaul_husna/view/esmaul_husna_view.dart';
import 'package:ezan_saati/features/friday_messages/view/friday_messages_view.dart';
import 'package:ezan_saati/features/home/view_model/home_view_model.dart';
import 'package:ezan_saati/features/home/widgets/prayer_times_grid.dart';
import 'package:ezan_saati/features/imsakiye/ramadan_calendar_loader.dart';
import 'package:ezan_saati/features/imsakiye/view/imsakiye_view.dart';
import 'package:ezan_saati/features/main_wrapper/main_wrapper.dart'
    show MainTab, MainWrapper;
import 'package:ezan_saati/features/notification_health/view/notification_health_view.dart';
import 'package:ezan_saati/features/prayer_guide/prayer_guide_data.dart';
import 'package:ezan_saati/features/prayer_guide/view/prayer_guide_view.dart';
import 'package:ezan_saati/features/prayer_tracker/streak_review.dart';
import 'package:ezan_saati/features/prayer_tracker/view/prayer_tracker_view.dart';
import 'package:ezan_saati/features/qibla/qibla_math.dart' show qiblaBearing;
import 'package:ezan_saati/features/quran/ayah_model.dart';
import 'package:ezan_saati/features/quran/view/quran_view.dart';
import 'package:ezan_saati/features/quran/view/surah_reader_view.dart';
import 'package:ezan_saati/features/quran/view/hatim_view.dart';
import 'package:ezan_saati/features/quran/widgets/hatim_card.dart';
import 'package:ezan_saati/features/religious_days/view/religious_days_view.dart';
import 'package:ezan_saati/features/settings/view/notification_settings_view.dart';
import 'package:ezan_saati/features/settings/view/privacy_ads_view.dart';
import 'package:ezan_saati/features/settings/view/settings_view.dart';
import 'package:ezan_saati/features/settings/view/time_adjust_view.dart';
import 'package:ezan_saati/features/stories/story_data.dart';
import 'package:ezan_saati/features/stories/view/stories_view.dart';
import 'package:ezan_saati/features/zakat/view/zakat_view.dart';
import 'package:ezan_saati/features/zikirmatik/view/dhikr_list_view.dart';
import 'package:ezan_saati/features/zikirmatik/view/dhikr_stats_view.dart';
import 'package:ezan_saati/features/zikirmatik/view/zikir_settings_view.dart';
import 'package:ezan_saati/features/zikirmatik/view_model/zikir_view_model.dart';
import 'package:ezan_saati/l10n/app_localizations.dart';
import 'package:ezan_saati/main.dart' show MyApp;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

final String? _outDir = Platform.environment['SCREENSHOT_DIR'];

// Tipik telefon: 411x891 dp; PNG'ler küçük kalsın diye 1.5x çizilir
const double _deviceRatio = 2.625;
final double _outRatio =
    double.tryParse(Platform.environment['SCREENSHOT_DPR'] ?? '') ?? 1.5;

/// Pazarlama çeşitlerinin dilleri ('1': hepsi); boşsa pazarlama çalışmaz
final List<String> _marketingLangs =
    switch (Platform.environment['SCREENSHOT_MARKETING']) {
      null || '' => const [],
      '1' => const ['tr', 'en', 'de', 'fr', 'ar'],
      final list => list.split(','),
    };

const double _istanbulLat = 41.0082;
const double _istanbulLng = 28.9784;

final GlobalKey _rootKey = GlobalKey();
final _android = TargetPlatformVariant.only(TargetPlatform.android);

/// Ağ/izin istemeyen ana ekran durumu
class FakeHomeViewModel extends HomeViewModel {
  @override
  Future<void> initializeApp(AppLocalizations loc) async {}

  @override
  void updateLocalization(AppLocalizations loc) {}

  @override
  Future<void> getDailyHadith(Locale locale) async {}

  @override
  Future<void> getDailyAyah(Locale locale) async {}

  @override
  Future<void> refreshLocationAndTimes(BuildContext context) async {}

  @override
  Future<void> refreshEndReminders() async {}

  @override
  Future<void> applyTimeOffsets() async {}
}

String _hhmm(DateTime t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

DateTime _parse(DateTime day, String hhmm) {
  final p = hhmm.split(':');
  return DateTime(
    day.year,
    day.month,
    day.day,
    int.parse(p[0]),
    int.parse(p[1]),
  );
}

PrayerTimesModel _istanbulTimes() =>
    PrayerTimeService().calculate(_istanbulLat, _istanbulLng);

/// Gerçek vakitler, akşam 50 dk sonra olacak şekilde kaydırılır: kerahat
/// ("yaklaşıyor") ve işaretlenebilir vakitler görünür. Gece yarısını aşarsa
/// sıkıştırılmış vakitler (güneş 10 dk önce doğmuş: kerahat sürüyor); o da
/// sığmazsa null.
PrayerTimesModel? _busyTimes() {
  final real = _istanbulTimes();
  final now = DateTime.now();
  final shift = now
      .add(const Duration(minutes: 50))
      .difference(_parse(now, real.aksam!));
  var out = <String>[];
  for (final v in [
    real.imsak!,
    real.gunes!,
    real.ogle!,
    real.ikindi!,
    real.aksam!,
    real.yatsi!,
  ]) {
    final t = _parse(now, v).add(shift);
    if (!DateUtils.isSameDay(t, now)) {
      out = [];
      break;
    }
    out.add(_hhmm(t));
  }
  if (out.isEmpty) {
    for (final minutes in [-30, -10, 20, 25, 30, 35]) {
      final t = now.add(Duration(minutes: minutes));
      if (!DateUtils.isSameDay(t, now)) return null;
      out.add(_hhmm(t));
    }
  }
  return PrayerTimesModel(
    imsak: out[0],
    gunes: out[1],
    ogle: out[2],
    ikindi: out[3],
    aksam: out[4],
    yatsi: out[5],
  );
}

FakeHomeViewModel _homeVm(String lang, {PrayerTimesModel? times}) {
  final vm = FakeHomeViewModel()
    ..prayerTimes = times ?? _istanbulTimes()
    ..city = 'İstanbul'
    ..district = 'Kadıköy'
    ..isLoading = false
    ..errorMessageKey = ''
    ..hijriDateText = PrayerRefreshService.hijriDateText(lang)
    ..dailyAyah = AyahModel(
      number: 293,
      surahName: 'Bakara',
      numberInSurah: 286,
      arabicText: 'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
      translatedText: 'Allah hiç kimseye gücünün yetmeyeceği bir yük yüklemez.',
    )
    ..dailyHadith = HadithModel(
      content: 'Ameller ancak niyetlere göredir.',
      source: 'Buhârî, Bed’ü’l-vahy 1',
    )
    ..onTimeAlarms = {'Öğle': true, 'Akşam': true, 'Yatsı': true}
    ..reminderAlarms = {'Akşam': true}
    ..selectedSounds = {'Öğle': 'ezan2'}
    ..selectedReminderSounds = {}
    ..silentModeSettings = {};
  return vm;
}

/// İlk ziyaret ipuçları (FeatureTip kimlikleri)
const _tipIds = ['home_widget', 'alarms', 'tracker', 'zikir', 'quran_reader'];

Map<String, Object> _prefs({
  required String lang,
  bool languageSelected = true,
  int themeMode = 1, // ThemeMode.light
  String? background,
  Map<String, Object> extra = const {},
}) {
  final today = DateTime.now();
  String dk(int daysAgo) =>
      PrayerTracker.dateKey(PrayerTracker.addDays(today, -daysAgo));
  int mask(List<String> keys) =>
      keys.fold(0, (m, k) => m | PrayerTracker.bit(k));
  final log = <String, int>{
    dk(0): mask(['İmsak', 'Öğle']),
    dk(1): PrayerTracker.fullMask,
    dk(2): mask(['İmsak', 'Öğle', 'İkindi', 'Akşam']),
    dk(3): PrayerTracker.fullMask,
    dk(4): mask(['Öğle', 'Akşam', 'Yatsı']),
    dk(5): PrayerTracker.fullMask,
    dk(6): mask(['İmsak', 'Akşam', 'Yatsı']),
  };
  final stats = <String, int>{
    for (var i = 0; i < 7; i++)
      PrayerTracker.addDays(today, -i).toIso8601String().substring(0, 10): [
        99,
        33,
        150,
        0,
        66,
        330,
        120,
      ][i],
  };
  return {
    'language_code': lang,
    'is_language_selected': languageSelected,
    'theme_mode': themeMode,
    'background_image': ?background,
    'is_first_launch_showcase_v3': false,
    // İzin açıklama penceresi ekran görüntülerini kapatmasın
    'permissions_primed': true,
    // Yenilikler ve ilk ziyaret ipuçları da (kendi çeşitlerinde açık)
    WhatsNew.seenKey: WhatsNew.version,
    for (final id in _tipIds) FeatureTip.seenKey(id): true,
    'saved_city': 'İstanbul',
    'saved_district': 'Kadıköy',
    'saved_lat': _istanbulLat,
    'saved_lng': _istanbulLng,
    'time_offsets': '{"Yatsı":2}',
    'prayer_log': jsonEncode(log),
    'prayer_log_since': dk(20),
    // Hedefler kartı: 7 gün kazanılmış, 40 gün ilerleme çubuğuyla
    'tracker_badges': jsonEncode({'7': dk(12)}),
    'kaza_Sabah': 12,
    'kaza_Öğle': 8,
    'kaza_İkindi': 5,
    'kaza_Akşam': 3,
    'kaza_Yatsı': 9,
    'kaza_Vitir': 4,
    'kaza_Oruç': 2,
    'selected_dhikr': 'Sübhanallah',
    'dhikr_count_Sübhanallah': 27,
    'dhikr_target_Sübhanallah': 33,
    'custom_dhikrs_list': ['Ya Vedûd'],
    'dhikr_daily_stats': jsonEncode(stats),
    // Bildirim Kontrolü: arka plan görevi 30 saattir çalışmadı (üretici rehberi öne çıkar)
    'last_headless_run': today
        .subtract(const Duration(hours: 50))
        .millisecondsSinceEpoch,
    ...extra,
  };
}

/// Süren hatim: 120. sayfa, bugün 8 sayfa okunmuş, 38 gün sonra bitecek; bir
/// hatim daha önce tamamlanmış
Map<String, Object> _hatimPrefs() {
  final today = PrayerTracker.day(DateTime.now());
  return {
    HatimService.planKey: HatimPlan(
      start: PrayerTracker.addDays(today, -20),
      target: PrayerTracker.addDays(today, 38),
      position: 120,
      log: {PrayerTracker.dateKey(today): 8},
    ).encode(),
    HatimService.countKey: 1,
  };
}

/// Bildirim Kontrolü: kurulu ezanlar (bugün ve yarın öğle, akşam, yatsı)
List<Map<String, Object>> _pendingEzans() => [
  for (final day in [0, 1])
    for (final vakit in [2, 4, 5])
      {
        'id': PrayerRefreshService.alarmId(
          PrayerTracker.addDays(DateTime.now(), day),
          vakit,
        ),
        'title': '',
        'body': '',
        'payload': '',
      },
];

/// Tam zamanlı alarm izni (false: ana ekranda alarm izni uyarısı)
bool _exactAllowed = true;

/// Sahte GPS konumu (pazarlamada o dilin şehri)
var _gps = (lat: _istanbulLat, lng: _istanbulLng);

/// Pazarlama: dil başına şehir, ilçe, koordinat (gömülü listeden), saat dilimi
typedef _City = (String, String?, double, double, String);
const Map<String, _City> _marketingCities = {
  'tr': ('İstanbul', 'Kadıköy', 40.9788, 29.0827, 'Europe/Istanbul'),
  'en': ('London', null, 51.5085, -0.1257, 'Europe/London'),
  'de': ('Köln', null, 50.9333, 6.95, 'Europe/Berlin'),
  'fr': ('Paris', null, 48.8534, 2.3488, 'Europe/Paris'),
  'ar': ('İstanbul', 'Fatih', 41.0175, 28.9405, 'Europe/Istanbul'),
};

/// Pazarlama ana ekranı: o dilin şehri ve vakitleri; günün ayeti uygulamanın
/// dua kitaplığındaki Bakara 201 (dile göre meal), hadis uygulamanın yedeği
FakeHomeViewModel _marketingVm(String lang, _City c, Dua ayah) {
  const hadith = {
    'tr': 'Ameller niyetlere göredir.',
    'en': 'Actions are judged by intentions.',
    'de': 'Taten werden nach Absichten beurteilt.',
    'fr': 'Les actes ne valent que par les intentions.',
    'ar': 'إِنَّمَا الأَعْمَالُ بِالنِّيَّاتِ',
  };
  final (city, district, lat, lng, _) = c;
  return _homeVm(lang, times: PrayerTimeService().calculate(lat, lng))
    ..city = city
    ..district = district
    ..dailyAyah = AyahModel(
      number: 208,
      surahName: 'سُورَةُ البَقَرَةِ',
      numberInSurah: 201,
      arabicText: ayah.arabic,
      translatedText: ayah.meaningFor(lang) ?? ayah.arabic,
    )
    ..dailyHadith = HadithModel(
      content: hadith[lang],
      source: lang == 'tr' ? 'Buhârî' : 'Bukhari',
    );
}

/// Pazarlama örnek durumu: 17 günlük seri (7 gün hedefi kazanılmış), 30 günde
/// iki eksik vakit, süren hatim, Kur'an'da kaldığın yer
Map<String, Object> _marketingPrefs(_City c) {
  final (city, district, lat, lng, _) = c;
  final today = DateTime.now();
  String dk(int daysAgo) =>
      PrayerTracker.dateKey(PrayerTracker.addDays(today, -daysAgo));
  return {
    'saved_city': city,
    'saved_district': district ?? '',
    'saved_lat': lat,
    'saved_lng': lng,
    'time_offsets': '{}',
    'prayer_log': jsonEncode({
      dk(0): PrayerTracker.bit('İmsak') | PrayerTracker.bit('Öğle'),
      for (var i = 1; i < 30; i++)
        dk(i): switch (i) {
          18 => PrayerTracker.fullMask & ~PrayerTracker.bit('İkindi'),
          23 => PrayerTracker.fullMask & ~PrayerTracker.bit('Yatsı'),
          _ => PrayerTracker.fullMask,
        },
    }),
    'prayer_log_since': dk(29),
    'tracker_badges': jsonEncode({'7': dk(11)}),
    QuranService.lastReadKey: '{"surah":67,"ayah":13}',
    QuranService.bookmarkKey: '{"surah":2,"ayah":255}',
    ..._hatimPrefs(),
  };
}

String? _flutterRoot() {
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) return env;
  // .../flutter/bin/cache/artifacts/engine/<platform>/flutter_tester
  final exe = File(Platform.resolvedExecutable).absolute.path;
  final idx = exe.indexOf(
    '${Platform.pathSeparator}bin${Platform.pathSeparator}cache',
  );
  return idx > 0 ? exe.substring(0, idx) : null;
}

Future<void> _loadFont(String family, List<String> paths) async {
  final loader = FontLoader(family);
  var any = false;
  for (final path in paths) {
    final file = File(path);
    if (!file.existsSync()) continue;
    final bytes = file.readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
    any = true;
  }
  if (any) await loader.load();
}

Future<void> _loadFonts() async {
  // Uygulama teması: pubspec'teki "Poppins" ailesi (400-700) ve Amiri
  await _loadFont('Poppins', [
    for (final w in ['Regular', 'Medium', 'SemiBold', 'Bold'])
      'assets/google_fonts/Poppins-$w.ttf',
  ]);
  await _loadFont('Amiri', ['assets/fonts/amiri/Amiri-Regular.ttf']);
  // Poppins'te Arapça yok: temadaki "sans-serif" yedeği cihazda sistem fontu,
  // testte DejaVu Sans; pazarlamada cihazdaki gibi Noto Naskh Arabic (SDK'da varsa)
  final root = _flutterRoot();
  final naskh =
      '$root/engine/src/flutter/txt/third_party/fonts/NotoNaskhArabic-Regular.ttf';
  await _loadFont('sans-serif', [
    if (_marketingLangs.isNotEmpty && root != null && File(naskh).existsSync())
      naskh
    else ...[
      '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
      '/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf', 'C:/Windows/Fonts/segoeui.ttf', 'C:/Windows/Fonts/segoeuib.ttf',
    ],
  ]);
  // google_fonts aile adları: Poppins_regular, Poppins_500 ...
  const poppins = {
    'regular': 'Regular',
    '500': 'Medium',
    '600': 'SemiBold',
    '700': 'Bold',
  };
  for (final e in poppins.entries) {
    await _loadFont('Poppins_${e.key}', [
      'assets/google_fonts/Poppins-${e.value}.ttf',
    ]);
  }
  if (root == null) return;
  final material = '$root/bin/cache/artifacts/material_fonts';
  await _loadFont('MaterialIcons', ['$material/MaterialIcons-Regular.otf']);
  final roboto = [
    for (final w in ['Regular', 'Medium', 'Bold', 'Light', 'Black', 'Italic'])
      '$material/Roboto-$w.ttf',
  ];
  // Android varsayılanı; pakette olmayan 'Courier' (geri sayım) cihazda Roboto'ya düşer
  await _loadFont('Roboto', roboto);
  await _loadFont('Courier', roboto);
  // Not: aile adı hiç verilmemiş stiller (ör. DropdownButton.style) test
  // motorunda siyah kutu olarak çizilir (cihazda Roboto; Poppins değil).
}

void _mockPlatform() {
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger.setMockMethodCallHandler(
    const MethodChannel('flutter.baseflow.com/geolocator'),
    (call) async {
      switch (call.method) {
        case 'isLocationServiceEnabled':
          return true;
        case 'checkPermission':
        case 'requestPermission':
          return 2; // whileInUse
        case 'getLastKnownPosition':
        case 'getCurrentPosition':
          return {
            'latitude': _gps.lat,
            'longitude': _gps.lng,
            'timestamp': DateTime.now().millisecondsSinceEpoch,
            'accuracy': 10.0,
            'altitude': 0.0,
            'heading': 0.0,
            'speed': 0.0,
            'speed_accuracy': 0.0,
          };
        default:
          return null;
      }
    },
  );
  messenger.setMockMethodCallHandler(
    const MethodChannel('dev.fluttercommunity.plus/package_info'),
    (call) async => {
      'appName': 'Vaktinde',
      'packageName': 'com.mmdigital.vaktinde',
      'version': '1.1.0',
      'buildNumber': '14',
    },
  );
  // MainActivity: İstanbul'un manyetik sapması ve beklenen alan şiddeti (µT);
  // Bildirim Kontrolü için Redmi, pil optimizasyonu açık, Rahatsız Etmeyin öncelikli
  messenger.setMockMethodCallHandler(
    const MethodChannel('vaktinde/device'),
    (call) async => switch (call.method) {
      'geomagnetic' => {'declination': 6.3, 'strength': 47.0},
      'deviceInfo' => {
        'manufacturer': 'Xiaomi',
        'brand': 'Redmi',
        'sdkInt': 34,
        'batteryOptimized': true,
        'interruptionFilter': 2,
        'notificationVolume': 5,
        'alarmVolume': 6,
        'ringerMode': 2,
      },
      'openSettings' => true,
      _ => null,
    },
  );
  // Başlatıcı widget eklemeyi destekler: Ayarlar'da "Ana ekrana widget ekle"
  messenger.setMockMethodCallHandler(
    const MethodChannel('home_widget'),
    (call) async => call.method == 'isRequestPinWidgetSupported' ? true : null,
  );
  // Bildirimler açık; alarm izni [_exactAllowed]; kurulu ezanlar
  AndroidFlutterLocalNotificationsPlugin.registerWith();
  messenger.setMockMethodCallHandler(
    const MethodChannel('dexterous.com/flutter/local_notifications'),
    (call) async => switch (call.method) {
      'canScheduleExactNotifications' => _exactAllowed,
      'areNotificationsEnabled' => true,
      'pendingNotificationRequests' => _pendingEzans(),
      _ => null,
    },
  );
  // Bilinmeyen eklenti kanalları "başarılı, null" döner (reklam, ses, wakelock,
  // güncelleme...); motor kanalları (flutter/...) gerçek motora gider.
  messenger.allMessagesHandler = (channel, handler, message) {
    if (handler != null) return handler(message);
    if (channel.startsWith('flutter/')) {
      return messenger.delegate.send(channel, message);
    }
    if (channel.startsWith('dev.flutter.pigeon.')) {
      return Future.value(
        const StandardMessageCodec().encodeMessage(<Object?>[null]),
      );
    }
    return Future.value(
      const StandardMethodCodec().encodeSuccessEnvelope(null),
    );
  };
}

void _mockCompass({required double heading, required double accuracy}) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockStreamHandler(
        const EventChannel('hemanthraj/flutter_compass'),
        MockStreamHandler.inline(
          onListen: (args, sink) => sink.success([heading, heading, accuracy]),
        ),
      );
}

/// Manyetometre (MainActivity): [µT, doğruluk]; [microTesla] yoksa olay yok
void _mockMagnetic({double? microTesla, int accuracy = 3}) {
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      .setMockStreamHandler(
        const EventChannel('vaktinde/magnetic'),
        MockStreamHandler.inline(
          onListen: (args, sink) {
            if (microTesla != null) sink.success([microTesla, accuracy]);
          },
        ),
      );
}

/// Kıble sekmesinde "Doğru sonuç için" sayfası açılır, çekilir, kapanır
Future<void> _qiblaTipsShot(
  WidgetTester tester,
  String lang,
  String name,
) async {
  _currentScreen = name;
  final loc = lookupAppLocalizations(Locale(lang));
  final info = find.byTooltip(loc.qiblaTipsTitle);
  await tester.ensureVisible(info);
  await tester.tap(info);
  await _settle(tester, steps: 6);
  await _shot(tester, name);
  _navigator(tester).pop();
  await _settle(tester, steps: 6);
}

Future<void> _setViewport(
  WidgetTester tester, {
  double height = 891, // tipik telefon 411x891 dp
  double width = 411,
}) async {
  tester.view.physicalSize = Size(width * _deviceRatio, height * _deviceRatio);
  tester.view.devicePixelRatio = _deviceRatio;
}

/// Zamanlayıcılı/animasyonlu ekranlar yüzünden pumpAndSettle yerine sabit adımlar
Future<void> _settle(WidgetTester tester, {int steps = 8}) async {
  for (var i = 0; i < steps; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  // Varlık (json/görsel) yüklemeleri gerçek asenkron ister
  for (var round = 0; round < 2; round++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    for (var i = 0; i < steps; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }
}

Future<void> _shot(WidgetTester tester, String name) async {
  _currentScreen = name;
  await tester.runAsync(() async {
    try {
      for (final element in find.byType(Image).evaluate()) {
        final image = element.widget as Image;
        try {
          await precacheImage(image.image, element);
        } catch (_) {}
      }
    } catch (_) {
      // Bozuk düzen (yerleşim hatası) ağaç gezintisini de bozabilir
    }
  });
  await tester.pump(const Duration(milliseconds: 50));
  final boundary =
      _rootKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final ui.Image image = await boundary.toImage(pixelRatio: _outRatio);
    final data = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    final file = File('$_outDir/$name.png');
    file.parent.createSync(recursive: true);
    file.writeAsBytesSync(data!.buffer.asUint8List());
  });
  if (_checkBars) _checkSystemBars(name);
}

// --- Uçtan uca: içerik sistem çubuklarının altına uzanır (Android 15+ ve
// MainActivity.enableEdgeToEdge), boşluğu MediaQuery.padding bırakır.
// Tipik değerler: durum çubuğu 24 dp, 3 tuşlu gezinme çubuğu 48 dp.
const double _statusBarDp = 24;
const double _navBarDp = 48;

/// Açıkken her görüntüde çubukların altında kalan içerik `_errors.txt`'ye yazılır
bool _checkBars = false;

void _setSystemBars(
  WidgetTester tester, {
  double top = _statusBarDp,
  double bottom = _navBarDp,
}) {
  final bars = FakeViewPadding(
    top: top * _deviceRatio,
    bottom: bottom * _deviceRatio,
  );
  tester.view.padding = bars;
  tester.view.viewPadding = bars;
}

/// Çubuk altında kalmaması gerekenler: yazı/simge ve dokunulan ögeler
/// (zemin, görsel, renk serbest)
bool _isBarSensitive(Widget w) =>
    w is RichText ||
    w is EditableText ||
    w is InkResponse ||
    w is Switch ||
    w is Checkbox ||
    w is Radio;

/// Ögenin görünen kısmı (kök kutuya göre, ata kırpmaları uygulanmış); yoksa null
Rect? _visibleRect(RenderBox box, RenderBox root) {
  var rect = MatrixUtils.transformRect(
    box.getTransformTo(root),
    Offset.zero & box.size,
  );
  RenderObject child = box;
  RenderObject? parent = box.parent;
  while (parent != null && child != root) {
    if (parent is RenderOpacity && parent.opacity == 0) return null;
    final clip = parent.describeApproximatePaintClip(child);
    if (clip != null) {
      rect = rect.intersect(
        MatrixUtils.transformRect(parent.getTransformTo(root), clip),
      );
    }
    if (rect.width <= 0 || rect.height <= 0) return null;
    child = parent;
    parent = parent.parent;
  }
  return rect;
}

/// Kaydırınca çubuğun altından çıkabilen liste içeriği serbest (uçtan uca olağan)
bool _canScrollOut(Element element, double overlap, {required bool bottom}) {
  var out = false;
  element.visitAncestorElements((ancestor) {
    if (ancestor is! StatefulElement || ancestor.state is! ScrollableState) {
      return true;
    }
    final position = (ancestor.state as ScrollableState).position;
    if (position.axis != Axis.vertical) return true;
    out = (bottom ? position.extentAfter : position.extentBefore) >= overlap;
    return false;
  });
  return out;
}

String _describeContent(Element element) {
  final widget = element.widget;
  if (widget is RichText) {
    final text = widget.text.toPlainText().trim();
    final runes = text.runes.toList();
    // Material simgeleri Unicode özel kullanım alanlarında
    final rune = runes.length == 1 ? runes.first : 0;
    if ((rune >= 0xE000 && rune <= 0xF8FF) || rune >= 0xF0000) return 'simge';
    return '"${text.length > 40 ? '${text.substring(0, 40)}…' : text}"';
  }
  String? inner;
  void visit(Element e) {
    if (inner != null) return;
    if (e.widget is RichText) {
      inner = _describeContent(e);
    } else {
      e.visitChildren(visit);
    }
  }

  element.visitChildren(visit);
  return '${widget.runtimeType}${inner == null ? '' : ' $inner'}';
}

/// Durum/gezinme çubuğunun altında kalan yazı, simge ve dokunulan ögeler
void _checkSystemBars(String name) {
  final root = _rootKey.currentContext!.findRenderObject()! as RenderBox;
  final size = root.size;
  final bands = <(String, Rect)>[
    ('durum çubuğu', Rect.fromLTRB(0, 0, size.width, _statusBarDp)),
    (
      'gezinme çubuğu',
      Rect.fromLTRB(0, size.height - _navBarDp, size.width, size.height),
    ),
  ];
  for (final element in find.byWidgetPredicate(_isBarSensitive).evaluate()) {
    final box = element.renderObject;
    if (box is! RenderBox || !box.attached || !box.hasSize) continue;
    final rect = _visibleRect(box, root);
    if (rect == null) continue;
    for (final (label, band) in bands) {
      final overlap = rect.intersect(band);
      if (overlap.width < 1 || overlap.height < 1) continue;
      if (_canScrollOut(element, overlap.height, bottom: band.top > 0)) {
        continue;
      }
      _errors.add(
        '[$name] $label altında: ${_describeContent(element)} '
        '(${rect.top.toStringAsFixed(0)}-${rect.bottom.toStringAsFixed(0)} dp)',
      );
    }
  }
}

/// Ekranlardaki çerçeve hataları (taşma, yerleşim) düzeneği durdurmaz;
/// ekran adıyla `_errors.txt` dosyasına yazılır (denetim girdisi).
final List<String> _errors = [];
String _currentScreen = '';

Future<void> _run(WidgetTester tester, Future<void> Function() body) async {
  await _setViewport(tester);
  final original = FlutterError.onError;
  FlutterError.onError = (details) {
    final text = details.exceptionAsString().trim().split('\n').first;
    final widget = details.informationCollector == null
        ? ''
        : details.informationCollector!()
              .map((n) => n.toString())
              .firstWhere((t) => t.contains('file:///'), orElse: () => '')
              .replaceAll(RegExp(r'.*/lib/'), 'lib/');
    _errors.add('[$_currentScreen] $text ${widget.trim()}');
  };
  // Testlerde gölgeler kalın siyah çerçeve olarak çizilir; gerçek gölge görünsün
  debugDisableShadows = false;
  try {
    await body();
  } finally {
    debugDisableShadows = true;
    FlutterError.onError = original;
    tester.view.reset();
  }
}

Future<void> _pumpApp(
  WidgetTester tester, {
  required String lang,
  required HomeViewModel homeVm,
  int themeMode = 1,
  bool languageSelected = true,
  String? background,
  Map<String, Object> extraPrefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(
    _prefs(
      lang: lang,
      languageSelected: languageSelected,
      themeMode: themeMode,
      background: background,
      extra: extraPrefs,
    ),
  );
  await tester.pumpWidget(
    RepaintBoundary(
      key: _rootKey,
      child: MultiProvider(
        providers: [
          // lazy: false → okunmasa da (dil seçimi ekranı) dispose edilir, gece
          // yarısı zamanlayıcısı açık kalmaz
          ChangeNotifierProvider<HomeViewModel>(
            create: (_) => homeVm,
            lazy: false,
          ),
          ChangeNotifierProvider(create: (_) => LanguageProvider()),
          ChangeNotifierProvider(create: (_) => ThemeProvider()),
          ChangeNotifierProvider(create: (_) => ZikirViewModel()),
        ],
        child: const MyApp(),
      ),
    ),
  );
  await _settle(tester);
}

NavigatorState _navigator(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first);

Future<void> _openRoute(
  WidgetTester tester,
  String name,
  Widget page, {
  double? tallHeight,
}) async {
  _currentScreen = name;
  _navigator(tester).push(MaterialPageRoute<void>(builder: (_) => page));
  await _settle(tester, steps: 10);
  await _shotWithFull(tester, name, tallHeight);
  _navigator(tester).pop();
  await _settle(tester, steps: 6);
}

/// [name] görüntüsü; [tallHeight] verilirse aynı genişlikte uzun görünümü de
Future<void> _shotWithFull(
  WidgetTester tester,
  String name,
  double? tallHeight,
) async {
  await _shot(tester, name);
  if (tallHeight == null) return;
  final size = tester.view.physicalSize / tester.view.devicePixelRatio;
  await _setViewport(tester, width: size.width, height: tallHeight);
  await _settle(tester, steps: 4);
  await _shot(tester, '${name}_full');
  await _setViewport(tester, width: size.width, height: size.height);
  await _settle(tester, steps: 2);
}

/// Namaz Hocası: dört sekme ve kılınışta vitir ([tallHeight] verilirse her
/// birinin uzun görünümü de)
Future<void> _prayerGuideShots(
  WidgetTester tester,
  String lang,
  String name, {
  double? tallHeight,
}) async {
  final loc = lookupAppLocalizations(Locale(lang));
  final guide = (await tester.runAsync(PrayerGuide.load))!;
  _currentScreen = '${name}_wudu';
  _navigator(
    tester,
  ).push(MaterialPageRoute<void>(builder: (_) => const PrayerGuideView()));
  await _settle(tester, steps: 10);

  Future<void> shot(String part) async {
    await _shot(tester, '${name}_$part');
    if (tallHeight == null) return;
    await _setViewport(tester, height: tallHeight);
    await _settle(tester, steps: 4);
    await _shot(tester, '${name}_${part}_full');
    await _setViewport(tester);
    await _settle(tester, steps: 2);
  }

  for (final (part, tab) in [
    ('wudu', loc.prayerGuideTabWudu),
    ('fards', loc.prayerGuideTabFards),
    ('rakats', loc.prayerGuideTabRakats),
    ('steps', loc.prayerGuideTabSteps),
  ]) {
    _currentScreen = '${name}_$part';
    await tester.tap(find.text(tab));
    await _settle(tester, steps: 6);
    await shot(part);
  }
  _currentScreen = '${name}_witr';
  await tester.tap(find.text(guide.methods.last.titleFor(lang)));
  await _settle(tester, steps: 4);
  await shot('witr');
  _navigator(tester).pop();
  await _settle(tester, steps: 6);
}

/// Ayarlar'ın alt sayfaları: Bildirim Ayarları, Gizlilik ve Reklamlar (AB/EEA
/// görünümü: reklam gizlilik satırı da) ve Görünüm penceresi; [tallHeight]
/// verilirse uzun görünümleri de (genişlik korunur)
Future<void> _settingsPagesShots(
  WidgetTester tester,
  String lang,
  String prefix, {
  String suffix = '',
  double? tallHeight,
}) async {
  await _openRoute(
    tester,
    '${prefix}_56_notification_settings$suffix',
    const NotificationSettingsView(),
    tallHeight: tallHeight,
  );
  AdConsent.privacyOptionsRequired.value = true;
  try {
    await _openRoute(
      tester,
      '${prefix}_57_privacy_ads$suffix',
      const PrivacyAdsView(),
    );
  } finally {
    AdConsent.privacyOptionsRequired.value = false;
  }
  final name = '${prefix}_58_appearance_sheet$suffix';
  _navigator(
    tester,
  ).push(MaterialPageRoute<void>(builder: (_) => const SettingsView()));
  await _settle(tester, steps: 10);
  _currentScreen = name;
  await tester.tap(
    find.text(lookupAppLocalizations(Locale(lang)).appearanceSettings),
  );
  await _settle(tester, steps: 6);
  await _shotWithFull(tester, name, tallHeight);
  for (var i = 0; i < 2; i++) {
    _navigator(tester).pop();
    await _settle(tester, steps: 6);
  }
}

/// Kaza Takibi > "Kaza hesapla": değerler girilmiş sayfanın başı ve sonu
/// (ekleme düğmesi)
Future<void> _kazaCalcShots(
  WidgetTester tester,
  String lang,
  String name,
) async {
  _currentScreen = name;
  final loc = lookupAppLocalizations(Locale(lang));
  _navigator(tester).push(
    MaterialPageRoute<void>(
      builder: (_) => const PrayerTrackerView(initialTab: TrackerTab.kaza),
    ),
  );
  await _settle(tester, steps: 10);
  await tester.ensureVisible(find.text(loc.kazaCalcTitle));
  await tester.tap(find.text(loc.kazaCalcTitle));
  await _settle(tester, steps: 6);
  Finder inSheet(Finder f) =>
      find.descendant(of: find.byType(BottomSheet), matching: f);
  // 2 yıl 3 ay, ayda 6 özel gün, 1 Ramazan
  final plus = inSheet(find.byIcon(Icons.add));
  for (final i in [0, 0, 1, 1, 1, 2, 2, 2, 2, 2, 2, 3]) {
    await tester.ensureVisible(plus.at(i));
    await tester.pump();
    await tester.tap(plus.at(i));
    await tester.pump();
  }
  await tester.ensureVisible(inSheet(find.text(loc.kazaCalcTitle)));
  await _settle(tester, steps: 4);
  await _shot(tester, name);
  await tester.ensureVisible(inSheet(find.text(loc.kazaCalcAdd)));
  await _settle(tester, steps: 4);
  await _shot(tester, '${name}_end');
  _navigator(tester).pop();
  await _settle(tester, steps: 6);
  _navigator(tester).pop();
  await _settle(tester, steps: 6);
}

Future<void> _tapTab(WidgetTester tester, MainTab tab) async {
  _currentScreen = 'tab ${tab.name}';
  await tester.tap(find.byType(NavigationDestination).at(tab.index));
  await _settle(tester, steps: 6);
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  final noOutput = _outDir == null || _outDir!.isEmpty;
  // Pazarlama istenince düzeneğin diğer çeşitleri atlanır
  final skip = noOutput || _marketingLangs.isNotEmpty;

  setUpAll(() async {
    if (noOutput) return;
    GoogleFonts.config.allowRuntimeFetching = false;
    await _loadFonts();
    // Uygulama boyu önbelleklenen Future ilk testin sahte zaman bölgesinde
    // oluşursa sonraki testlerde hiç tamamlanmaz; gerçek bölgede önceden yüklenir
    await loadRamadanCalendar();
    await DiniGunlerService.loadResmiGunler();
    for (final lang in ['tr', 'ar']) {
      await rootBundle.loadString('assets/data/greetings_$lang.json');
    }
    // %200 çeşitleri Dualar, Namaz Hocası ve Kur'an listesini her dilde açar
    await DuaLibrary.load();
    await PrayerGuide.load();
    await rootBundle.loadString(QuranService.surahsAsset);
    await HatimService.loadPages();
    await LocationCatalog.load();
    // Hatim hatırlatması (uygulamada NotificationService.init kurar)
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Europe/Istanbul'));
  });

  setUp(() {
    _mockPlatform();
    _mockCompass(heading: 120, accuracy: 5);
    _mockMagnetic();
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding
            .instance
            .defaultBinaryMessenger
            .allMessagesHandler =
        null;
  });

  tearDownAll(() {
    if (noOutput) return;
    File(
      '$_outDir/_errors.txt',
    ).writeAsStringSync('${_errors.toSet().join('\n')}\n');
  });

  testWidgets('tr açık tema: tüm ekranlar', skip: skip, variant: _android, (
    tester,
  ) async {
    await _run(tester, () async {
      // Dil seçimi
      _currentScreen = 'tr_01_onboarding_language';
      await _pumpApp(
        tester,
        lang: 'tr',
        homeVm: _homeVm('tr'),
        languageSelected: false,
      );
      await _shot(tester, 'tr_01_onboarding_language');
      await _finish(tester);

      _currentScreen = 'tr_10_home';
      await _pumpApp(tester, lang: 'tr', homeVm: _homeVm('tr'));
      await _shot(tester, 'tr_10_home');
      await _setViewport(tester, height: 1500);
      await _settle(tester, steps: 4);
      await _shot(tester, 'tr_11_home_full');
      await _setViewport(tester);
      await _settle(tester, steps: 2);
      final loc = lookupAppLocalizations(const Locale('tr'));

      // Izgarada Öğle'ye dokununca o vaktin alarm sayfası
      _currentScreen = 'tr_16_home_alarm_sheet';
      await tester.tap(
        find.descendant(
          of: find.byType(PrayerTimesGrid),
          matching: find.text(loc.ogle),
        ),
      );
      await _settle(tester);
      await _shot(tester, 'tr_16_home_alarm_sheet');
      _navigator(tester).pop();
      await _settle(tester, steps: 6);

      // Alarmlar sekmesi + açılmış Öğle kartı
      await tester.tap(find.text('Alarmlar'));
      await _settle(tester);
      await _shot(tester, 'tr_12_home_alarms');
      await tester.tap(find.text(loc.ogle).last);
      await _settle(tester);
      await _shot(tester, 'tr_13_home_alarms_expanded');
      await tester.tap(find.text('Vakitler'));
      await _settle(tester);

      await _tapTab(tester, MainTab.quran);
      await _shot(tester, 'tr_64_quran_tab');
      await _tapTab(tester, MainTab.qibla);
      await _shot(tester, 'tr_20_qibla');
      await _qiblaTipsShot(tester, 'tr', 'tr_22_qibla_tips');
      await _tapTab(tester, MainTab.zikir);
      await _shot(tester, 'tr_30_zikirmatik');
      await _tapTab(tester, MainTab.tools);
      await _shot(tester, 'tr_40_tools');

      await _openRoute(
        tester,
        'tr_50_settings',
        const SettingsView(),
        tallHeight: 1250,
      );
      await _settingsPagesShots(tester, 'tr', 'tr');
      await _openRoute(tester, 'tr_41_imsakiye', const ImsakiyeView());
      await _openRoute(
        tester,
        'tr_42_zakat',
        const ZakatView(),
        tallHeight: 2400,
      );
      await _openRoute(tester, 'tr_43_esmaul_husna', const EsmaulHusnaView());
      await _openRoute(
        tester,
        'tr_44_friday_messages',
        const FridayMessagesView(),
      );
      await _openRoute(
        tester,
        'tr_45_religious_days',
        const ReligiousDaysView(),
      );
      await _openRoute(
        tester,
        'tr_46_missed_prayers',
        const PrayerTrackerView(initialTab: TrackerTab.kaza),
        tallHeight: 1250,
      );
      await _kazaCalcShots(tester, 'tr', 'tr_46_kaza_calc');
      await _openRoute(
        tester,
        'tr_47_prayer_tracker',
        const PrayerTrackerView(),
        tallHeight: 1400,
      );
      await _openRoute(tester, 'tr_51_time_adjust', const TimeAdjustView());
      await _openRoute(
        tester,
        'tr_53_notification_health',
        const NotificationHealthView(),
        tallHeight: 2300,
      );
      await _openRoute(
        tester,
        'tr_32_dhikr_stats',
        const DhikrStatsView(),
        tallHeight: 1300,
      );
      await _openRoute(
        tester,
        'tr_33_zikir_settings',
        const ZikirSettingsView(),
      );
      await _finish(tester);
    });
  });

  // Ayrı test: uzun Arapça zikirler ListTile yerleşimini bozabiliyor
  testWidgets('tr: zikir listesi', skip: skip, variant: _android, (
    tester,
  ) async {
    await _run(tester, () async {
      await _pumpApp(tester, lang: 'tr', homeVm: _homeVm('tr'));
      await _openRoute(tester, 'tr_31_dhikr_list', const DhikrListView());
      await _finish(tester);
    });
  });

  // Zikirmatik tur kipi: yeni turun başında (hedefe ulaşıldı) ve klasik
  // tesbihte tur; ayarların Sayma bölümü (tur kipi, ses tuşları)
  for (final lang in ['tr', 'ar']) {
    testWidgets(
      '$lang: zikirmatik tur kipi ve ayarlar',
      skip: skip,
      variant: _android,
      (tester) async {
        await _run(tester, () async {
          for (final (mode, name) in [(0, 'modern'), (1, 'classic')]) {
            _currentScreen = '${lang}_34_zikir_round_$name';
            await _pumpApp(
              tester,
              lang: lang,
              homeVm: _homeVm(lang),
              extraPrefs: {
                'zikir_view_mode': mode,
                ZikirViewModel.roundModeKey: true,
                ZikirViewModel.volumeKeysKey: true,
                'dhikr_count_Sübhanallah': mode == 0 ? 0 : 12,
                '${ZikirViewModel.roundPrefix}Sübhanallah': 3,
              },
            );
            await _tapTab(tester, MainTab.zikir);
            await _shot(tester, '${lang}_34_zikir_round_$name');
            await _finish(tester);
          }
          await _pumpApp(
            tester,
            lang: lang,
            homeVm: _homeVm(lang),
            extraPrefs: {
              ZikirViewModel.roundModeKey: true,
              ZikirViewModel.volumeKeysKey: true,
            },
          );
          await _openRoute(
            tester,
            '${lang}_35_zikir_settings_counting',
            const ZikirSettingsView(),
            tallHeight: 1100,
          );
          await _finish(tester);
        });
      },
    );
  }

  // Dini günler: "Tebrik gönder" sayfası + paylaşılan resim kartı (1080x1350)
  for (final lang in ['tr', 'ar']) {
    testWidgets(
      '$lang: tebrik mesajları ve paylaşım kartı',
      skip: skip,
      variant: _android,
      (tester) async {
        await _run(tester, () async {
          await _pumpApp(tester, lang: lang, homeVm: _homeVm(lang));
          final loc = lookupAppLocalizations(Locale(lang));
          _currentScreen = '${lang}_45b_greetings';
          _navigator(tester).push(
            MaterialPageRoute<void>(builder: (_) => const ReligiousDaysView()),
          );
          await _settle(tester, steps: 10);
          // Yılın kalan günü yoksa (Aralık sonu) sıradaki gün sonraki yılda
          if (find.text(loc.sendGreeting).evaluate().isEmpty) {
            await tester.tap(find.byTooltip(loc.nextYear));
            await _settle(tester);
          }
          final button = find.text(loc.sendGreeting).first;
          await tester.ensureVisible(button);
          await tester.tap(button);
          await _settle(tester, steps: 10);
          await _shot(tester, '${lang}_45b_greetings');
          _navigator(tester).pop();
          await _settle(tester, steps: 6);
          _navigator(tester).pop();
          await _settle(tester, steps: 6);

          final greetings =
              jsonDecode(
                    File('assets/data/greetings_$lang.json').readAsStringSync(),
                  )
                  as Map<String, dynamic>;
          await _openRoute(
            tester,
            '${lang}_45c_share_card',
            Scaffold(
              body: Center(
                child: ShareCard(
                  title: loc.regaipKandili,
                  message: (greetings['regaipKandili'] as List).first as String,
                  footer: loc.shareCardFooter,
                ),
              ),
            ),
          );
          await _finish(tester);
        });
      },
    );
  }

  testWidgets(
    'tr: dolu ana ekran (kerahat, takip) + büyük yazı',
    skip: skip,
    variant: _android,
    (tester) async {
      await _run(tester, () async {
        final busy = _busyTimes();
        if (busy != null) {
          _currentScreen = 'tr_14_home_busy_full';
          await _pumpApp(
            tester,
            lang: 'tr',
            homeVm: _homeVm('tr', times: busy),
          );
          await _setViewport(tester, height: 1500);
          await _settle(tester, steps: 4);
          await _shot(tester, 'tr_14_home_busy_full');
          await _setViewport(tester);
          await _finish(tester);
        }

        // Erişilebilirlik: sistem yazı boyutu %130
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        try {
          _currentScreen = 'tr_15_home_text130';
          await _pumpApp(tester, lang: 'tr', homeVm: _homeVm('tr'));
          await _shot(tester, 'tr_15_home_text130');
          await _tapTab(tester, MainTab.tools);
          await _shot(tester, 'tr_48_tools_text130');
          await _openRoute(
            tester,
            'tr_52_settings_text130',
            const SettingsView(),
          );
          await _openRoute(
            tester,
            'tr_54_notification_health_text130',
            const NotificationHealthView(),
            tallHeight: 2800,
          );
          await _finish(tester);
        } finally {
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        }
      });
    },
  );

  // Erişilebilirlik: sistem yazı boyutu %200 (Android 14 en büyük yazı; testte
  // doğrusal, cihazdakinden sert): ana ekranlar taşmadan, kırpılmadan çizilmeli
  for (final lang in ['tr', 'de', 'ar']) {
    testWidgets('$lang %200: ana ekranlar', skip: skip, variant: _android, (
      tester,
    ) async {
      await _run(tester, () async {
        tester.platformDispatcher.textScaleFactorTestValue = 2.0;
        try {
          final loc = lookupAppLocalizations(Locale(lang));
          final p = '${lang}_200';
          _currentScreen = '${p}_10_home';
          await _pumpApp(tester, lang: lang, homeVm: _homeVm(lang));
          await _shot(tester, '${p}_10_home');
          await _setViewport(tester, height: 2600);
          await _settle(tester, steps: 4);
          await _shot(tester, '${p}_11_home_full');
          await _setViewport(tester);
          await _settle(tester, steps: 2);
          // Alarmlar sekmesi + açılmış Öğle kartı
          await tester.tap(find.text(loc.tabAlarms));
          await _settle(tester);
          await _shot(tester, '${p}_12_home_alarms');
          await tester.tap(find.text(loc.ogle).last);
          await _settle(tester);
          await _setViewport(tester, height: 2600);
          await _settle(tester, steps: 4);
          await _shot(tester, '${p}_13_home_alarms_expanded');
          await _setViewport(tester);
          await _settle(tester, steps: 2);
          await tester.tap(find.text(loc.tabTimes));
          await _settle(tester);

          await _tapTab(tester, MainTab.quran);
          await _shot(tester, '${p}_64_quran_tab');
          await _tapTab(tester, MainTab.qibla);
          await _shot(tester, '${p}_20_qibla');
          await _setViewport(tester, height: 1800);
          await _settle(tester, steps: 4);
          await _shot(tester, '${p}_21_qibla_full');
          await _setViewport(tester);
          await _settle(tester, steps: 2);
          await _tapTab(tester, MainTab.zikir);
          await _shot(tester, '${p}_30_zikirmatik');
          await _tapTab(tester, MainTab.tools);
          await _setViewport(tester, height: 2600);
          await _settle(tester, steps: 4);
          await _shot(tester, '${p}_40_tools_full');
          // Küçük telefon: tek sütun; Namaz Takibi'nin hedefler kartı
          await _setViewport(tester, width: 320, height: 3600);
          await _settle(tester, steps: 4);
          await _shot(tester, '${p}_49_tools_320_full');
          await _openRoute(
            tester,
            '${p}_47_tracker_320_full',
            const PrayerTrackerView(),
          );
          await _setViewport(tester);
          await _settle(tester, steps: 2);

          await _openRoute(
            tester,
            '${p}_50_settings',
            const SettingsView(),
            tallHeight: 3600,
          );
          await _settingsPagesShots(tester, lang, p, tallHeight: 2600);
          await _openRoute(
            tester,
            '${p}_47_prayer_tracker',
            const PrayerTrackerView(),
            tallHeight: 2600,
          );
          await _openRoute(
            tester,
            '${p}_41_imsakiye',
            const ImsakiyeView(),
            tallHeight: 2000,
          );
          await _openRoute(
            tester,
            '${p}_46_missed_prayers',
            const PrayerTrackerView(initialTab: TrackerTab.kaza),
            tallHeight: 2600,
          );
          await _kazaCalcShots(tester, lang, '${p}_46_kaza_calc');
          await _openRoute(
            tester,
            '${p}_60_duas',
            const DuasView(),
            tallHeight: 3000,
          );
          await _prayerGuideShots(tester, lang, '${p}_66_prayer_guide');
          await _openRoute(tester, '${p}_65_quran', const QuranView());
          await _finish(tester);
        } finally {
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        }
      });
    });
  }

  testWidgets('tr: kıble kalibrasyon uyarısı', skip: skip, variant: _android, (
    tester,
  ) async {
    await _run(tester, () async {
      _mockCompass(heading: 150, accuracy: -1);
      await _pumpApp(tester, lang: 'tr', homeVm: _homeVm('tr'));
      await _tapTab(tester, MainTab.qibla);
      // Uyarı 2 sn süren zayıf doğrulukta açılır
      await tester.pump(const Duration(seconds: 2));
      await _settle(tester, steps: 2);
      await _shot(tester, 'tr_21_qibla_calibration');
      await _finish(tester);
    });
  });

  // Konum sayfası: internetsiz liste (kök, il, ilçe, ülke) ve arama
  testWidgets('tr: konum seçimi', skip: skip, variant: _android, (
    tester,
  ) async {
    await _run(tester, () async {
      final loc = lookupAppLocalizations(const Locale('tr'));
      await _pumpApp(tester, lang: 'tr', homeVm: _homeVm('tr'));
      await tester.tap(find.byTooltip(loc.changeLocation));
      await _settle(tester, steps: 6);
      await _shot(tester, 'tr_17_location_root');
      await tester.tap(find.text(loc.countryTurkey));
      await _settle(tester, steps: 4);
      await _shot(tester, 'tr_17_location_provinces');
      await tester.tap(find.text('Ankara'));
      await _settle(tester, steps: 4);
      await _shot(tester, 'tr_17_location_districts');
      await tester.tap(find.byType(BackButtonIcon));
      await _settle(tester, steps: 2);
      await tester.tap(find.byType(BackButtonIcon));
      await _settle(tester, steps: 2);
      await tester.tap(find.text(loc.countryGermany));
      await _settle(tester, steps: 4);
      await _shot(tester, 'tr_17_location_country');
      await tester.enterText(find.byType(TextField), 'yenişehir');
      await _settle(tester, steps: 4);
      await _shot(tester, 'tr_17_location_search');
      await _finish(tester);
    });
  });

  testWidgets('tr: kıble manyetik parazit', skip: skip, variant: _android, (
    tester,
  ) async {
    await _run(tester, () async {
      // Beklenen 47 µT, ölçülen 95 µT (mıknatıslı kılıf): 1,5 sn sonra uyarı
      _mockMagnetic(microTesla: 95);
      await _pumpApp(tester, lang: 'tr', homeVm: _homeVm('tr'));
      await _tapTab(tester, MainTab.qibla);
      await tester.pump(const Duration(seconds: 2));
      await _settle(tester, steps: 2);
      await _shot(tester, 'tr_23_qibla_interference');
      await _finish(tester);
    });
  });

  testWidgets('tr koyu tema', skip: skip, variant: _android, (tester) async {
    await _run(tester, () async {
      _currentScreen = 'tr_dark_10_home';
      await _pumpApp(tester, lang: 'tr', homeVm: _homeVm('tr'), themeMode: 2);
      await _shot(tester, 'tr_dark_10_home');
      await _setViewport(tester, height: 1500);
      await _settle(tester, steps: 4);
      await _shot(tester, 'tr_dark_11_home_full');
      await _setViewport(tester);
      await _settle(tester, steps: 2);
      await tester.tap(find.text('Alarmlar'));
      await _settle(tester);
      await _shot(tester, 'tr_dark_12_home_alarms');
      await tester.tap(find.text('Vakitler'));
      await _settle(tester);
      await _tapTab(tester, MainTab.quran);
      await _shot(tester, 'tr_dark_64_quran_tab');
      await _tapTab(tester, MainTab.qibla);
      await _shot(tester, 'tr_dark_20_qibla');
      await _qiblaTipsShot(tester, 'tr', 'tr_dark_22_qibla_tips');
      await _tapTab(tester, MainTab.zikir);
      await _shot(tester, 'tr_dark_30_zikirmatik');
      await _tapTab(tester, MainTab.tools);
      await _shot(tester, 'tr_dark_40_tools');
      await _openRoute(tester, 'tr_dark_50_settings', const SettingsView());
      await _settingsPagesShots(tester, 'tr', 'tr_dark');
      await _openRoute(
        tester,
        'tr_dark_53_notification_health',
        const NotificationHealthView(),
        tallHeight: 2300,
      );
      await _openRoute(
        tester,
        'tr_dark_47_prayer_tracker',
        const PrayerTrackerView(),
      );
      await _openRoute(tester, 'tr_dark_41_imsakiye', const ImsakiyeView());
      await _openRoute(tester, 'tr_dark_42_zakat', const ZakatView());
      await _openRoute(
        tester,
        'tr_dark_46_missed_prayers',
        const PrayerTrackerView(initialTab: TrackerTab.kaza),
      );
      await _finish(tester);
    });
  });

  // Sade arka planlar (koyu zümrüt, açık kum): ana ekran ve Araçlar okunur
  testWidgets('tr sade arka plan', skip: skip, variant: _android, (
    tester,
  ) async {
    await _run(tester, () async {
      for (final (name, background) in [
        ('tr_plain_dark', 'bg_plain1.webp'),
        ('tr_plain_light', 'bg_plain3.webp'),
      ]) {
        _currentScreen = '${name}_10_home';
        await _pumpApp(
          tester,
          lang: 'tr',
          homeVm: _homeVm('tr'),
          background: background,
        );
        await _shot(tester, '${name}_10_home');
        await _tapTab(tester, MainTab.tools);
        await _shot(tester, '${name}_40_tools');
        await _finish(tester);
      }
    });
  });

  testWidgets('tr arka plan görseli', skip: skip, variant: _android, (
    tester,
  ) async {
    await _run(tester, () async {
      _currentScreen = 'tr_bg_10_home';
      await _pumpApp(
        tester,
        lang: 'tr',
        homeVm: _homeVm('tr'),
        background: 'bg_mosque2.webp',
      );
      await _shot(tester, 'tr_bg_10_home');
      await _setViewport(tester, height: 1500);
      await _settle(tester, steps: 4);
      await _shot(tester, 'tr_bg_11_home_full');
      await _setViewport(tester);
      await _settle(tester, steps: 2);
      await _tapTab(tester, MainTab.quran);
      await _shot(tester, 'tr_bg_64_quran_tab');
      await _tapTab(tester, MainTab.qibla);
      await _shot(tester, 'tr_bg_20_qibla');
      await _tapTab(tester, MainTab.zikir);
      await _shot(tester, 'tr_bg_30_zikirmatik');
      await _tapTab(tester, MainTab.tools);
      await _shot(tester, 'tr_bg_40_tools');
      await _openRoute(tester, 'tr_bg_50_settings', const SettingsView());
      await _openRoute(
        tester,
        'tr_bg_53_notification_health',
        const NotificationHealthView(),
        tallHeight: 2300,
      );
      await _openRoute(tester, 'tr_bg_41_imsakiye', const ImsakiyeView());
      await _openRoute(
        tester,
        'tr_bg_47_prayer_tracker',
        const PrayerTrackerView(),
        tallHeight: 1500,
      );
      await _openRoute(
        tester,
        'tr_bg_46_missed_prayers',
        const PrayerTrackerView(initialTab: TrackerTab.kaza),
      );
      await _finish(tester);
    });
  });

  // Uçtan uca: durum çubuğu 24 dp + 3 tuşlu gezinme 48 dp. Çubuk altında kalan
  // yazı/simge/dokunulan öge `_errors.txt`'ye yazılır (zemin serbest)
  testWidgets('tr uçtan uca: sistem çubukları', skip: skip, variant: _android, (
    tester,
  ) async {
    await _run(tester, () async {
      _setSystemBars(tester);
      _checkBars = true;
      try {
        final loc = lookupAppLocalizations(const Locale('tr'));
        Future<void> closeSheet() async {
          _navigator(tester).pop();
          await _settle(tester, steps: 6);
        }

        _currentScreen = 'tr_edge_01_onboarding_language';
        await _pumpApp(
          tester,
          lang: 'tr',
          homeVm: _homeVm('tr'),
          languageSelected: false,
        );
        await _shot(tester, 'tr_edge_01_onboarding_language');
        await _finish(tester);

        // Uzun meal: okuma sayfası kayar, sondaki butonlar denetlenir
        final vm = _homeVm('tr')
          ..dailyAyah = AyahModel(
            number: 293,
            surahName: 'Bakara',
            numberInSurah: 286,
            arabicText: 'لَا يُكَلِّفُ اللَّهُ نَفْسًا إِلَّا وُسْعَهَا',
            translatedText: List.filled(
              14,
              'Allah hiç kimseye gücünün yetmeyeceği bir yük yüklemez.',
            ).join(' '),
          );
        _currentScreen = 'tr_edge_10_home';
        await _pumpApp(tester, lang: 'tr', homeVm: vm);
        await _shot(tester, 'tr_edge_10_home');

        await tester.tap(find.byTooltip(loc.changeLocation));
        await _settle(tester, steps: 6);
        await _shot(tester, 'tr_edge_15_location_sheet');
        await closeSheet();

        await tester.ensureVisible(find.text(loc.dailyAyahTitle));
        await _settle(tester, steps: 2);
        await tester.tap(find.text(loc.dailyAyahTitle));
        await _settle(tester, steps: 6);
        await tester.scrollUntilVisible(
          find.text(loc.shareAsImage),
          300,
          scrollable: find
              .descendant(
                of: find.byType(DraggableScrollableSheet),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await _settle(tester, steps: 4);
        await _shot(tester, 'tr_edge_16_reading_sheet_end');
        await closeSheet();

        await tester.tap(find.text('Alarmlar'));
        await _settle(tester);
        await _shot(tester, 'tr_edge_12_home_alarms');
        await tester.tap(find.text('Vakitler'));
        await _settle(tester);

        await _tapTab(tester, MainTab.quran);
        await _shot(tester, 'tr_edge_64_quran_tab');
        await _tapTab(tester, MainTab.qibla);
        await _shot(tester, 'tr_edge_20_qibla');
        await _qiblaTipsShot(tester, 'tr', 'tr_edge_22_qibla_tips');
        await _tapTab(tester, MainTab.zikir);
        await _shot(tester, 'tr_edge_30_zikirmatik');
        await _tapTab(tester, MainTab.tools);
        await _shot(tester, 'tr_edge_40_tools');

        // Ayarlar + dil, görünüm ve widget ekleme sayfaları
        _currentScreen = 'tr_edge_50_settings';
        _navigator(
          tester,
        ).push(MaterialPageRoute<void>(builder: (_) => const SettingsView()));
        await _settle(tester, steps: 10);
        await _shot(tester, 'tr_edge_50_settings');
        for (final (title, name) in [
          (loc.changeLanguage, 'tr_edge_53_language_sheet'),
          (loc.appearanceSettings, 'tr_edge_54_appearance_sheet'),
          (loc.addWidgetTitle, 'tr_edge_55_add_widget_sheet'),
        ]) {
          await tester.tap(find.text(title).first);
          await _settle(tester, steps: 6);
          await _shot(tester, name);
          await closeSheet();
        }
        await closeSheet();
        await _openRoute(
          tester,
          'tr_edge_56_notification_settings',
          const NotificationSettingsView(),
        );
        await _openRoute(
          tester,
          'tr_edge_57_privacy_ads',
          const PrivacyAdsView(),
        );

        await _openRoute(tester, 'tr_edge_41_imsakiye', const ImsakiyeView());
        await _openRoute(
          tester,
          'tr_edge_47_prayer_tracker',
          const PrayerTrackerView(),
        );
        await _openRoute(tester, 'tr_edge_42_zakat', const ZakatView());
        await _openRoute(
          tester,
          'tr_edge_51_time_adjust',
          const TimeAdjustView(),
        );
        await _openRoute(
          tester,
          'tr_edge_31_dhikr_list',
          const DhikrListView(),
        );

        // Kaza: sayıya dokununca açılan elle giriş penceresi
        _currentScreen = 'tr_edge_46_missed_prayers';
        _navigator(tester).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                const PrayerTrackerView(initialTab: TrackerTab.kaza),
          ),
        );
        await _settle(tester, steps: 10);
        await _shot(tester, 'tr_edge_46_missed_prayers');
        await tester.tap(find.text('12').first);
        await _settle(tester, steps: 6);
        await _shot(tester, 'tr_edge_49_missed_dialog');
        await closeSheet();
        await closeSheet();
        await _kazaCalcShots(tester, 'tr', 'tr_edge_46_kaza_calc');
        await _finish(tester);
      } finally {
        _checkBars = false;
      }
    });
  });

  for (final lang in ['de', 'ar', 'fr']) {
    testWidgets(
      '$lang: ana ekran, araçlar, ayarlar',
      skip: skip,
      variant: _android,
      (tester) async {
        await _run(tester, () async {
          _currentScreen = '${lang}_10_home';
          await _pumpApp(tester, lang: lang, homeVm: _homeVm(lang));
          await _shot(tester, '${lang}_10_home');
          await _setViewport(tester, height: 1500);
          await _settle(tester, steps: 4);
          await _shot(tester, '${lang}_11_home_full');
          await _setViewport(tester);
          await _settle(tester, steps: 2);
          await _tapTab(tester, MainTab.quran);
          await _shot(tester, '${lang}_64_quran_tab');
          await _tapTab(tester, MainTab.qibla);
          await _shot(tester, '${lang}_20_qibla');
          await _qiblaTipsShot(tester, lang, '${lang}_22_qibla_tips');
          await _tapTab(tester, MainTab.zikir);
          await _shot(tester, '${lang}_30_zikirmatik');
          await _tapTab(tester, MainTab.tools);
          await _shot(tester, '${lang}_40_tools');
          await _openRoute(
            tester,
            '${lang}_50_settings',
            const SettingsView(),
            tallHeight: 1250,
          );
          await _settingsPagesShots(tester, lang, lang);
          await _openRoute(
            tester,
            '${lang}_53_notification_health',
            const NotificationHealthView(),
            tallHeight: 2400,
          );
          await _openRoute(
            tester,
            '${lang}_47_prayer_tracker',
            const PrayerTrackerView(),
          );
          await _openRoute(tester, '${lang}_41_imsakiye', const ImsakiyeView());
          await _openRoute(tester, '${lang}_42_zakat', const ZakatView());
          await _openRoute(
            tester,
            '${lang}_33_zikir_settings',
            const ZikirSettingsView(),
          );
          await _kazaCalcShots(tester, lang, '${lang}_46_kaza_calc');
          await _finish(tester);
        });
      },
    );
  }

  // Küçük telefon (320dp) + %130 yazı: ana ekran, alt menü etiketleri, alarmlar
  testWidgets('320dp %130: ana ekran', skip: skip, variant: _android, (
    tester,
  ) async {
    await _run(tester, () async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      try {
        for (final lang in ['tr', 'de', 'fr', 'ar']) {
          _currentScreen = '${lang}_16_home_320_text130';
          await _setViewport(tester, width: 320, height: 640);
          await _pumpApp(tester, lang: lang, homeVm: _homeVm(lang));
          await _shot(tester, '${lang}_16_home_320_text130');
          await _tapTab(tester, MainTab.quran);
          await _shot(tester, '${lang}_28_quran_tab_320_text130');
          await _tapTab(tester, MainTab.zikir);
          await _shot(tester, '${lang}_36_zikir_320_text130');
          await _tapTab(tester, MainTab.qibla);
          await _shot(tester, '${lang}_26_qibla_320_text130');
          // Kaydırınca görünen alt kısım (uyarı + doğruluk notu)
          await _setViewport(tester, width: 320, height: 1100);
          await _settle(tester, steps: 4);
          await _shot(tester, '${lang}_27_qibla_320_text130_full');
          // Araçlar ızgarası (2 sütun) ve Namaz Takibi'nin iki sekmesi
          await _setViewport(tester, width: 320, height: 1500);
          await _settle(tester, steps: 4);
          await _tapTab(tester, MainTab.tools);
          await _shot(tester, '${lang}_49_tools_320_text130_full');
          await _setViewport(tester, width: 320, height: 1900);
          for (final tab in TrackerTab.values) {
            await _openRoute(
              tester,
              '${lang}_47_tracker_${tab.name}_320_text130_full',
              PrayerTrackerView(initialTab: tab),
            );
          }
          await _finish(tester);
        }
      } finally {
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      }
    });
  });

  // 320dp + %130: alarm izni uyarısı (iki buton) ve Bildirim Kontrolü
  testWidgets(
    '320dp %130: alarm uyarısı, Bildirim Kontrolü',
    skip: skip,
    variant: _android,
    (tester) async {
      await _run(tester, () async {
        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        _exactAllowed = false;
        try {
          for (final lang in ['tr', 'de', 'fr', 'ar']) {
            final loc = lookupAppLocalizations(Locale(lang));
            _currentScreen = '${lang}_17_alarms_banner_320_text130';
            await _setViewport(tester, width: 320, height: 640);
            final vm = _homeVm(lang);
            await _pumpApp(tester, lang: lang, homeVm: vm);
            await vm.alarmHealth.refresh();
            await tester.tap(find.text(loc.tabAlarms));
            await _settle(tester);
            await _shot(tester, '${lang}_17_alarms_banner_320_text130');

            final name = '${lang}_55_notification_health_320_text130';
            _currentScreen = name;
            _navigator(tester).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationHealthView(),
              ),
            );
            await _settle(tester, steps: 10);
            await _shot(tester, name);
            await _setViewport(tester, width: 320, height: 3600);
            await _settle(tester, steps: 4);
            await _shot(tester, '${name}_full');
            await _finish(tester);
          }
        } finally {
          _exactAllowed = true;
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        }
      });
    },
  );

  // 320dp + %130: Ayarlar (uzun görünüm), Bildirim Ayarları, Gizlilik ve
  // Reklamlar, Görünüm penceresi
  testWidgets('320dp %130: ayarlar', skip: skip, variant: _android, (
    tester,
  ) async {
    await _run(tester, () async {
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      try {
        for (final lang in ['tr', 'de', 'ar']) {
          _currentScreen = '${lang}_59_settings_320_text130';
          await _setViewport(tester, width: 320, height: 640);
          await _pumpApp(tester, lang: lang, homeVm: _homeVm(lang));
          await _openRoute(
            tester,
            '${lang}_59_settings_320_text130',
            const SettingsView(),
            tallHeight: 3000,
          );
          await _settingsPagesShots(
            tester,
            lang,
            lang,
            suffix: '_320_text130',
            tallHeight: 1600,
          );
          await _finish(tester);
        }
      } finally {
        tester.platformDispatcher.clearTextScaleFactorTestValue();
      }
    });
  });

  // Özellik keşfi: güncelleyen kullanıcıya Yenilikler, ilk ziyaret ipuçları
  // (ana ekran widget, Alarmlar, Zikirmatik, Namaz Takibi), Uygulamayı Tanı;
  // 320dp %130 yazıda Yenilikler ve Uygulamayı Tanı
  for (final lang in ['tr', 'de', 'ar']) {
    testWidgets(
      '$lang: Yenilikler, ipuçları, Uygulamayı Tanı',
      skip: skip,
      variant: _android,
      (tester) async {
        await _run(tester, () async {
          final loc = lookupAppLocalizations(Locale(lang));
          Future<void> dismissTip() async {
            await tester.tap(find.text(loc.tipGotIt).last);
            await _settle(tester, steps: 4);
          }

          _currentScreen = '${lang}_80_whats_new';
          await _pumpApp(
            tester,
            lang: lang,
            homeVm: _homeVm(lang),
            extraPrefs: {
              WhatsNew.seenKey: '1.3.0',
              UsageReviewPrompt.countKey: 3,
              for (final id in _tipIds) FeatureTip.seenKey(id): false,
            },
          );
          await _shot(tester, '${lang}_80_whats_new');
          await tester.tap(find.text(loc.tipGotIt));
          await _settle(tester);

          // Widget ipucu "Bugün için" üstünde: uzun görünüm
          _currentScreen = '${lang}_81_tip_home_widget';
          await _setViewport(tester, height: 1500);
          await _settle(tester, steps: 4);
          await _shot(tester, '${lang}_81_tip_home_widget');
          await dismissTip();
          await _setViewport(tester);
          await _settle(tester, steps: 2);

          _currentScreen = '${lang}_82_tip_alarms';
          await tester.tap(find.text(loc.tabAlarms));
          await _settle(tester);
          await _shot(tester, '${lang}_82_tip_alarms');
          await dismissTip();
          await tester.tap(find.text(loc.tabTimes));
          await _settle(tester);

          await _tapTab(tester, MainTab.zikir);
          await _shot(tester, '${lang}_83_tip_zikir');
          await dismissTip();
          await _tapTab(tester, MainTab.home);

          await _openRoute(
            tester,
            '${lang}_84_tip_tracker',
            const PrayerTrackerView(),
            tallHeight: 1600,
          );
          await _openRoute(
            tester,
            '${lang}_85_app_guide',
            const AppGuideView(),
            tallHeight: 2700,
          );

          // Küçük telefon + %130 yazı
          tester.platformDispatcher.textScaleFactorTestValue = 1.3;
          try {
            await _setViewport(tester, width: 320, height: 640);
            await _settle(tester, steps: 4);
            _currentScreen = '${lang}_86_whats_new_320_text130';
            showWhatsNewSheet(tester.element(find.byType(MainWrapper)));
            await _settle(tester);
            await _shot(tester, '${lang}_86_whats_new_320_text130');
            _navigator(tester).pop();
            await _settle(tester, steps: 6);
            await _openRoute(
              tester,
              '${lang}_87_app_guide_320_text130',
              const AppGuideView(),
            );
          } finally {
            tester.platformDispatcher.clearTextScaleFactorTestValue();
          }
          await _finish(tester);
        });
      },
    );
  }

  // Dualar: liste, dua sayfası (Arapça + okunuş + anlam), tesbihat
  for (final lang in ['tr', 'ar']) {
    testWidgets('$lang: dualar', skip: skip, variant: _android, (tester) async {
      await _run(tester, () async {
        final library = (await tester.runAsync(DuaLibrary.load))!;
        final duas = [for (final c in library.categories) ...c.duas];
        Dua dua(String id) => duas.firstWhere((d) => d.id == id);
        _currentScreen = '${lang}_60_duas';
        await _pumpApp(tester, lang: lang, homeVm: _homeVm(lang));
        await _openRoute(
          tester,
          '${lang}_60_duas',
          const DuasView(),
          tallHeight: 1700,
        );
        await _openRoute(
          tester,
          '${lang}_61_dua_subhaneke',
          DuaDetailView(dua: dua('subhaneke')),
        );
        await _openRoute(
          tester,
          '${lang}_62_dua_ayetel_kursi',
          DuaDetailView(dua: dua('ayetel_kursi')),
          tallHeight: 2000,
        );
        await _openRoute(
          tester,
          '${lang}_63_tesbihat',
          TesbihatView(steps: library.tesbihat),
        );
        await _finish(tester);
      });
    });
  }

  // Namaz Hocası: abdest, farzlar, rekâtlar, kılınış (2 rekâtlı ve vitir)
  for (final lang in ['tr', 'ar']) {
    testWidgets('$lang: namaz hocası', skip: skip, variant: _android, (
      tester,
    ) async {
      await _run(tester, () async {
        _currentScreen = '${lang}_66_prayer_guide';
        await _pumpApp(tester, lang: lang, homeVm: _homeVm(lang));
        await _prayerGuideShots(
          tester,
          lang,
          '${lang}_66_prayer_guide',
          tallHeight: 5000,
        );
        await _finish(tester);
      });
    });
  }

  // Kur'an: liste (son okunan + yer imi), cüzler, sayfa görünümü (varsayılan;
  // Mülk fikstürü: 3 mushaf sayfası), ayet alt sayfası, Görünüm; tr'de meal
  // görünümü, koyu tema ve 320dp %130 yazı
  for (final lang in ['tr', 'ar']) {
    testWidgets("$lang: Kur'an sayfa görünümü", skip: skip, variant: _android, (
      tester,
    ) async {
      await _run(tester, () async {
        final loc = lookupAppLocalizations(Locale(lang));
        final quran = _QuranShots(lang);
        _currentScreen = '${lang}_70_quran_list';
        await _pumpApp(tester, lang: lang, homeVm: _homeVm(lang));
        await quran.savePositions();
        _navigator(tester).push(
          MaterialPageRoute<void>(
            builder: (_) => QuranView(service: quran.service),
          ),
        );
        await _settle(tester, steps: 10);
        await _shot(tester, '${lang}_70_quran_list');
        await tester.tap(find.text(loc.quranTabJuz));
        await _settle(tester, steps: 6);
        await _shot(tester, '${lang}_71_quran_juz');

        await quran.openMulk(tester, '${lang}_72_quran_page');
        await _shot(tester, '${lang}_72_quran_page');
        await _setViewport(tester, height: 2700);
        await _settle(tester, steps: 4);
        await _shot(tester, '${lang}_72_quran_page_full');
        await _setViewport(tester);
        await _settle(tester, steps: 4);

        _currentScreen = '${lang}_73_quran_ayah_sheet';
        await tester.tapOnText(find.textRange.ofSubstring(quran.arabic(2)));
        await _settle(tester, steps: 6);
        await _shot(tester, '${lang}_73_quran_ayah_sheet');
        _navigator(tester).pop();
        await _settle(tester, steps: 6);

        // Ayete git: pencere ve sayfa içindeki ayete atlama (vurgulu)
        _currentScreen = '${lang}_76_quran_go_to';
        await tester.tap(find.byTooltip(loc.quranGoToAyah));
        await _settle(tester, steps: 6);
        await tester.enterText(find.byType(TextField), '20');
        await _settle(tester, steps: 2);
        await _shot(tester, '${lang}_76_quran_go_to');
        await tester.tap(find.text(loc.quranGo));
        await _settle(tester, steps: 6);
        await _shot(tester, '${lang}_76b_quran_jumped');

        _currentScreen = '${lang}_74_quran_view_settings';
        await tester.tap(find.byTooltip(loc.quranViewSettings));
        await _settle(tester, steps: 6);
        await _shot(tester, '${lang}_74_quran_view_settings');
        if (lang == 'tr') {
          await tester.tap(find.text(loc.quranModeTranslation));
          await _settle(tester, steps: 4);
          _navigator(tester).pop();
          await _settle(tester, steps: 6);
          await _shot(tester, '${lang}_75_quran_meal');
          _currentScreen = '${lang}_78_quran_ayah_mode';
          await tester.tap(find.byTooltip(loc.quranViewSettings));
          await _settle(tester, steps: 6);
          await tester.tap(find.text(loc.quranModeAyah));
          await _settle(tester, steps: 4);
          _navigator(tester).pop();
          await _settle(tester, steps: 6);
          await _shot(tester, '${lang}_78_quran_ayah_mode');
        } else {
          _navigator(tester).pop();
          await _settle(tester, steps: 6);
        }
        await _finish(tester);
      });
    });
  }

  testWidgets(
    "tr koyu ve 320dp %130: Kur'an sayfa görünümü",
    skip: skip,
    variant: _android,
    (tester) async {
      await _run(tester, () async {
        final quran = _QuranShots('tr');
        _currentScreen = 'tr_dark_72_quran_page';
        await _pumpApp(tester, lang: 'tr', homeVm: _homeVm('tr'), themeMode: 2);
        await quran.openMulk(tester, 'tr_dark_72_quran_page');
        await _shot(tester, 'tr_dark_72_quran_page');
        await _finish(tester);

        tester.platformDispatcher.textScaleFactorTestValue = 1.3;
        try {
          for (final lang in ['tr', 'ar']) {
            final shots = _QuranShots(lang);
            final name = '${lang}_77_quran_page_320_text130';
            _currentScreen = name;
            await _setViewport(tester, width: 320, height: 640);
            await _pumpApp(tester, lang: lang, homeVm: _homeVm(lang));
            await shots.openMulk(tester, name);
            await _shot(tester, name);
            await _finish(tester);
          }
        } finally {
          tester.platformDispatcher.clearTextScaleFactorTestValue();
        }
      });
    },
  );

  // Hatim: ana ekranda "Bugün için" satırı; Kur'an listesinde kart (sürüyor:
  // ilerleme ölçeği, bugün, menü, hatırlatma, Planı Değiştir, Sayfa Gir;
  // bitince kısa bildirim ve kart, Yeni Hatim Başlat seçenekleri); tr koyu,
  // 320dp %130 ve %200 yazı
  for (final lang in ['tr', 'ar']) {
    testWidgets('$lang: hatim', skip: skip, variant: _android, (tester) async {
      await _run(tester, () async {
        final loc = lookupAppLocalizations(Locale(lang));
        final quran = _QuranShots(lang);
        Future<void> openQuran(String name) async {
          _currentScreen = name;
          _navigator(tester).push(
            MaterialPageRoute<void>(
              builder: (_) => QuranView(service: quran.service),
            ),
          );
          await _settle(tester, steps: 10);
          await _shot(tester, name);
        }

        Future<void> openHatim() async {
          expect(find.byType(HatimCard), findsOneWidget);
          await tester.tap(find.byTooltip(loc.hatimDetails));
          await _settle(tester, steps: 6);
        }

        /// Hatim ekranında [label]'a kaydırıp dokunur ([delta] < 0: yukarı)
        Future<void> hatimTap(String label, {double delta = 200}) async {
          await tester.scrollUntilVisible(
            find.text(label),
            delta,
            scrollable: find
                .descendant(
                  of: find.byType(HatimView),
                  matching: find.byType(Scrollable),
                )
                .first,
          );
          await tester.pump();
          await tester.tap(find.text(label));
          await _settle(tester, steps: 6);
        }

        _currentScreen = '${lang}_18_home_hatim_full';
        await _pumpApp(
          tester,
          lang: lang,
          homeVm: _homeVm(lang),
          extraPrefs: _hatimPrefs(),
        );
        await _setViewport(tester, height: 1500);
        await _settle(tester, steps: 4);
        await _shot(tester, '${lang}_18_home_hatim_full');
        await _setViewport(tester);
        await _settle(tester, steps: 2);

        await openQuran('${lang}_80_hatim_card');
        _currentScreen = '${lang}_81_hatim_view';
        await openHatim();
        await _shot(tester, '${lang}_81_hatim_view');
        _currentScreen = '${lang}_81_hatim_juz';
        await tester.scrollUntilVisible(
          find.text(loc.hatimJuzHint),
          200,
          scrollable: find
              .descendant(
                of: find.byType(HatimView),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        await _settle(tester, steps: 2);
        await _shot(tester, '${lang}_81_hatim_juz');
        await hatimTap(loc.hatimReminder);
        _currentScreen = '${lang}_82_hatim_reminder';
        await tester.tap(find.text(loc.hatimReminderDaily));
        await _settle(tester, steps: 6);
        await _shot(tester, '${lang}_82_hatim_reminder');
        _navigator(tester).pop();
        await _settle(tester, steps: 6);

        _currentScreen = '${lang}_83_hatim_change_plan';
        await hatimTap(loc.hatimChangePlan);
        await _shot(tester, '${lang}_83_hatim_change_plan');
        _navigator(tester).pop();
        await _settle(tester, steps: 6);

        _currentScreen = '${lang}_89_hatim_group';
        await hatimTap(loc.hatimGroup);
        await _shot(tester, '${lang}_89_hatim_group');
        _navigator(tester).pop();
        await _settle(tester, steps: 6);

        // Sayfa Gir: son sayfa → hatim tamamlanır (bitiş + hatim duası)
        _currentScreen = '${lang}_84_hatim_enter_page';
        await hatimTap(loc.hatimEnterPage, delta: -200);
        await tester.enterText(
          find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextField),
          ),
          '604',
        );
        await _settle(tester, steps: 2);
        await _shot(tester, '${lang}_84_hatim_enter_page');
        await tester.tap(find.text(loc.save));
        await _settle(tester, steps: 6);
        await _shot(tester, '${lang}_85_hatim_done');

        _currentScreen = '${lang}_86_hatim_start';
        await tester.tap(find.text(loc.hatimNew));
        await _settle(tester, steps: 6);
        await _shot(tester, '${lang}_86_hatim_start');
        _navigator(tester).pop();
        await _settle(tester, steps: 6);
        await _finish(tester);

        if (lang == 'tr') {
          _currentScreen = 'tr_dark_80_hatim_card';
          await _pumpApp(
            tester,
            lang: lang,
            homeVm: _homeVm(lang),
            themeMode: 2,
            extraPrefs: _hatimPrefs(),
          );
          await openQuran('tr_dark_80_hatim_card');
          await _finish(tester);
        }

        for (final (scale, width, suffix) in [
          (1.3, 320.0, '320_text130'),
          (2.0, 411.0, '200'),
        ]) {
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          try {
            _currentScreen = '${lang}_87_hatim_card_$suffix';
            await _setViewport(tester, width: width, height: 640);
            await _pumpApp(
              tester,
              lang: lang,
              homeVm: _homeVm(lang),
              extraPrefs: _hatimPrefs(),
            );
            await openQuran('${lang}_87_hatim_card_$suffix');
            _currentScreen = '${lang}_88_hatim_view_$suffix';
            await openHatim();
            await _shot(tester, '${lang}_88_hatim_view_$suffix');
            _currentScreen = '${lang}_88_hatim_change_plan_$suffix';
            await hatimTap(loc.hatimChangePlan);
            await _shot(tester, '${lang}_88_hatim_change_plan_$suffix');
            await _finish(tester);
          } finally {
            tester.platformDispatcher.clearTextScaleFactorTestValue();
          }
        }
      });
    });
  }

  // Pazarlama (Play mağazası, sosyal medya): durum çubuğu 28 dp ve hareketle
  // gezinme 20 dp boş kalır (make_store_assets.py çerçevede çizer); o dilin
  // şehri, Kâbe yönündeki pusula, seri, hatim, Ramazan imsakiyesi
  for (final lang in ['tr', 'en', 'de', 'fr', 'ar']) {
    testWidgets(
      '$lang: pazarlama',
      skip: noOutput || !_marketingLangs.contains(lang),
      variant: _android,
      (tester) async {
        final city = _marketingCities[lang]!;
        final (_, _, lat, lng, zone) = city;
        final offset = tz.getLocation(zone).currentTimeZone.offset;
        if (DateTime.now().timeZoneOffset.inMilliseconds != offset) {
          fail('$lang: TZ=$zone ile çalıştırın');
        }
        _gps = (lat: lat, lng: lng);
        // Pusula Kâbe yönünde (manyetik yön = kıble − İstanbul sapması 6,3°)
        _mockCompass(heading: qiblaBearing(lat, lng) - 6.3, accuracy: 5);
        final loc = lookupAppLocalizations(Locale(lang));
        final library = (await tester.runAsync(DuaLibrary.load))!;
        final ayah = library.byId('rabbena_atina')!;
        final stories = (await tester.runAsync(StoryLibrary.load))!;
        final p = 'm_$lang';
        File(
          '$_outDir/${p}_clock.txt',
        ).writeAsStringSync(_hhmm(DateTime.now()));

        Future<void> pump({String? background}) async {
          _currentScreen = '${p}_pump';
          await _pumpApp(
            tester,
            lang: lang,
            homeVm: _marketingVm(lang, city, ayah),
            background: background,
            extraPrefs: _marketingPrefs(city),
          );
        }

        /// [page] açılır, [label]'a dokunulur (sekme, alt sayfa), çekilir
        Future<void> tapShot(
          String name,
          Widget page,
          String label, {
          int pops = 1,
        }) async {
          _currentScreen = name;
          _navigator(
            tester,
          ).push(MaterialPageRoute<void>(builder: (_) => page));
          await _settle(tester, steps: 10);
          await tester.tap(find.text(label).first);
          await _settle(tester, steps: 6);
          await _shot(tester, name);
          for (var i = 0; i < pops; i++) {
            _navigator(tester).pop();
            await _settle(tester, steps: 6);
          }
        }

        try {
          await _run(tester, () async {
            _setSystemBars(tester, top: 28, bottom: 20);
            await pump();
            await _shot(tester, '${p}_01_home');
            await tester.tap(find.text(loc.tabAlarms));
            await _settle(tester);
            await tester.tap(find.text(loc.ogle).last);
            await _settle(tester);
            await _shot(tester, '${p}_02_alarms');
            await tester.tap(find.text(loc.tabTimes));
            await _settle(tester);
            for (final (tab, name) in [
              (MainTab.quran, '03_quran_tab'),
              (MainTab.qibla, '04_qibla'),
              (MainTab.zikir, '05_zikir'),
            ]) {
              await _tapTab(tester, tab);
              await _shot(tester, '${p}_$name');
            }
            await _tapTab(tester, MainTab.home);
            await _openRoute(
              tester,
              '${p}_07_tracker',
              const PrayerTrackerView(),
            );
            await _openRoute(
              tester,
              '${p}_08_kaza',
              const PrayerTrackerView(initialTab: TrackerTab.kaza),
            );
            await tapShot(
              '${p}_09_imsakiye_ramadan',
              const ImsakiyeView(),
              loc.imsakiyeRamadan,
            );
            await _openRoute(
              tester,
              '${p}_10_friday',
              const FridayMessagesView(),
            );
            await tapShot(
              '${p}_11_prayer_guide',
              const PrayerGuideView(),
              loc.prayerGuideTabSteps,
            );
            // 1.4.0 yenilikleri: Hatim ekranı, Dualar, Kıssalar
            await _openRoute(tester, '${p}_06_hatim', const HatimView());
            await _openRoute(tester, '${p}_12_duas', const DuasView());
            await _openRoute(
              tester,
              '${p}_13_dua_travel',
              DuaDetailView(dua: library.byId('travel')!),
            );
            await _openRoute(tester, '${p}_17_stories', const StoriesView());
            await _openRoute(
              tester,
              '${p}_18_story_bilal',
              StoryDetailView(
                story: stories.categories
                    .expand((c) => c.stories)
                    .firstWhere((s) => s.id == 'bilal'),
              ),
            );
            await tapShot(
              '${p}_14_appearance',
              const SettingsView(),
              loc.appearanceSettings,
              pops: 2,
            );
            await _QuranShots(lang).openMulk(tester, '${p}_15_quran_page');
            await _shot(tester, '${p}_15_quran_page');
            await _finish(tester);

            await pump(background: 'bg_plain1.webp');
            await _shot(tester, '${p}_16_home_plain');
            await _finish(tester);
          });
        } finally {
          _gps = (lat: _istanbulLat, lng: _istanbulLng);
        }
      },
    );
  }
}

/// Kur'an ekran görüntüleri: gömülü sure listesi ve fikstürlerden yanıt veren
/// sahte ağ (Mülk: gerçek sayfa/cüz bilgisi; diğer sureler İhlâs'tan)
class _QuranShots {
  final String lang;
  final List<Surah> surahs = QuranService.parseSurahs(
    File(QuranService.surahsAsset).readAsStringSync(),
  );
  final Map<String, dynamic> _mulk =
      jsonDecode(File('test/fixtures/quran_surah_67.json').readAsStringSync())
          as Map<String, dynamic>;

  _QuranShots(this.lang);

  late final QuranService service = QuranService(
    loadAsset: () async => File(QuranService.surahsAsset).readAsStringSync(),
    fetch: (url) async {
      final translation = '$url'.contains(',');
      final data = [...(_mulk['data'] as List)];
      // Pazarlama (en/de/fr): fikstürde yalnız tr meali var; istenen baskı adıyla
      // döner (sayfa görünümünde meal görünmez)
      final wanted = '$url'.split(',').last;
      if (translation && wanted != 'tr.diyanet') {
        final meal = data[1] as Map<String, dynamic>;
        data[1] = {
          ...meal,
          'edition': {...meal['edition'] as Map, 'identifier': wanted},
        };
      }
      return jsonEncode({
        'code': 200,
        'data': translation ? data : [data.first],
      });
    },
  );

  /// Mülk'ün [ayah]. ayetinin Arapçası (1. ayette besmelesiz)
  String arabic(int ayah) {
    final text =
        (((_mulk['data'] as List).first as Map)['ayahs'] as List)[ayah - 1]
            as Map;
    final value = text['text'] as String;
    return ayah == 1 ? QuranService.splitBismillah(value)!.rest : value;
  }

  Future<void> savePositions() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(QuranService.lastReadKey, '{"surah":67,"ayah":13}');
    await prefs.setString(QuranService.bookmarkKey, '{"surah":2,"ayah":255}');
  }

  Future<void> openMulk(WidgetTester tester, String name) async {
    _currentScreen = name;
    _navigator(tester).push(
      MaterialPageRoute<void>(
        builder: (_) => SurahReaderView(
          surah: surahs[66],
          service: service,
          surahs: surahs,
        ),
      ),
    );
    await _settle(tester, steps: 10);
  }
}
