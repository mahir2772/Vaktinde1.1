import 'dart:async';
import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:ezan_saati/l10n/app_localizations.dart';
import 'package:in_app_update/in_app_update.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:workmanager/workmanager.dart';

import 'features/main_wrapper/main_wrapper.dart';
import 'features/home/view_model/home_view_model.dart';
import 'features/common/language_provider.dart';
import 'data/services/notification_service.dart';
import 'data/services/background_manager.dart';
import 'data/services/error_reporter.dart';
import 'data/services/prayer_refresh_service.dart';
import 'data/services/tracker_widget_service.dart';
import 'features/onboarding/view/onboarding_language_view.dart';
import 'features/onboarding/install_guard.dart';
import 'features/common/theme_provider.dart';
import 'features/zikirmatik/view_model/zikir_view_model.dart';
import 'features/common/ad_helper.dart';
import 'features/common/ad_consent.dart';
import 'features/common/app_analytics.dart';
import 'core/ui/app_theme.dart';

final NotificationService notificationService = NotificationService();

const String _refreshTaskName = 'vaktinde_daily_refresh';

// WorkManager arka plan görevi: uygulama günlerce açılmasa da widget'lar,
// kalıcı bildirim ve 5 günlük ezan alarmları güncel kalır
@pragma('vm:entry-point')
void callbackDispatcher() {
  DartPluginRegistrant.ensureInitialized();
  Workmanager().executeTask((taskName, inputData) async {
    return PrayerRefreshService.runHeadless();
  });
}

