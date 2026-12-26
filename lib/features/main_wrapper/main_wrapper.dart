import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:showcaseview/showcaseview.dart';
import 'package:ezan_saati/l10n/app_localizations.dart';
import 'package:ezan_saati/core/notification_routes.dart';
import 'package:ezan_saati/core/ui/feature_tip.dart';

import 'package:ezan_saati/features/home/view/home_view.dart';
import 'package:ezan_saati/features/qibla/view/qibla_view.dart';
import 'package:ezan_saati/features/quran/view/quran_view.dart';
import 'package:ezan_saati/features/zikirmatik/view/zikir_view.dart';
import 'package:ezan_saati/features/tools/view/tools_view.dart';
import 'package:ezan_saati/features/home/view_model/home_view_model.dart';
import 'package:ezan_saati/features/common/ad_consent.dart';
import 'package:ezan_saati/features/common/ad_helper.dart';
import 'package:ezan_saati/features/common/app_analytics.dart';
import 'package:ezan_saati/features/common/widgets/ad_banner_widget.dart';
import 'package:ezan_saati/features/common/open_surah.dart';
import 'package:ezan_saati/features/friday_messages/view/friday_messages_view.dart';
import 'package:ezan_saati/features/onboarding/view/onboarding_language_view.dart';
import 'package:ezan_saati/features/prayer_tracker/streak_review.dart';
import 'package:ezan_saati/features/prayer_tracker/view/prayer_tracker_view.dart';
import 'package:ezan_saati/features/quran/view/hatim_view.dart';
import 'package:ezan_saati/features/religious_days/view/religious_days_view.dart';
import 'package:ezan_saati/features/app_guide/whats_new.dart';

import 'app_showcase.dart';
import 'main_tabs.dart';

export 'main_tabs.dart';

export 'app_showcase.dart'
    show
        homeLangKey,
        homeTrackerKey,
        homeStoryKey,
        homeAlarmsKey,
        quranKey,
        qiblaKey,
        zikirmatikKey,
        toolsKey,
        TourRequests;

const String tourSeenKey = 'is_first_launch_showcase_v3';

class MainWrapper extends StatefulWidget {
  const MainWrapper({super.key});

  @override
  State<MainWrapper> createState() => _MainWrapperState();
}

class _MainWrapperState extends State<MainWrapper> with WidgetsBindingObserver {
  int _currentIndex = 0;

  final Set<int> _visited = {MainTab.home.index};

  bool _isTutorialChecked = false;
  bool _tourFinishRegistered = false;
  bool _startupDone = false;

  DateTime? _pausedAt;
  Timer? _routeRetry;
  Timer? _startupDelayTimer;
  Completer<void>? _startupDelayCompleter;

  late final StreakReviewPrompt _reviewPrompt;
  late final UsageReviewPrompt _usagePrompt;

