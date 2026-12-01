import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ezan_saati/l10n/app_localizations.dart';

import '../../../core/ui/app_format.dart';
import '../../../core/ui/app_theme.dart';
import '../../../core/ui/app_tokens.dart';
import '../../../core/ui/feature_tip.dart';
import '../../../core/ui/prayer_colors.dart';
import '../../../core/ui/state_views.dart';
import '../../../data/services/prayer_timezone.dart';
import '../../common/theme_provider.dart';
import '../../location_search_dialog/location_search_dialog.dart';
import '../../main_wrapper/app_showcase.dart';
import '../../notification_health/notification_health.dart';
import '../../notification_health/view/notification_health_view.dart';
import '../../onboarding/view/onboarding_language_view.dart'
    show permissionsPrimedKey;
import '../../prayer_tracker/streak_review.dart';
import '../../settings/view/add_widget_sheet.dart';
import '../../settings/view/prayer_silence_setting.dart'
    show showPrayerSilenceSheet;
import '../../settings/view/settings_view.dart';
import '../prayer_schedule.dart';
import '../view_model/home_view_model.dart';
import '../widgets/alarm_health_banner.dart';
import '../widgets/alarm_settings_list.dart';
import '../widgets/countdown_widget.dart';
import '../widgets/daily_content.dart';
import '../widgets/kerahat_card.dart';
import '../widgets/prayer_times_grid.dart';
import '../widgets/prayer_tracker_row.dart';
import '../widgets/ramadan_card.dart';
import '../widgets/today_hub.dart';

/// Ana ekran: hero (konum, tarih, sıradaki vakit + sayaç, kerahat/Ramazan),
/// 2×3 vakit ızgarası (dokununca o vaktin alarm ayarları), "Bugün" takibi,
/// günün ayeti/hadisi, "Bugün için" kısayolları; "Alarmlar" sekmesi. Üst
/// çubukta Ayarlar (dil ilk satırı) ve konumu yenile. Veriyi MainWrapper'ın
/// başlattığı HomeViewModel verir.
class HomeView extends StatefulWidget {
  /// Şimdiki zaman (testler için: ızgara ve "Bugün için"); verilmezse DateTime.now
  final DateTime Function()? clock;

  const HomeView({super.key, this.clock});

  /// "Alarmlar" sekmesini açma istekleri (Bildirim Kontrolü): MainWrapper ana sayfa
  /// sekmesine, HomeView "Alarmlar" sekmesine geçer
  static final ValueNotifier<int> alarmsTabRequests = ValueNotifier(0);

  static void openAlarmsTab() => alarmsTabRequests.value++;

  /// "Vakitler" sekmesine dönüş (tanıtım turu yeniden izlenirken)
  static final ValueNotifier<int> timesTabRequests = ValueNotifier(0);

  static void openTimesTab() => timesTabRequests.value++;

  /// Testte platform kontrolünü aşmak için (Namazdayım sadece Android'de)
  @visibleForTesting
  static bool Function() prayerSilenceTipSupported = () => Platform.isAndroid;

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView>
    with SingleTickerProviderStateMixin {
  late final TabController _tabController;
  Timer? _ticker;
  String? _nextKey;
  int? _cityClockMinute;

  DateTime _now() => (widget.clock ?? DateTime.now)();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    HomeView.alarmsTabRequests.addListener(_showAlarmsTab);
    HomeView.timesTabRequests.addListener(_showTimesTab);
    // Vakit girince arka plan rengi ve farklı saat diliminde şehir saati yenilenir
    _ticker = Timer.periodic(const Duration(seconds: 5), (_) {
      if (!mounted) return;
      final vm = context.read<HomeViewModel>();
      final next = _computeNextKey(vm);
      final zone = vm.prayerTimes?.timeZone;
      final minute = PrayerTimeZone.differsFromLocal(zone)
          ? _minuteOfDay(PrayerTimeZone.nowIn(zone, _now()))
          : null;
      if (next != _nextKey || minute != _cityClockMinute) {
        setState(() {
          _nextKey = next;
          _cityClockMinute = minute;
        });
      }
    });
  }

