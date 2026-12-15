// ignore_for_file: empty_catches

import 'dart:async';
import 'package:ezan_saati/features/quran/ayah_model.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ezan_saati/l10n/app_localizations.dart';
import '../../../data/services/location_service.dart';
import '../../../data/services/prayer_time_service.dart';
import '../../../data/services/prayer_silence.dart';
import '../../../data/services/prayer_timezone.dart';
import '../../../data/services/storage_service.dart';
import '../../../data/services/hadith_service.dart';
import '../../../data/models/prayer_times_model.dart';
import '../../../data/models/hadith_model.dart';
import '../../../main.dart';
import '../../../data/services/ayah_service.dart';
import '../../../data/services/background_manager.dart';
import '../../../data/services/error_reporter.dart';
import '../../../data/services/hatim_service.dart';
import '../../../data/services/notification_service.dart';
import '../../../data/services/prayer_refresh_service.dart';
import '../../../data/services/prayer_tracker.dart';
import '../../../data/services/prayer_tracker_service.dart';
import '../../../data/services/tracker_widget_service.dart';
import '../alarm_health.dart';
import '../../common/app_analytics.dart';

class HomeViewModel extends ChangeNotifier with WidgetsBindingObserver {
  static const List<String> defaultOnTimePrayers = ['Öğle', 'İkindi', 'Akşam'];

  final LocationService _locationService = LocationService();
  final PrayerTimeService _prayerTimeService = PrayerTimeService();
  final StorageService _storageService = StorageService();
  final HadithService _hadithService = HadithService();
  final AyahService _ayahService = AyahService();
  final PrayerRefreshService _refreshService = PrayerRefreshService(
    notificationService,
  );
  AyahModel? dailyAyah;

  static const MethodChannel _device = MethodChannel('vaktinde/device');
  int _previewRun = 0;

  PrayerTimesModel? prayerTimes;
  HadithModel? dailyHadith;

  String? city;
  String? district;
  String? timeZone;
  String hijriDateText = "";

  bool isLoading = true;
  String errorMessageKey = "";
  String? errorDetail;
  bool _isDataLoaded = false;
  bool _alarmScheduledLogged = false;
  String? _timesDateKey;

  Map<String, bool> onTimeAlarms = {};
  Map<String, bool> reminderAlarms = {};
  Map<String, String> selectedSounds = {};
  Map<String, String> selectedReminderSounds = {};
  Map<String, bool> silentModeSettings = {};
  bool endReminderEnabled = false;
  int endReminderMinutes = PrayerTracker.defaultEndReminderMinutes;
  bool ezanAlarmStream = false;
  bool alarmStreamSupported = true;
  bool dailyContentEnabled = true;
  bool religiousDaysEnabled = true;
  bool fridayNotifEnabled = true;
  bool weeklySummaryEnabled = true;
  bool excusedSilentEzan = true;
  PrayerSilenceSettings prayerSilence = const PrayerSilenceSettings();
  bool dndAccessGranted = false;
  bool persistentNotificationEnabled = false;

  late final AlarmHealth alarmHealth = AlarmHealth(
    notificationService,
    onChanged: rescheduleAlarms,
  );

  bool get anyAlarmEnabled =>
      onTimeAlarms.values.any((on) => on) ||
      reminderAlarms.values.any((on) => on) ||
      endReminderEnabled;

  final List<String> soundIds = [
    "ezan1",
    "ezan2",
    "ezan3",
    "ezan4",
    "ezan5",
    "ezan6",
    "ezan7",
    "ezan8",
    "bildirim1",
    "bildirim2",
    "bildirim3",
  ];
  final List<String> reminderSoundIds = ["bildirim1", "bildirim2", "bildirim3"];
  String? currentlyPlayingSound;
  AppLocalizations? _currentLoc;

  HomeViewModel() {
    WidgetsBinding.instance.addObserver(this);
    PrayerTrackerService.excusedChanges.addListener(_onExcusedChanged);
    PrayerTrackerService.changes.addListener(_onTrackerChanged);
    _armMidnightTimer();
  }