  bool _isAppOpenSuppressed() {
    if (!_startupDone || NotificationRoutes.pending.value != null) return true;
    final tab = MainTab.values[_currentIndex];
    if (tab == MainTab.quran || tab == MainTab.qibla || tab == MainTab.zikir) {
      return true;
    }
    if (mounted && Navigator.of(context).canPop()) return true;
    return false;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    final viewModel = context.read<HomeViewModel>();
    _reviewPrompt = StreakReviewPrompt(
      todayTimes: () => viewModel.prayerTimes,
      canPrompt: _canPromptReview,
    );
    _usagePrompt = UsageReviewPrompt(canPrompt: _canPromptReview);
    AdHelper.instance.startupWindowOpen = () => !_canPromptReview();
    AdHelper.instance.appOpenSuppressed = _isAppOpenSuppressed;
    unawaited(AdHelper.instance.restoreLog());
    HomeView.alarmsTabRequests.addListener(_showHomeTab);
    MainTabRequests.attach(_showTab);
    TourRequests.replays.addListener(_replayTour);
    FeatureTip.attachGate(_canShowTip);
    NotificationRoutes.pending.addListener(_openNotificationRoute);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(AppAnalytics.logFeatureOpen(MainTab.home.name));
      final loc = AppLocalizations.of(context);
      if (loc != null) {
        context.read<HomeViewModel>().initializeApp(loc);
      }
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused) {
      _pausedAt = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final pausedAt = _pausedAt;
      _pausedAt = null;
      if (pausedAt != null &&
          DateTime.now().difference(pausedAt) >=
              AdHelper.appOpenMinBackground) {
        AdHelper.instance.showAppOpenAdIfAvailable();
      }
    }
  }

  Future<void> _cancellableDelay(Duration duration) {
    final completer = Completer<void>();
    _startupDelayCompleter = completer;
    _startupDelayTimer?.cancel();
    _startupDelayTimer = Timer(duration, () {
      if (!completer.isCompleted) completer.complete();
    });
    return completer.future;
  }

  Future<void> _runStartupFlow() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final isFirstTime = prefs.getBool(tourSeenKey) ?? true;
      if (!mounted) return;
      if (isFirstTime) {
        await prefs.setBool(tourSeenKey, false);
        AppAnalytics.logEvent(name: 'ilk_vakit_goruldu');
        await _cancellableDelay(const Duration(milliseconds: 1200));
        if (!mounted) return;
        await primePermissionsIfNeeded(context);
        if (mounted) await WhatsNew.showIfNeeded(context, updated: false);
        return;
      }
      await primePermissionsIfNeeded(context);
      if (!mounted) return;
      await context.read<HomeViewModel>().requestBatteryOptimizationOnce();
      if (!mounted) return;
      await WhatsNew.showIfNeeded(context, updated: true);
    } finally {
      if (mounted) {
        _startupDone = true;
        _reviewPrompt.start();
        _usagePrompt.start();
        _openNotificationRoute();
      }
    }
  }

  bool _canShowTip() => _startupDone && _canPromptReview();

  bool _canPromptReview() =>
      !permissionPrimingActive &&
      !AdConsent.isGatheringConsent &&
      !_isTourRunning();

  bool _isTourRunning() {
    try {
      return ShowcaseView.get().isShowcaseRunning;
    } catch (e) {
      return false;
    }
  }

  void _openNotificationRoute() {
    _routeRetry?.cancel();
    final target = NotificationRoutes.pending.value;
    if (target == null || !mounted) return;
    if (!_canShowTip()) {
      _routeRetry = Timer(const Duration(seconds: 1), _openNotificationRoute);
      return;
    }
    NotificationRoutes.pending.value = null;
    final parts = target.split(':');
    AppAnalytics.logEvent(
      name: 'bildirim_tiklandi',
      parameters: {'tip': parts.first},
    );
    switch (parts) {
      case [NotificationRoutes.friday]:
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const FridayMessagesView()),
        );
      case [NotificationRoutes.religiousDays]:
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const ReligiousDaysView()),
        );
      case [NotificationRoutes.surah, final number]:
        final surah = int.tryParse(number);
        if (surah != null) openSurahReader(context, surah);
      case [NotificationRoutes.hatim]:
        openHatimReading(context);
      case [NotificationRoutes.tracker]:
        Navigator.push(
          context,
          MaterialPageRoute<void>(builder: (_) => const PrayerTrackerView()),
        );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    HomeView.alarmsTabRequests.removeListener(_showHomeTab);
    MainTabRequests.detach(_showTab);
    TourRequests.replays.removeListener(_replayTour);
    FeatureTip.detachGate(_canShowTip);
    NotificationRoutes.pending.removeListener(_openNotificationRoute);
    _routeRetry?.cancel();
    _startupDelayTimer?.cancel();
    if (_startupDelayCompleter != null &&
        !_startupDelayCompleter!.isCompleted) {
      _startupDelayCompleter!.complete();
    }
    _reviewPrompt.dispose();
    _usagePrompt.dispose();
    super.dispose();
  }

  bool _showTab(MainTab tab) {
    if (!mounted) return false;
    if (_currentIndex != tab.index) {
      setState(() {
        _visited.add(tab.index);
        _currentIndex = tab.index;
      });
      unawaited(AppAnalytics.logFeatureOpen(tab.name));
      if (tab == MainTab.tools) {
        AdHelper.instance.loadInterstitialAd();
      }
    }
    return true;
  }

  void _showHomeTab() {
    if (_currentIndex == MainTab.home.index) return;
    setState(() => _currentIndex = MainTab.home.index);
    unawaited(AppAnalytics.logFeatureOpen(MainTab.home.name));
  }

  Future<void> _replayTour() async {
    if (!_showTab(MainTab.home)) return;
    HomeView.openTimesTab();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    if (mounted && !_isTourRunning()) _startTour();
  }

  bool _startTour() {
    try {
      final view = ShowcaseView.get();
      final keys = [
        homeLangKey,
        homeAlarmsKey,
        toolsKey,
      ].where(view.isTargetRendered).toList();
      if (keys.isEmpty) return false;
      if (!_tourFinishRegistered) {
        view.addOnFinishCallback(_logTourFinished);
        _tourFinishRegistered = true;
      }
      view.startShowCase(keys);
      return true;
    } catch (e) {
      debugPrint('Tanıtım turu başlatılamadı: $e');
      return false;
    }
  }

  static void _logTourFinished() => AppAnalytics.logEvent(name: 'tur_bitti');

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final loc = AppLocalizations.of(context);
    if (loc != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          context.read<HomeViewModel>().updateLocalization(loc);
        }
      });
    }
  }

  Widget _page(int index) {
    if (!_visited.contains(index)) return const SizedBox.shrink();
    return switch (MainTab.values[index]) {
      MainTab.home => const HomeView(),
      MainTab.quran => const QuranView(asTab: true),
      MainTab.qibla => const QiblaView(),
      MainTab.zikir => const ZikirView(),
      MainTab.tools => const ToolsView(),
    };
  }

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final viewModel = context.watch<HomeViewModel>();

    if (!viewModel.isLoading && !_isTutorialChecked) {
      _isTutorialChecked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _runStartupFlow();
      });
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [for (var i = 0; i < MainTab.values.length; i++) _page(i)],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AdBannerWidget(adUnitId: AdIds.mainBanner),
          NavigationBar(
            selectedIndex: _currentIndex,
            onDestinationSelected: (int index) {
              _showTab(MainTab.values[index]);
            },
            destinations: [
              NavigationDestination(
                icon: const Icon(Icons.home_outlined),
                selectedIcon: const Icon(Icons.home),
                label: loc.navPrayer,
              ),
              AppShowcase(
                showcaseKey: quranKey,
                description: loc.showcaseQuran,
                child: NavigationDestination(
                  icon: const Icon(Icons.auto_stories_outlined),
                  selectedIcon: const Icon(Icons.auto_stories),
                  label: loc.navQuran,
                ),
              ),
              AppShowcase(
                showcaseKey: qiblaKey,
                description: loc.showcaseQibla,
                child: NavigationDestination(
                  icon: const Icon(Icons.explore_outlined),
                  selectedIcon: const Icon(Icons.explore),
                  label: loc.navQibla,
                ),
              ),
              AppShowcase(
                showcaseKey: zikirmatikKey,
                description: loc.showcaseZikir,
                child: NavigationDestination(
                  icon: const Icon(Icons.touch_app_outlined),
                  selectedIcon: const Icon(Icons.touch_app),
                  label: loc.navZikir,
                ),
              ),
              AppShowcase(
                showcaseKey: toolsKey,
                description: loc.showcaseTools,
                child: NavigationDestination(
                  icon: const Icon(Icons.grid_view_outlined),
                  selectedIcon: const Icon(Icons.grid_view_rounded),
                  label: loc.navTools,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
