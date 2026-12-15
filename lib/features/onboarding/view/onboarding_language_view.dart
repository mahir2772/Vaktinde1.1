import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:geolocator/geolocator.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';

import 'package:ezan_saati/core/ui/ui.dart';
import 'package:ezan_saati/l10n/app_localizations.dart';
import '../../../data/services/error_reporter.dart';
import '../../common/app_analytics.dart';
import '../../common/language_provider.dart';
import '../../home/view_model/home_view_model.dart';
import '../../main_wrapper/main_wrapper.dart';
import '../../settings/view/language_sheet.dart';

class OnboardingLanguageView extends StatelessWidget {
  const OnboardingLanguageView({super.key});

  void _select(BuildContext context, String code) {
    context.read<LanguageProvider>().setLanguage(Locale(code));
    AppAnalytics.logEvent(name: 'dil_secildi');
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (context) =>
            ShowCaseWidget(builder: (context) => const MainWrapper()),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl,
            AppSpacing.xxl,
            AppSpacing.xl,
            AppSpacing.xl,
          ),
          children: [
            Center(
              child: Container(
                width: 88,
                height: 88,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.language,
                  size: 48,
                  color: scheme.onPrimaryContainer,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Semantics(
              header: true,
              child: Text(
                loc.onboardingWelcome,
                textAlign: TextAlign.center,
                style: theme.textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Text(
              loc.onboardingSelectLanguage,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge!.copyWith(
                color: scheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            for (final language in appLanguages)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.md),
                child: AppCard(
                  onTap: () => _select(context, language.code),
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.xl,
                    vertical: AppSpacing.lg,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          language.name,
                          style: theme.textTheme.titleMedium,
                        ),
                      ),
                      Icon(Icons.chevron_right, color: scheme.onSurfaceVariant),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

const String permissionsPrimedKey = 'permissions_primed';

bool _primingRunning = false;
bool _primedThisSession = false;

bool get permissionPrimingActive => _primingRunning;

@visibleForTesting
void debugResetPermissionPriming() {
  _primingRunning = false;
  _primedThisSession = false;
}

Future<void> primePermissionsIfNeeded(BuildContext context) async {
  if (_primingRunning || _primedThisSession) return;
  try {
    final prefs = await SharedPreferences.getInstance();
    if (prefs.getBool(permissionsPrimedKey) ?? false) return;
    if (await _permissionsAlreadyGranted()) {
      _primedThisSession = true;
      await prefs.setBool(permissionsPrimedKey, true);
      return;
    }
  } catch (e) {
    debugPrint("İzin durumu okunamadı: $e");
  }
  if (!context.mounted) return;
  await requestPermissionsWithPriming(context, onlyDefaultLocation: true);
}

Future<bool> _permissionsAlreadyGranted() async {
  try {
    var notifications = true;
    if (Platform.isAndroid) {
      notifications =
          await FlutterLocalNotificationsPlugin()
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    }
    final location = await Geolocator.checkPermission();
    return notifications &&
        (location == LocationPermission.whileInUse ||
            location == LocationPermission.always);
  } catch (e) {
    return false;
  }
}

Future<void> requestPermissionsWithPriming(
  BuildContext context, {
  bool onlyDefaultLocation = false,
}) async {
  if (_primingRunning || _primedThisSession) return;
  _primingRunning = true;
  try {
    await _runPermissionPriming(context, onlyDefaultLocation);
    _primedThisSession = true;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(permissionsPrimedKey, true);
    } catch (e) {
      debugPrint("İzin kaydı yazılamadı: $e");
    }
  } finally {
    _primingRunning = false;
  }
}

Future<void> _runPermissionPriming(
  BuildContext context,
  bool onlyDefaultLocation,
) async {
  bool? proceed = true;
  if (context.mounted) {
    proceed = await showDialog<bool>(
      context: context,
      barrierDismissible: true,
      builder: (dialogContext) {
        final loc = AppLocalizations.of(dialogContext)!;
        return AlertDialog(
          icon: const Icon(Icons.notifications_active_outlined, size: 36),
          title: Text(loc.permissionPrimingTitle, textAlign: TextAlign.center),
          content: SingleChildScrollView(
            child: Text(loc.permissionPrimingBody, textAlign: TextAlign.center),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: Text(loc.notNow),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(loc.continueAction),
            ),
          ],
        );
      },
    );
  }

  if (proceed != true) {
    AppAnalytics.logEvent(name: 'izin_akisi', parameters: {'sonuc': 'atlandi'});
    return;
  }

  AppAnalytics.logEvent(name: 'izin_akisi', parameters: {'sonuc': 'basladi'});

  bool? notificationsGranted;
  try {
    final notificationsPlugin = FlutterLocalNotificationsPlugin();
    if (Platform.isAndroid) {
      notificationsGranted = await notificationsPlugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >()
          ?.requestNotificationsPermission();
    } else if (Platform.isIOS) {
      notificationsGranted = await notificationsPlugin
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  } catch (e) {
    debugPrint("Bildirim izni hatası: $e");
  }
  if (notificationsGranted != null) {
    _logPermissionResult('bildirim_izni', notificationsGranted);
  }

  var canNotify = notificationsGranted == true;
  if (!canNotify && notificationsGranted == null && Platform.isAndroid) {
    try {
      canNotify =
          await FlutterLocalNotificationsPlugin()
              .resolvePlatformSpecificImplementation<
                AndroidFlutterLocalNotificationsPlugin
              >()
              ?.areNotificationsEnabled() ??
          false;
    } catch (_) {}
  }
  if (canNotify && context.mounted) {
    try {
      await context.read<HomeViewModel>().enableDefaultAlarmsIfUnset();
      AppAnalytics.logEvent(
        name: 'varsayilan_alarm_kuruldu',
        parameters: {'sonuc': 'basarili'},
      );
    } catch (e) {
      debugPrint("Varsayılan alarmlar açılamadı: $e");
      AppAnalytics.logEvent(
        name: 'varsayilan_alarm_kuruldu',
        parameters: {'sonuc': 'hata'},
      );
    }
  }

  try {
    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      permission = await Geolocator.requestPermission();
    }
    final granted =
        permission == LocationPermission.whileInUse ||
        permission == LocationPermission.always;
    _logPermissionResult('konum_izni', granted);
    if (granted && context.mounted) {
      final viewModel = context.read<HomeViewModel>();
      final isDefault =
          viewModel.city == null ||
          (viewModel.city == 'İstanbul' && (viewModel.district ?? '').isEmpty);
      if (!onlyDefaultLocation || isDefault) {
        viewModel.refreshLocationAndTimes(context);
      }
    }
  } catch (e) {
    debugPrint("Konum izni hatası: $e");
  }
}

@visibleForTesting
Future<void> offerTestEzan(BuildContext context) async {
  final yes = await showDialog<bool>(
    context: context,
    builder: (dialogContext) {
      final loc = AppLocalizations.of(dialogContext)!;
      return AlertDialog(
        icon: const Icon(Icons.volume_up_outlined, size: 36),
        title: Text(loc.testEzanOfferTitle, textAlign: TextAlign.center),
        content: SingleChildScrollView(
          child: Text(loc.healthTestInfo, textAlign: TextAlign.center),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(loc.notNow),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(loc.healthTestButton),
          ),
        ],
      );
    },
  );
  AppAnalytics.logEvent(
    name: 'test_ezani',
    parameters: {'sonuc': yes == true ? 'istendi' : 'istenmedi'},
  );
  if (yes != true || !context.mounted) return;
  final loc = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await context.read<HomeViewModel>().scheduleTestEzan(loc);
    messenger?.showSnackBar(SnackBar(content: Text(loc.healthTestScheduled)));
  } catch (e, st) {
    unawaited(
      reportNonFatal(e, st, reason: 'ilk açılış test ezanı kurulamadı'),
    );
  }
}

void _logPermissionResult(String event, bool granted) {
  AppAnalytics.logEvent(
    name: event,
    parameters: {'sonuc': granted ? 'verildi' : 'reddedildi'},
  );
}