  void _onExcusedChanged() => _rescheduleAlarms();

  void _onTrackerChanged() => TrackerWidgetService.update(loc: _currentLoc);

  Timer? _midnightTimer;

  void _armMidnightTimer() {
    _midnightTimer?.cancel();
    final cityNow = PrayerTimeZone.nowIn(timeZone);
    final next = PrayerTimeZone.at(
      timeZone,
      DateTime(cityNow.year, cityNow.month, cityNow.day + 1),
      0,
      0,
    ).add(const Duration(seconds: 30));
    final delay = next.difference(DateTime.now());
    _midnightTimer = Timer(
      delay.isNegative ? const Duration(seconds: 30) : delay,
      () {
        if (_isDataLoaded) {
          try {
            _calculateHijriDate();
            _refreshTimesIfNewDay().catchError((Object e) {});
          } catch (e) {}
        }
        _armMidnightTimer();
      },
    );
  }

  void updateLocalization(AppLocalizations loc) {
    if (_currentLoc?.localeName == loc.localeName) return;

    _currentLoc = loc;
    if (_isDataLoaded) {
      _calculateHijriDate();
      _rescheduleAlarms();
      _updateHomeScreenWidget();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      alarmHealth.refresh();
      unawaited(refreshDndAccess(resyncIfChanged: true));
      if (_isDataLoaded) {
        _showWeeklySummary();
        _refreshTimesIfNewDay();
        _calculateHijriDate();
        _updateHomeScreenWidget();
      }
    }
  }

  void _calculateHijriDate() {
    if (_currentLoc == null) return;

    String langCode = _currentLoc!.localeName.substring(0, 2);
    hijriDateText = PrayerRefreshService.hijriDateText(
      langCode,
      date: PrayerTimeZone.nowIn(timeZone),
    );
    notifyListeners();
  }

  Future<void>? _initRun;

  Future<void> initializeApp(AppLocalizations loc) {
    _currentLoc = loc;
    return _initRun ??= _initialize(loc).whenComplete(_showWeeklySummary);
  }

  void _showWeeklySummary() {
    final loc = _currentLoc;
    if (loc != null) unawaited(_refreshService.showWeeklySummaryIfDue(loc));
  }

  Future<void> _initialize(AppLocalizations loc) async {
    if (_isDataLoaded) return;

    try {
      await Future.wait([
        initializeDateFormatting('tr_TR', null),
        _loadSavedSettings(),
        checkAlarmStreamSupport(),
        refreshDndAccess(),
        notificationService.init(),
      ]);
      timeZone = await _storageService.loadTimeZone();
      _armMidnightTimer();
      alarmHealth.refresh();

      _calculateHijriDate();

      final savedCity = await _storageService.loadLocation();
      final savedDistrict = await _storageService.loadDistrict();
      PrayerTimesModel? cachedTimes = await _calculateFromSavedCoordinates();
      cachedTimes ??= await _storageService.loadPrayerTimesData();

      final currentLocale = Locale(loc.localeName.substring(0, 2));
      unawaited(getDailyHadith(currentLocale));
      unawaited(getDailyAyah(currentLocale));

      if (cachedTimes != null && savedCity != null) {
        prayerTimes = cachedTimes;
        city = savedCity;
        district = savedDistrict;
        isLoading = false;
        _isDataLoaded = true;
        _timesDateKey = PrayerTimeZone.dateKey(PrayerTimeZone.nowIn(timeZone));
        notifyListeners();

        _updateHomeScreenWidget();
        unawaited(_rescheduleAlarms());
        return;
      }

      if (savedCity == null || savedCity.isEmpty) {
        await changeCityAndDistrict(
          "İstanbul",
          null,
          lat: 41.0082,
          lng: 28.9784,
          timeZone: 'Europe/Istanbul',
        );
        _isDataLoaded = true;
        return;
      }

      final connectivityResult = await Connectivity().checkConnectivity();
      if (connectivityResult.contains(ConnectivityResult.none)) {
        errorMessageKey = "noInternet";
        isLoading = false;
        notifyListeners();
        return;
      }

      await changeCityAndDistrict(savedCity, savedDistrict, timeZone: timeZone);
      _isDataLoaded = true;
    } catch (e) {
      errorMessageKey = "generalError";
      errorDetail = e.toString();
      isLoading = false;
      notifyListeners();
    }
  }