  static int _minuteOfDay(DateTime t) => t.hour * 60 + t.minute;

  @override
  void dispose() {
    HomeView.alarmsTabRequests.removeListener(_showAlarmsTab);
    HomeView.timesTabRequests.removeListener(_showTimesTab);
    _ticker?.cancel();
    _tabController.dispose();
    super.dispose();
  }

  void _showAlarmsTab() => _tabController.animateTo(1);

  void _showTimesTab() => _tabController.index = 0;

  // Widget ipucu: uygulama en az 2 farklı günde açıldıysa (ilk gün tur ve
  // izinlerle dolu; ertesi gün ezanlar gelmiş olur) ve başlatıcı destekliyorsa
  static Future<bool> _widgetTipDue() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getInt(UsageReviewPrompt.countKey) ?? 0) >= 2 &&
        await canPinHomeWidget();
  }

  // Üretici ipucu: ezanı arka planda kesen üreticilerde (Xiaomi, Huawei…) bir
  // kez Bildirim Kontrolü'ndeki rehbere yönlendirir
  static Future<bool> _vendorTipDue() async {
    final d = await NotificationHealth.readDevice();
    return d != null &&
        NotificationHealth.vendorOf(d.manufacturer, d.brand) !=
            PhoneVendor.generic;
  }

  // Namazdayım ipucu: Android'de ilk kurulum izinleri tamamlandıysa ve özellik
  // henüz açılmadıysa bir kez gösterilir
  static Future<bool> _prayerSilenceTipDue(HomeViewModel viewModel) async {
    if (!HomeView.prayerSilenceTipSupported()) return false;
    if (viewModel.prayerSilence.enabled) return false;
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(permissionsPrimedKey) ?? false;
  }

  String? _computeNextKey(HomeViewModel vm) {
    final times = vm.prayerTimes;
    if (times == null) return null;
    return upcomingPrayer(times, _now())?.key;
  }

  void _openLocationSearch() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const LocationSearchDialog(),
    );
  }

  // Araçlar'daki gibi reklamsız (sorun giderme, izinler, dil)
  void _openSettings() {
    Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => const SettingsView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<HomeViewModel>();
    final loc = AppLocalizations.of(context)!;
    final hasImage = context.watch<ThemeProvider>().backgroundImage != null;
    _nextKey = _computeNextKey(viewModel);

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: _buildAppBar(viewModel, loc),
      body: Stack(
        children: [
          Positioned.fill(
            child: _HeroBackground(nextKey: _nextKey, hasImage: hasImage),
          ),
          SafeArea(
            bottom: false,
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildTimesTab(viewModel, loc, hasImage),
                _buildAlarmsTab(viewModel, loc, hasImage),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    HomeViewModel viewModel,
    AppLocalizations loc,
  ) {
    final theme = Theme.of(context);
    const onHero = Colors.white;
    Widget tabLabel(IconData icon, String text) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: AppSpacing.sm),
        Flexible(
          child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      ],
    );
    return AppBar(
      backgroundColor: Colors.transparent,
      foregroundColor: onHero,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      scrolledUnderElevation: 0,
      automaticallyImplyLeading: false,
      systemOverlayStyle: AppTheme.lightBars,
      centerTitle: true,
      iconTheme: const IconThemeData(color: onHero),
      actionsIconTheme: const IconThemeData(color: onHero),
      title: Text(
        loc.appTitle,
        style: theme.textTheme.titleLarge!.copyWith(
          color: onHero,
          fontWeight: FontWeight.w700,
        ),
      ),
      actions: [
        // Tanıtım turunun ilk adımı (dil Ayarlar'ın ilk satırı)
        AppShowcase(
          showcaseKey: homeLangKey,
          description: loc.showcaseLanguage,
          child: IconButton(
            tooltip: loc.menuTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: _openSettings,
          ),
        ),
        IconButton(
          tooltip: loc.refreshLocation,
          icon: const Icon(Icons.my_location),
          onPressed: () => viewModel.refreshLocationAndTimes(context),
        ),
        const SizedBox(width: AppSpacing.xs),
      ],
      bottom: TabBar(
        controller: _tabController,
        labelColor: onHero,
        unselectedLabelColor: const Color(0xD9FFFFFF),
        indicatorColor: onHero,
        indicatorWeight: 3,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        labelStyle: theme.textTheme.titleSmall!.copyWith(fontSize: 15),
        unselectedLabelStyle: theme.textTheme.titleSmall!.copyWith(
          fontSize: 15,
          fontWeight: FontWeight.w500,
        ),
        tabs: [
          Tab(
            height: 48,
            child: tabLabel(Icons.access_time_filled, loc.tabTimes),
          ),
          AppShowcase(
            showcaseKey: homeAlarmsKey,
            description: loc.showcaseAlarms,
            child: Tab(height: 48, child: tabLabel(Icons.alarm, loc.tabAlarms)),
          ),
        ],
      ),
    );
  }

  // --- Yükleniyor / hata / veri yok: okunur zeminli tam sayfa ---
  Widget? _buildStatus(HomeViewModel viewModel, AppLocalizations loc) {
    if (viewModel.prayerTimes != null) return null;
    Widget child;
    if (viewModel.isLoading) {
      child = LoadingState(message: loc.loading);
    } else if (viewModel.errorMessageKey.isNotEmpty) {
      final locationProblem = const {
        'gpsOff',
        'permissionDenied',
        'locationError',
        'locationFoundNoName',
      }.contains(viewModel.errorMessageKey);
      child = ErrorState(
        message: _errorText(viewModel.errorMessageKey, loc),
        onRetry: () => viewModel.refreshLocationAndTimes(context),
        secondaryLabel: locationProblem ? loc.changeLocation : null,
        onSecondary: locationProblem ? _openLocationSearch : null,
      );
    } else {
      child = EmptyState(
        icon: Icons.location_searching,
        title: loc.noData,
        actionLabel: loc.changeLocation,
        onAction: _openLocationSearch,
      );
    }
    return _SheetSurface(opaque: true, child: child);
  }

  String _errorText(String key, AppLocalizations loc) => switch (key) {
    'noInternet' => loc.noInternet,
    'gpsOff' => loc.gpsOff,
    'permissionDenied' => loc.permissionDenied,
    'locationError' => loc.locationError,
    'internetNeeded' => loc.internetNeeded,
    'locationFoundNoName' => loc.locationFoundNoName,
    _ => loc.timesLoadError,
  };

  Widget _buildTimesTab(
    HomeViewModel viewModel,
    AppLocalizations loc,
    bool hasImage,
  ) {
    final status = _buildStatus(viewModel, loc);
    if (status != null) return status;
    final times = viewModel.prayerTimes!;
    final hasDaily =
        viewModel.dailyAyah != null ||
        (viewModel.dailyHadith?.content ?? '').isNotEmpty;

    final content = Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Bildirim/alarm izni sorunu varsa (yoksa yer kaplamaz)
          AlarmHealthBanner(viewModel: viewModel),
          PrayerTimesGrid(
            prayerTimes: times,
            clock: widget.clock,
            onPrayerTap: (key) => showPrayerAlarmSheet(
              context,
              viewModel: viewModel,
              prayerKey: key,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppShowcase(
            showcaseKey: homeTrackerKey,
            description: loc.showcaseTracker,
            autoScroll: true,
            child: PrayerTrackerRow(prayerTimes: times),
          ),
          if (hasDaily) ...[
            const SizedBox(height: AppSpacing.md),
            AppShowcase(
              showcaseKey: homeStoryKey,
              description: loc.showcaseStory,
              autoScroll: true,
              child: DailyContentRow(
                ayah: viewModel.dailyAyah,
                hadith: viewModel.dailyHadith,
              ),
            ),
          ],
          FeatureTip(
            id: 'prayer_silence',
            icon: Icons.do_not_disturb_on_outlined,
            message: loc.tipPrayerSilence,
            actionLabel: loc.tipPrayerSilenceAction,
            onAction: () => showPrayerSilenceSheet(context),
            when: () => _prayerSilenceTipDue(viewModel),
            padding: const EdgeInsets.only(top: AppSpacing.lg),
          ),
          FeatureTip(
            id: 'vendor_guide',
            icon: Icons.battery_alert_outlined,
            message: loc.tipVendorGuide,
            actionLabel: loc.tipVendorGuideAction,
            onAction: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const NotificationHealthView(),
              ),
            ),
            when: _vendorTipDue,
            padding: const EdgeInsets.only(top: AppSpacing.lg),
          ),
          FeatureTip(
            id: 'home_widget',
            icon: Icons.widgets_outlined,
            message: loc.tipWidget,
            actionLabel: loc.tipWidgetAction,
            onAction: () => showAddWidgetSheet(context),
            when: _widgetTipDue,
            padding: const EdgeInsets.only(top: AppSpacing.lg),
          ),
          TodayHub(clock: widget.clock),
        ],
      ),
    );

    // Zemin tek parça çizilir (içerik + ekranın kalanı): dilim sınırında çizgi olmaz
    final Widget sheet = hasImage
        ? SliverToBoxAdapter(child: content)
        : DecoratedSliver(
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(AppRadius.xl),
              ),
            ),
            sliver: SliverMainAxisGroup(
              slivers: [
                SliverToBoxAdapter(child: content),
                const SliverFillRemaining(
                  hasScrollBody: false,
                  child: SizedBox.shrink(),
                ),
              ],
            ),
          );

    return CustomScrollView(
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(child: _buildHero(viewModel, loc)),
        sheet,
      ],
    );
  }

  String _locationText(HomeViewModel viewModel, AppLocalizations loc) {
    final city = viewModel.city;
    if (city == null || city.isEmpty) return loc.waitingLocation;
    var district = viewModel.district ?? '';
    // "Kadıköy" yerine "İstanbul Kadıköy" gibi gelen ilçe adından il adı atılır
    if (district.toLowerCase().startsWith(city.toLowerCase()) &&
        district.length > city.length) {
      district = district.substring(city.length).trim();
    }
    if (district.isEmpty || district.toLowerCase() == city.toLowerCase()) {
      return city;
    }
    return '$city / $district';
  }

  String _dateText(HomeViewModel viewModel, AppLocalizations loc) {
    final cityNow = PrayerTimeZone.nowIn(
      viewModel.prayerTimes?.timeZone,
      _now(),
    );
    String gregorian;
    try {
      gregorian = DateFormat('d MMMM y', loc.localeName).format(cityNow);
    } catch (_) {
      gregorian = DateFormat('dd.MM.yyyy').format(cityNow);
    }
    final hijri = viewModel.hijriDateText.trim();
    if (hijri.isEmpty) return gregorian;
    // Arapça rakamlarda sıfır (٠) noktaya benzer: ayraç olarak virgül
    final separator = loc.localeName.startsWith('ar') ? '، ' : ' · ';
    return '$gregorian$separator$hijri';
  }

  Widget _buildHero(HomeViewModel viewModel, AppLocalizations loc) {
    final theme = Theme.of(context);
    final colors = PrayerColors.of(context);
    final times = viewModel.prayerTimes!;
    final location = _locationText(viewModel, loc);
    final now = _now();
    final otherZone = PrayerTimeZone.differsFromLocal(times.timeZone, now: now);
    final cityClock = otherZone
        ? formatClockTime(
            PrayerTimeZone.nowIn(times.timeZone, now),
            loc.localeName,
          )
        : null;
    if (otherZone) {
      _cityClockMinute = _minuteOfDay(
        PrayerTimeZone.nowIn(times.timeZone, now),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        AppSpacing.xs,
        AppSpacing.lg,
        AppSpacing.xl,
      ),
      child: Column(
        children: [
          if (viewModel.isLoading)
            const Padding(
              padding: EdgeInsets.only(bottom: AppSpacing.sm),
              child: SizedBox(
                width: 120,
                child: LinearProgressIndicator(
                  minHeight: 3,
                  color: Colors.white,
                  backgroundColor: Color(0x40FFFFFF),
                ),
              ),
            ),
          Tooltip(
            message: loc.changeLocation,
            child: Semantics(
              button: true,
              label: '$location. ${loc.changeLocation}',
              excludeSemantics: true,
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: _openLocationSearch,
                  customBorder: const StadiumBorder(),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSizes.minTouch,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.location_on_outlined,
                            size: 20,
                            color: colors.onHero,
                          ),
                          const SizedBox(width: 6),
                          // Büyük yazıda il / ilçe kesilmez, ikinci satıra iner
                          Flexible(
                            child: Text(
                              location,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleMedium!.copyWith(
                                color: colors.onHero,
                                fontSize: 18,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Icon(
                            Icons.expand_more,
                            size: 20,
                            color: colors.onHeroMuted,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Text(
            _dateText(viewModel, loc),
            textAlign: TextAlign.center,
            style: theme.textTheme.bodyMedium!.copyWith(
              color: colors.onHeroMuted,
            ),
          ),
          if (cityClock != null) ...[
            const SizedBox(height: 2),
            Text(
              loc.cityLocalTime(cityClock),
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall!.copyWith(
                color: colors.onHeroMuted,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          CountdownWidget(prayerTimes: times, clock: widget.clock),
          KerahatCard(prayerTimes: times, onHero: true),
          RamadanCard(prayerTimes: times, clock: widget.clock),
        ],
      ),
    );
  }

  Widget _buildAlarmsTab(
    HomeViewModel viewModel,
    AppLocalizations loc,
    bool hasImage,
  ) {
    final status = _buildStatus(viewModel, loc);
    if (status != null) return status;
    return _SheetSurface(
      opaque: !hasImage,
      child: AlarmSettingsList(
        viewModel: viewModel,
        nextKey: _nextKey,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.lg,
          AppSpacing.xl,
        ),
      ),
    );
  }
}

/// Hero'nun altındaki yuvarlak köşeli zemin (arka plan resminde şeffaf;
/// kartlar zaten opak)
class _SheetSurface extends StatelessWidget {
  final bool opaque;
  final Widget child;

  const _SheetSurface({required this.opaque, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!opaque) return child;
    return Container(
      margin: const EdgeInsets.only(top: AppSpacing.sm),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(AppRadius.xl),
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Sıradaki vakte göre gradyan (gün saatine göre değişir) + yazı için karartma.
/// Arka plan resmi seçiliyse resim MaterialApp'te çizilir; burada sadece karartma.
class _HeroBackground extends StatelessWidget {
  final String? nextKey;
  final bool hasImage;

  const _HeroBackground({required this.nextKey, required this.hasImage});

  static const Map<String, List<Color>> _gradients = {
    'İmsak': [Color(0xFF0D47A1), Color(0xFF42A5F5)],
    'Güneş': [Color(0xFFE65100), Color(0xFFDD2476)],
    'Öğle': [Color(0xFF1E6FA8), Color(0xFF4FB3E0)],
    'İkindi': [Color(0xFF373B44), Color(0xFF4286F4)],
    'Akşam': [Color(0xFF2C3E50), Color(0xFFE0645C)],
    'Yatsı': [Color(0xFF0F2027), Color(0xFF203A43), Color(0xFF2C5364)],
  };

  @override
  Widget build(BuildContext context) {
    final colors = PrayerColors.of(context);
    if (hasImage) {
      return DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            stops: const [0, 0.45, 1],
            colors: [
              colors.heroImageScrim,
              colors.heroImageScrim.withValues(
                alpha: colors.heroImageScrim.a * 0.8,
              ),
              colors.heroImageScrim.withValues(
                alpha: colors.heroImageScrim.a * 0.4,
              ),
            ],
          ),
        ),
      );
    }
    final gradient =
        _gradients[nextKey] ?? const [Color(0xFF00796B), Color(0xFF26A69A)];
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: gradient,
        ),
      ),
      child: ColoredBox(color: colors.heroScrim),
    );
  }
}