Future<void> _registerBackgroundRefresh() async {
  if (!Platform.isAndroid) return;
  try {
    await Workmanager().initialize(callbackDispatcher);
    // keep: her açılışta yeniden kaydetmek periyodu sıfırlamaz; ilk kayıtta hemen bir kez çalışır
    await Workmanager().registerPeriodicTask(
      _refreshTaskName,
      _refreshTaskName,
      frequency: const Duration(hours: 6),
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
    );
  } catch (e) {
    debugPrint("Workmanager başlatılamadı: $e");
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Firebase.initializeApp();
    // Sahadaki hatalar Crashlytics'e raporlanır (debug'da kapalı)
    await FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(
      !kDebugMode,
    );
    installCrashlyticsHandlers(FirebaseCrashlytics.instance);
  } catch (e) {
    debugPrint("Firebase hatası: $e");
  }

  // Yedekten / başka telefondan gelen kayıtlarda cihaza özgü bayraklar (izin
  // akışı, pil sorusu, alarm günü) silinir; bayrakları okuyan her şeyden önce
  await InstallGuard.run().timeout(
    const Duration(seconds: 3),
    onTimeout: () => InstallCheck.skipped,
  );
  await AppAnalytics.initInternalOptOut();

  // Yeni kullanıcıya ilk 24 saat geçiş reklamı yok (kurulum zamanı
  // okunamadıysa kısıt yok)
  AdHelper.instance.installTime = InstallGuard.firstInstallTime;

  // Reklamlar AdMob rızası (UMP) alındıktan sonra başlar; açılışı bekletmez
  AdHelper.instance.loadInterstitialAd();

  try {
    await BackgroundManager.initializeService();
  } catch (e) {
    debugPrint("Background Service Başlatılamadı: $e");
  }

  // Kalıcı bildirim kararı (BackgroundManager) yazıldıktan sonra cihaz dili
  // destekleniyorsa dil seçimi ekranı atlanır
  final initialLanguage = await LanguageProvider.prepare();

  await _registerBackgroundRefresh();

  // Takip widget'ına dokunuş uygulama açılmadan işlenir (ayrı isolate)
  if (Platform.isAndroid) unawaited(TrackerWidgetService.registerCallback());

  // Poppins ve Amiri pubspec'te gömülü (internetsiz ilk açılış)
  LicenseRegistry.addLicense(() async* {
    final poppins = await rootBundle.loadString('assets/google_fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Poppins'], poppins);
    final amiri = await rootBundle.loadString('assets/fonts/amiri/OFL.txt');
    yield LicenseEntryWithLineBreaks(['Amiri'], amiri);
    // Gömülü konum listesi: GeoNames (CC BY 4.0) + dr5hn (ODbL 1.0) atfı
    final places = await rootBundle.loadString(
      'assets/data/locations_LICENSE.txt',
    );
    yield LicenseEntryWithLineBreaks([
      'GeoNames',
      'Countries States Cities Database',
    ], places);
    yield LicenseEntryWithLineBreaks([
      'quran-meta',
    ], await rootBundle.loadString('assets/data/quran_pages_LICENSE.txt'));
  });

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => HomeViewModel()),
        ChangeNotifierProvider(
          create: (_) => LanguageProvider(
            initialLocale: initialLanguage.locale,
            initialSelected: initialLanguage.selected,
            loadOnCreate: false,
          ),
        ),
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => ZikirViewModel()),
      ],
      child: const MyApp(),
    ),
  );

  // AB'de rıza formu gerekiyorsa ilk kare çizildikten sonra gösterilir
  unawaited(AdConsent.gatherAndStartAds());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final GlobalKey<ScaffoldMessengerState> _messengerKey =
      GlobalKey<ScaffoldMessengerState>();
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    _checkForUpdate();
  }

  // Play esnek güncelleme: arka planda iner, uygulama ancak kullanıcı
  // "Yeniden başlat" deyince yeniden başlar
  Future<void> _checkForUpdate() async {
    if (!Platform.isAndroid) return;
    try {
      final info = await InAppUpdate.checkForUpdate();
      if (info.installStatus == InstallStatus.downloaded) {
        _showUpdateReady();
        return;
      }
      if (info.updateAvailability == UpdateAvailability.updateAvailable &&
          info.flexibleUpdateAllowed) {
        final result = await InAppUpdate.startFlexibleUpdate();
        if (result == AppUpdateResult.success) _showUpdateReady();
      }
    } catch (e) {
      debugPrint("Güncelleme kontrol hatası: $e");
    }
  }

  void _showUpdateReady() {
    if (!mounted) return;
    final AppLocalizations loc;
    try {
      loc = lookupAppLocalizations(context.read<LanguageProvider>().locale);
    } catch (e) {
      return;
    }
    _messengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(loc.updateDownloaded),
        duration: const Duration(minutes: 1),
        action: SnackBarAction(
          label: loc.restartAction,
          onPressed: () {
            InAppUpdate.completeFlexibleUpdate().catchError((Object e) {
              debugPrint("Güncelleme kurulamadı: $e");
            });
          },
        ),
      ),
    );
  }

  // Tanıtım turu bitince: kısa açıklama penceresi, sonra bildirim ve konum izni
  // (yeni kullanıcı akışıyla aynı; MaterialApp altındaki bağlam navigator anahtarından).
  // Tur Uygulamayı Tanı'dan yeniden izlendiyse tamamlanmış izin akışı tekrarlanmaz.
  Future<void> _requestPermissionsAfterTutorial() async {
    final context = _navigatorKey.currentContext;
    if (context == null) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getBool(permissionsPrimedKey) ?? false) return;
    } catch (e) {
      debugPrint("İzin kaydı okunamadı: $e");
    }
    if (!context.mounted) return;
    await requestPermissionsWithPriming(context);
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final themeProvider = Provider.of<ThemeProvider>(context);
    final hasBackground = themeProvider.backgroundImage != null;

    return MaterialApp(
      title: 'Vaktinde',
      scaffoldMessengerKey: _messengerKey,
      navigatorKey: _navigatorKey,
      debugShowCheckedModeBanner: false,
      locale: languageProvider.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('tr'),
        Locale('en'),
        Locale('de'),
        Locale('fr'),
        Locale('ar'),
      ],
      themeMode: themeProvider.themeMode,
      theme: AppTheme.light(hasBackgroundImage: hasBackground),
      darkTheme: AppTheme.dark(hasBackgroundImage: hasBackground),
      builder: (context, child) {
        // Uygulama içi yazı boyutu: Normal'de sistem ölçeği aynen kalır (Android
        // 14 doğrusal olmayan ölçek); diğerlerinde sistem × seçim, toplam en çok
        // %200. Paylaşılan resimler kendi ölçeğini sıfırlar.
        final system = MediaQuery.textScalerOf(context).scale(1);
        if (themeProvider.textScale != 1.0 &&
            system < ThemeProvider.maxTextScale) {
          child = MediaQuery(
            data: MediaQuery.of(context).copyWith(
              textScaler: TextScaler.linear(
                system * themeProvider.textScale,
              ).clamp(maxScaleFactor: ThemeProvider.maxTextScale),
            ),
            child: child!,
          );
        }
        return Stack(
          children: [
            if (themeProvider.backgroundImage != null)
              Positioned.fill(
                child: Image.asset(
                  "assets/images/backgrounds/${themeProvider.backgroundImage}",
                  fit: BoxFit.cover,
                  // Yüklenemezse arka plansız görünüm; hata bildirilmez
                  errorBuilder: (context, _, _) =>
                      ColoredBox(color: Theme.of(context).colorScheme.surface),
                ),
              ),
            Positioned.fill(
              child: Directionality(
                textDirection: languageProvider.locale.languageCode == 'ar'
                    ? TextDirection.rtl
                    : TextDirection.ltr,
                child: child!,
              ),
            ),
          ],
        );
      },
      home: languageProvider.isLanguageSelected
          ? ShowCaseWidget(
              onFinish: _requestPermissionsAfterTutorial,
              builder: (context) => const MainWrapper(),
            )
          : const OnboardingLanguageView(),
    );
  }
}