  Future<PrayerTimesModel?> _calculateFromSavedCoordinates() async {
    final savedZone = await _storageService.loadTimeZone();
    timeZone = savedZone;
    final cityNow = PrayerTimeZone.nowIn(savedZone);
    final times = await _prayerTimeService.forDate(
      cityNow,
      timeZone: savedZone,
    );
    if (times == null) return null;
    _timesDateKey = PrayerTimeZone.dateKey(cityNow);
    await _storageService.savePrayerTimesData(times);
    return times;
  }

  Future<void> _refreshTimesIfNewDay() async {
    final todayKey = PrayerTimeZone.dateKey(PrayerTimeZone.nowIn(timeZone));
    if (_timesDateKey == todayKey) return;
    _refreshDailyContent();
    final times = await _calculateFromSavedCoordinates();
    if (times == null) {
      if (city != null && !isLoading) {
        await changeCityAndDistrict(city!, district, timeZone: timeZone);
      }
      return;
    }
    prayerTimes = times;
    notifyListeners();
    _updateHomeScreenWidget();
    await _rescheduleAlarms();
  }

  void _refreshDailyContent() {
    if (_currentLoc == null) return;
    final locale = Locale(_currentLoc!.localeName.substring(0, 2));
    getDailyHadith(locale).catchError((Object e) {});
    getDailyAyah(locale).catchError((Object e) {});
  }

  Future<void> applyTimeOffsets() async {
    final times = await _calculateFromSavedCoordinates();
    if (times == null) return;
    prayerTimes = times;
    notifyListeners();
    _updateHomeScreenWidget();
    await _rescheduleAlarms();
  }

  Future<void> changeCityAndDistrict(
    String newCity,
    String? newDistrict, {
    double? lat,
    double? lng,
    String? timeZone,
  }) async {
    isLoading = true;
    notifyListeners();

    try {
      if (lat == null || lng == null) {
        final connectivityResult = await Connectivity().checkConnectivity();
        if (connectivityResult.contains(ConnectivityResult.none)) {
          if (prayerTimes == null) errorMessageKey = "internetNeeded";
          return;
        }
        final coords = await _locationService.getCoordinatesFromAddress(
          newCity,
          newDistrict,
        );
        lat = coords?.lat;
        lng = coords?.lng;
      }

      final validZone = PrayerTimeZone.resolve(timeZone) == null
          ? null
          : timeZone!.trim();
      final cityNow = PrayerTimeZone.nowIn(validZone);

      final PrayerTimesModel? apiResult = (lat != null && lng != null)
          ? _prayerTimeService.calculate(
              lat,
              lng,
              date: cityNow,
              offsets: await _storageService.loadTimeOffsets(),
              timeZone: validZone,
            )
          : await _prayerTimeService.getPrayerTimes(
              newCity,
              district: newDistrict,
            );
      if (apiResult != null) {
        if (lat != null && lng != null) {
          await _storageService.saveCoordinates(lat, lng);
          await _storageService.saveTimeZone(validZone);
          this.timeZone = validZone;
        } else {
          await _storageService.clearCoordinates();
          await _storageService.saveTimeZone(null);
          this.timeZone = null;
        }
        _timesDateKey = PrayerTimeZone.dateKey(
          PrayerTimeZone.nowIn(this.timeZone),
        );
        prayerTimes = apiResult;
        city = newCity;
        district = newDistrict;
        errorMessageKey = "";
        errorDetail = null;

        await _storageService.saveLocation(newCity);
        if (newDistrict != null) {
          await _storageService.saveDistrict(newDistrict);
        } else {
          await _storageService.saveDistrict("");
        }

        await _storageService.savePrayerTimesData(apiResult);
        _armMidnightTimer();
        _calculateHijriDate();

        _updateHomeScreenWidget();
        Future.microtask(() => _rescheduleAlarms());
        await AppAnalytics.logEvent(name: 'sehir_secildi');
      } else {
        if (prayerTimes == null) {
          errorMessageKey = "dataError";
          errorDetail = newCity;
        }
      }
    } catch (e) {
      if (prayerTimes == null) {
        errorMessageKey = "generalError";
        errorDetail = e.toString();
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> getPrayerTimes({
    required AppLocalizations loc,
    bool isManualRefresh = false,
  }) async {
    _currentLoc = loc;
    if (prayerTimes == null) {
      errorMessageKey = "";
      notifyListeners();
    }

    try {
      bool isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        if (prayerTimes == null) errorMessageKey = "gpsOff";
        isLoading = false;
        notifyListeners();
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        if (isManualRefresh) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.denied ||
            permission == LocationPermission.deniedForever) {
          if (prayerTimes == null) errorMessageKey = "permissionDenied";
          isLoading = false;
          notifyListeners();
          return;
        }
      }

      final position = await _locationService.determinePosition();
      if (position != null) {
        final locationData = await _locationService
            .getCityAndDistrictFromCoordinates(
              position.latitude,
              position.longitude,
            );
        String city =
            locationData?['city'] ??
            '${position.latitude.toStringAsFixed(2)}, ${position.longitude.toStringAsFixed(2)}';
        String? district = locationData?['district'];
        if (district != null && district.isEmpty) district = null;
        await changeCityAndDistrict(
          city,
          district,
          lat: position.latitude,
          lng: position.longitude,
          timeZone: null,
        );
      } else {
        if (prayerTimes == null) errorMessageKey = "locationError";
      }
    } catch (e) {
      if (prayerTimes == null) {
        errorMessageKey = "generalError";
        errorDetail = e.toString();
      }
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void _updateHomeScreenWidget() {
    if (prayerTimes == null) return;
    _refreshService.updateHomeWidget(
      times: prayerTimes!,
      loc: _currentLoc,
      city: city,
      district: district,
      hijriDateText: hijriDateText,
    );
  }

  Future<void> refreshLocationAndTimes(BuildContext context) async {
    final loc = AppLocalizations.of(context)!;
    _currentLoc = loc;

    bool isServiceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!isServiceEnabled) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(loc.gpsOff),
          backgroundColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 3),
        ),
      );
      return;
    }

    isLoading = true;
    notifyListeners();
    await getPrayerTimes(loc: loc, isManualRefresh: true);
  }

  DateTime? _ayahDate;
  DateTime? _hadithDate;

  Future<void> _scheduleDailyContent() async {
    if (_currentLoc == null) return;
    final now = DateTime.now();
    final ayah = DateUtils.isSameDay(_ayahDate, now);
    final hadith = DateUtils.isSameDay(_hadithDate, now);
    if (!ayah && !hadith) return;
    try {
      await _refreshService.scheduleDailyContent(
        localeName: _currentLoc!.localeName,
        ayah: ayah,
        hadith: hadith,
      );
    } catch (e) {}
  }

  Future<void> getDailyHadith(Locale locale) async {
    final today = DateTime.now();
    final hadith = await _hadithService.getDailyHadith(locale, day: today);
    if (hadith != null) {
      dailyHadith = hadith;
      _hadithDate = today;
      notifyListeners();
      await _scheduleDailyContent();
      if (!_hadithService.isFallback(hadith, locale)) {
        unawaited(_hadithService.prefetch(locale).catchError((Object _) {}));
      }
    }
  }

  Future<void> getDailyAyah(Locale locale) async {
    final today = DateTime.now();
    final ayah = await _ayahService.getDailyAyah(
      locale.languageCode,
      day: today,
    );
    if (ayah != null) {
      dailyAyah = ayah;
      _ayahDate = today;
      notifyListeners();
      await _scheduleDailyContent();
    }
  }

  Future<void> _loadSavedSettings() async {
    final savedData = await _storageService.loadSettings();
    onTimeAlarms = savedData['onTime'];
    reminderAlarms = savedData['reminder'];
    selectedSounds = savedData['sounds'];
    selectedReminderSounds = savedData['reminderSounds'];
    silentModeSettings = savedData['silentMode'];
    ezanAlarmStream = savedData['alarmStream'] == true;
    final endReminder = await _storageService.loadEndReminderSettings();
    endReminderEnabled = endReminder.enabled;
    endReminderMinutes = endReminder.minutes;
    dailyContentEnabled = await _storageService.loadDailyContentEnabled();
    religiousDaysEnabled = await _storageService.loadReligiousDaysEnabled();
    fridayNotifEnabled = await _storageService.loadFridayNotifEnabled();
    weeklySummaryEnabled = await _storageService.loadWeeklySummaryEnabled();
    excusedSilentEzan = await _storageService.loadExcusedSilentEzan();
    persistentNotificationEnabled = await _storageService
        .loadPersistentNotification();
    prayerSilence = await _storageService.loadPrayerSilenceSettings();
    notifyListeners();
  }

  Future<void> setPersistentNotificationEnabled(bool value) async {
    if (persistentNotificationEnabled == value) return;
    persistentNotificationEnabled = value;
    notifyListeners();
    await _applyPersistentNotification();
  }

  Future<void> _applyPersistentNotification() async {
    try {
      await _storageService.savePersistentNotification(
        persistentNotificationEnabled,
      );
      await BackgroundManager.apply(persistentNotificationEnabled);
    } catch (e, st) {
      reportNonFatal(e, st, reason: 'kalıcı bildirim ayarı uygulanamadı');
    }
  }

  Future<void> setDailyContentEnabled(bool value) async {
    if (dailyContentEnabled == value) return;
    dailyContentEnabled = value;
    notifyListeners();
    try {
      await _storageService.saveDailyContentEnabled(value);
    } catch (e, st) {
      reportNonFatal(e, st, reason: 'günlük içerik ayarı kaydedilemedi');
    }
    if (!value) {
      await _refreshService.cancelDailyContent();
      return;
    }
    await _ensureDailyContent();
  }

  Future<void> _ensureDailyContent() async {
    await _scheduleDailyContent();
    final loc = _currentLoc;
    if (loc == null) return;
    final locale = Locale(loc.localeName.substring(0, 2));
    final now = DateTime.now();
    await Future.wait([
      if (!DateUtils.isSameDay(_ayahDate, now))
        getDailyAyah(locale).catchError((Object e) {}),
      if (!DateUtils.isSameDay(_hadithDate, now))
        getDailyHadith(locale).catchError((Object e) {}),
    ]);
  }

  Future<void> reloadFromStorage() async {
    _stopSound();
    final persistentBefore = persistentNotificationEnabled;
    await _loadSavedSettings();
    if (persistentNotificationEnabled != persistentBefore) {
      await _applyPersistentNotification();
    }
    final savedCity = await _storageService.loadLocation();
    final savedDistrict = await _storageService.loadDistrict();
    final savedZone = await _storageService.loadTimeZone();
    timeZone = savedZone;
    _armMidnightTimer();
    final times = await _calculateFromSavedCoordinates();
    if (times != null) {
      prayerTimes = times;
      if (savedCity != null) {
        city = savedCity;
        district = savedDistrict;
      }
      isLoading = false;
      errorMessageKey = "";
      errorDetail = null;
      _isDataLoaded = true;
      _calculateHijriDate();
      notifyListeners();
      _updateHomeScreenWidget();
      await _rescheduleAlarms();
    } else if (savedCity != null && savedCity.isNotEmpty) {
      await changeCityAndDistrict(
        savedCity,
        savedDistrict,
        timeZone: savedZone,
      );
      await (_rescheduleRun ?? _rescheduleAlarms());
    } else {
      notifyListeners();
      await _rescheduleAlarms();
    }
    if (prayerTimes == null) {
      if (_currentLoc != null) {
        await _refreshService.syncReligiousDays(_currentLoc!);
        await _refreshService.syncFridayNotifications(_currentLoc!);
      }
      await HatimService().syncReminder();
      await _refreshService.syncPrayerSilence(
        todayTimes: null,
        onTimeAlarms: onTimeAlarms,
        silentModeSettings: silentModeSettings,
      );
    }
    if (dailyContentEnabled) {
      unawaited(_ensureDailyContent());
    } else {
      await _refreshService.cancelDailyContent();
    }
  }

  Future<void> setReligiousDaysEnabled(bool value) async {
    if (religiousDaysEnabled == value) return;
    religiousDaysEnabled = value;
    notifyListeners();
    try {
      await _storageService.saveReligiousDaysEnabled(value);
    } catch (e, st) {
      reportNonFatal(e, st, reason: 'dini gün ayarı kaydedilemedi');
    }
    final loc = _currentLoc;
    if (loc == null) return;
    await _refreshService.syncReligiousDays(loc);
    await _refreshService.syncFridayNotifications(loc);
  }

  Future<void> setFridayNotifEnabled(bool value) async {
    if (fridayNotifEnabled == value) return;
    fridayNotifEnabled = value;
    notifyListeners();
    try {
      await _storageService.saveFridayNotifEnabled(value);
    } catch (e, st) {
      reportNonFatal(e, st, reason: 'Cuma bildirimi ayarı kaydedilemedi');
    }
    final loc = _currentLoc;
    if (loc == null) return;
    await _refreshService.syncFridayNotifications(loc);
  }

  Future<void> setWeeklySummaryEnabled(bool value) async {
    if (weeklySummaryEnabled == value) return;
    weeklySummaryEnabled = value;
    notifyListeners();
    try {
      await _storageService.saveWeeklySummaryEnabled(value);
    } catch (e, st) {
      reportNonFatal(e, st, reason: 'haftalık özet ayarı kaydedilemedi');
    }
  }

  Future<void> setExcusedSilentEzan(bool value) async {
    if (excusedSilentEzan == value) return;
    excusedSilentEzan = value;
    notifyListeners();
    try {
      await _storageService.saveExcusedSilentEzan(value);
    } catch (e, st) {
      reportNonFatal(e, st, reason: 'özel gün ezan ayarı kaydedilemedi');
    }
    await rescheduleAlarms();
  }

  Future<bool> refreshDndAccess({bool resyncIfChanged = false}) async {
    final granted = await PrayerSilence.hasPolicyAccess();
    final changed = granted != dndAccessGranted;
    if (changed) {
      dndAccessGranted = granted;
      notifyListeners();
    }
    if (resyncIfChanged && changed && granted) {
      unawaited(
        AppAnalytics.logEvent(
          name: 'namazdayim_izin',
          parameters: {'sonuc': 'verildi'},
        ),
      );
      if (prayerSilence.enabled) {
        await _refreshService.syncPrayerSilence(
          todayTimes: prayerTimes,
          onTimeAlarms: onTimeAlarms,
          silentModeSettings: silentModeSettings,
        );
      }
    }
    return granted;
  }

  Future<bool> openDndAccessSettings() {
    unawaited(
      AppAnalytics.logEvent(
        name: 'namazdayim_izin',
        parameters: {'sonuc': 'istendi'},
      ),
    );
    return PrayerSilence.openPolicyAccessSettings();
  }

  Future<void> setPrayerSilence({
    bool? enabled,
    int? durationMinutes,
    Set<String>? prayers,
    bool? fridayEnabled,
  }) async {
    final wasEnabled = prayerSilence.enabled;
    final updated = prayerSilence.copyWith(
      enabled: enabled,
      durationMinutes: durationMinutes,
      prayers: prayers,
      fridayEnabled: fridayEnabled,
    );
    prayerSilence = updated;
    notifyListeners();
    try {
      await _storageService.savePrayerSilenceSettings(updated);
    } catch (e, st) {
      reportNonFatal(e, st, reason: 'otomatik sessiz ayarı kaydedilemedi');
    }
    if (updated.enabled && !wasEnabled) {
      unawaited(
        AppAnalytics.logEvent(
          name: 'namazdayim_acildi',
          parameters: {'tip': updated.fridayEnabled ? 'cuma_dahil' : 'vakit'},
        ),
      );
    }
    if (updated.enabled) {
      await refreshDndAccess();
    }
    await _refreshService.syncPrayerSilence(
      todayTimes: prayerTimes,
      onTimeAlarms: onTimeAlarms,
      silentModeSettings: silentModeSettings,
    );
  }

  Future<void> setEndReminder({bool? enabled, int? minutes}) async {
    if (enabled != null) endReminderEnabled = enabled;
    if (minutes != null) endReminderMinutes = minutes;
    notifyListeners();
    await _storageService.saveEndReminderSettings(
      enabled: endReminderEnabled,
      minutes: endReminderMinutes,
    );
    await refreshEndReminders();
  }

  Future<void> checkAlarmStreamSupport() async {
    final supported = await NotificationService.alarmStreamSupported();
    if (supported == alarmStreamSupported) return;
    alarmStreamSupported = supported;
    notifyListeners();
  }

  Future<void> setEzanAlarmStream(bool value) async {
    if (ezanAlarmStream == value) return;
    ezanAlarmStream = value;
    notifyListeners();
    try {
      await _storageService.saveEzanAlarmStream(value);
    } catch (e, st) {
      reportNonFatal(e, st, reason: 'sessiz modda çal ayarı kaydedilemedi');
    }
    await rescheduleAlarms();
  }

  Future<void> scheduleTestEzan(AppLocalizations loc) =>
      _refreshService.scheduleTestEzan(
        loc: loc,
        onTimeAlarms: onTimeAlarms,
        selectedSounds: selectedSounds,
        silentModeSettings: silentModeSettings,
        alarmStream: ezanAlarmStream,
      );

  Future<ScheduledEzan?> nextScheduledEzan() =>
      _refreshService.nextScheduledEzan();

  Future<void> refreshEndReminders() async {
    if (prayerTimes == null || _currentLoc == null) return;
    await _refreshService.syncEndReminders(
      todayTimes: prayerTimes!,
      loc: _currentLoc!,
    );
  }

  void _saveCurrentSettings() {
    _storageService.saveSettings(
      onTimeAlarms: onTimeAlarms,
      reminderAlarms: reminderAlarms,
      selectedSounds: selectedSounds,
      selectedReminderSounds: selectedReminderSounds,
      silentModeSettings: silentModeSettings,
    );
  }

  Future<bool> enableDefaultAlarmsIfUnset() async {
    if (anyAlarmEnabled) return false;
    final prefs = await SharedPreferences.getInstance();
    final hasSavedChoice = PrayerRefreshService.vakitKeys.any(
      (k) => prefs.containsKey('onTime_$k') || prefs.containsKey('reminder_$k'),
    );
    if (hasSavedChoice) return false;

    for (final key in PrayerRefreshService.vakitKeys) {
      onTimeAlarms[key] = defaultOnTimePrayers.contains(key);
    }
    notifyListeners();
    await _storageService.saveSettings(
      onTimeAlarms: onTimeAlarms,
      reminderAlarms: reminderAlarms,
      selectedSounds: selectedSounds,
      selectedReminderSounds: selectedReminderSounds,
      silentModeSettings: silentModeSettings,
    );
    unawaited(_rescheduleAlarms());
    return true;
  }

  void toggleAlarm(String vakit, bool isExactTime, bool value) {
    if (isExactTime) {
      onTimeAlarms[vakit] = value;
    } else {
      reminderAlarms[vakit] = value;
    }
    if (value == false) {
      _stopSound();
    }
    notifyListeners();
    _saveCurrentSettings();
    _rescheduleAlarms();
    if (value == true) {
      AppAnalytics.logEvent(
        name: 'alarm_acildi',
        parameters: {'tip': isExactTime ? 'tam_vakit' : 'hatirlatma'},
      );
    }
  }

  void toggleSilentMode(String vakit, bool value) {
    silentModeSettings[vakit] = value;
    if (value) {
      _stopSound();
    }
    notifyListeners();
    _saveCurrentSettings();
    _rescheduleAlarms();
  }

  void changeSound(String vakit, String newSoundId) {
    _stopSound();
    selectedSounds[vakit] = newSoundId;
    notifyListeners();
    _saveCurrentSettings();
    _rescheduleAlarms();
  }

  void changeReminderSound(String vakit, String newSoundId) {
    _stopSound();
    selectedReminderSounds[vakit] = newSoundId;
    notifyListeners();
    _saveCurrentSettings();
    _rescheduleAlarms();
  }

  Future<void> playPreview(String soundId) async {
    if (currentlyPlayingSound == soundId) return stopPreview();
    final run = ++_previewRun;
    currentlyPlayingSound = soundId;
    notifyListeners();
    try {
      await _device.invokeMethod('playSound', soundId);
    } catch (e) {}
    if (run == _previewRun && currentlyPlayingSound == soundId) {
      currentlyPlayingSound = null;
      notifyListeners();
    }
  }

  Future<void> stopPreview() async {
    if (currentlyPlayingSound == null) return;
    _stopSound();
    notifyListeners();
  }

  void _stopSound() {
    if (currentlyPlayingSound == null) return;
    currentlyPlayingSound = null;
    _device.invokeMethod('stopSound').catchError((Object e) => null);
  }

  Future<void>? _rescheduleRun;
  bool _rescheduleAgain = false;

  Future<void> rescheduleAlarms() => _rescheduleAlarms();

  Future<void> _rescheduleAlarms() {
    final running = _rescheduleRun;
    if (running != null) {
      _rescheduleAgain = true;
      return running;
    }
    final run = _runRescheduleLoop();
    _rescheduleRun = run;
    return run;
  }

  @visibleForTesting
  Future<void> get alarmsSettled => _rescheduleRun ?? Future<void>.value();

  Future<void> _runRescheduleLoop() async {
    try {
      do {
        _rescheduleAgain = false;
        await _doRescheduleAlarms();
      } while (_rescheduleAgain);
    } finally {
      _rescheduleRun = null;
    }
  }

  Future<void> _doRescheduleAlarms() async {
    if (prayerTimes == null || _currentLoc == null) return;
    try {
      await _refreshService.rescheduleAlarms(
        todayTimes: prayerTimes!,
        loc: _currentLoc!,
        onTimeAlarms: onTimeAlarms,
        reminderAlarms: reminderAlarms,
        selectedSounds: selectedSounds,
        selectedReminderSounds: selectedReminderSounds,
        silentModeSettings: silentModeSettings,
        alarmStream: ezanAlarmStream,
      );

      if (anyAlarmEnabled && !_alarmScheduledLogged) {
        _alarmScheduledLogged = true;
        unawaited(
          AppAnalytics.logEvent(
            name: 'alarm_kurulum',
            parameters: {'sonuc': 'basarili'},
          ),
        );
      }

      await _scheduleDailyContent();
      await HatimService().syncReminder();
    } catch (e, st) {
      unawaited(
        AppAnalytics.logEvent(
          name: 'alarm_kurulum',
          parameters: {'sonuc': 'hata'},
        ),
      );
      await reportNonFatal(e, st, reason: 'alarmlar kurulamadı (uygulama)');
    }
  }

  static const String _batteryAskedKey = 'battery_optimization_asked';

  Future<void> requestBatteryOptimizationOnce() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(_batteryAskedKey) ?? false) return;
      await prefs.setBool(_batteryAskedKey, true);
      final status = await Permission.ignoreBatteryOptimizations.status;
      if (!status.isGranted) {
        final result = await Permission.ignoreBatteryOptimizations.request();
        unawaited(
          AppAnalytics.logEvent(
            name: 'pil_optimizasyonu',
            parameters: {'sonuc': result.isGranted ? 'verildi' : 'reddedildi'},
          ),
        );
      }
    } catch (e) {}
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    PrayerTrackerService.excusedChanges.removeListener(_onExcusedChanged);
    PrayerTrackerService.changes.removeListener(_onTrackerChanged);
    _midnightTimer?.cancel();
    _stopSound();
    alarmHealth.dispose();
    super.dispose();
  }
}
