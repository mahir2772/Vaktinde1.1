import 'dart:async';

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/widgets.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../data/models/prayer_times_model.dart';
import '../../data/services/prayer_tracker.dart';
import '../../data/services/prayer_tracker_service.dart';
import '../common/app_analytics.dart';

class StreakReviewPrompt {
  StreakReviewPrompt({
    required this.todayTimes,
    this.canPrompt,
    this.delay = const Duration(seconds: 1),
  });

  static const String requestedKey = 'review_requested';
  static const String lastRequestedAtKey = 'review_last_requested_at';
  static const String requestCountKey = 'review_request_count';
  static const Duration retryCooldown = Duration(days: 60);
  static const int maxRequests = 3;
  static const int goalDays = 7;

  final PrayerTimesModel? Function() todayTimes;
  final bool Function()? canPrompt;
  final Duration delay;

  int? _baseline;
  Set<String>? _excusedBaseline;
  int? _replacementsBaseline;
  bool _active = false;
  bool _done = false;
  Future<void> _chain = Future<void>.value();

  static bool _requestedThisRun = false;

  @visibleForTesting
  static void debugReset() => _requestedThisRun = false;

  static bool reachedGoal({required int? before, required int after}) =>
      before != null && after > before && after >= goalDays;

  static bool yesterdayYatsiOngoing(PrayerTimesModel? times, DateTime now) {
    try {
      final parts = times!.imsak!.split(':');
      final imsak = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
      return now.isBefore(imsak);
    } catch (e) {
      return true;
    }
  }

  void start() {
    if (_active) return;
    _active = true;
    PrayerTrackerService.changes.addListener(_onChanged);
    _enqueue();
  }

  void dispose() {
    if (!_active) return;
    _active = false;
    PrayerTrackerService.changes.removeListener(_onChanged);
  }

  @visibleForTesting
  Future<void> get settled => _chain;

  void _onChanged() => _enqueue();

  void _enqueue() {
    _chain = _chain.then((_) => _evaluate());
  }

  Future<void> _evaluate() async {
    if (!_active || _done || _requestedThisRun) return;
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now();
      if (_reviewBlocked(prefs, now)) {
        _done = true;
        return;
      }
      final service = PrayerTrackerService();
      final replacementsBefore = PrayerTrackerService.replacements;
      final log = await service.loadLog();
      final excused = await service.loadExcused();
      final streak = PrayerTracker.streak(
        log,
        now,
        excused: excused,
        yesterdayYatsiOngoing: yesterdayYatsiOngoing(todayTimes(), now),
      );
      final before = _baseline;
      final excusedChanged =
          _excusedBaseline != null && !setEquals(_excusedBaseline, excused);
      final replacements = PrayerTrackerService.replacements;
      final replaced =
          replacements != replacementsBefore ||
          (_replacementsBaseline != null &&
              _replacementsBaseline != replacementsBefore);
      _baseline = streak;
      _excusedBaseline = excused;
      _replacementsBaseline = replacements;
      if (!excusedChanged &&
          !replaced &&
          reachedGoal(before: before, after: streak)) {
        _done = await _requestReview(
          prefs,
          now: now,
          tip: 'seri',
          delay: delay,
          canShow: () => _active && _calmForeground(canPrompt),
        );
      }
    } catch (e) {
      debugPrint('Değerlendirme isteği yapılamadı: $e');
    }
  }
}

class UsageReviewPrompt {
  UsageReviewPrompt({
    this.canPrompt,
    this.delay = const Duration(seconds: 3),
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  static const String countKey = 'usage_days_count';
  static const String lastDayKey = 'usage_last_day';
  static const String opensCountKey = 'usage_opens_count';
  static const int goalDays = 3;
  static const int goalOpens = 5;

  final bool Function()? canPrompt;
  final Duration delay;
  final DateTime Function() _clock;

  AppLifecycleListener? _lifecycle;
  bool _done = false;
  Future<void> _chain = Future<void>.value();

  static ({int count, bool ask}) onOpen({
    required int count,
    required int? lastDay,
    required int today,
    required bool launch,
    int? opens,
  }) {
    final newDay = lastDay != today;
    final next = newDay ? count + 1 : count;
    final enoughOpens = opens == null || opens >= goalOpens;
    return (
      count: next,
      ask: (launch || newDay) && next >= goalDays && enoughOpens,
    );
  }

  void start() {
    if (_lifecycle != null) return;
    _lifecycle = AppLifecycleListener(onResume: () => _enqueue(launch: false));
    _enqueue(launch: true);
  }

  void dispose() {
    _lifecycle?.dispose();
    _lifecycle = null;
  }

  @visibleForTesting
  Future<void> get settled => _chain;

  void _enqueue({required bool launch}) {
    _chain = _chain.then((_) => _evaluate(launch: launch));
  }

  Future<void> _evaluate({required bool launch}) async {
    if (_lifecycle == null || _done || StreakReviewPrompt._requestedThisRun) {
      return;
    }
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = _clock();
      if (_reviewBlocked(prefs, now)) {
        _done = true;
        return;
      }
      if (!_inForeground()) return;
      final today = PrayerTracker.epochDay(now);
      final before = prefs.getInt(countKey) ?? 0;
      final opens = (prefs.getInt(opensCountKey) ?? 0) + 1;
      final open = onOpen(
        count: before,
        lastDay: prefs.getInt(lastDayKey),
        today: today,
        launch: launch,
        opens: opens,
      );
      await Future.wait([
        prefs.setInt(opensCountKey, opens),
        if (open.count != before) ...[
          prefs.setInt(countKey, open.count),
          prefs.setInt(lastDayKey, today),
        ],
      ]);
      if (open.ask) {
        _done = await _requestReview(
          prefs,
          now: now,
          tip: 'kullanim',
          delay: delay,
          canShow: () => _lifecycle != null && _calmForeground(canPrompt),
        );
      }
    } catch (e) {
      debugPrint('Değerlendirme isteği yapılamadı: $e');
    }
  }
}

bool _reviewBlocked(SharedPreferences prefs, DateTime now) {
  final lastAt = prefs.getInt(StreakReviewPrompt.lastRequestedAtKey);
  if (lastAt != null) {
    final count = prefs.getInt(StreakReviewPrompt.requestCountKey) ?? 1;
    if (count >= StreakReviewPrompt.maxRequests) return true;
    final elapsed = now.millisecondsSinceEpoch - lastAt;
    if (elapsed >= 0 &&
        elapsed < StreakReviewPrompt.retryCooldown.inMilliseconds) {
      return true;
    }
    return false;
  }
  return prefs.getBool(StreakReviewPrompt.requestedKey) ?? false;
}

bool _inForeground() {
  final state = WidgetsBinding.instance.lifecycleState;
  return state == null || state == AppLifecycleState.resumed;
}

bool _calmForeground(bool Function()? canPrompt) =>
    _inForeground() && (canPrompt?.call() ?? true);

Future<bool> _requestReview(
  SharedPreferences prefs, {
  required DateTime now,
  required String tip,
  required Duration delay,
  required bool Function() canShow,
}) async {
  if (delay > Duration.zero) await Future<void>.delayed(delay);
  if (!canShow() || StreakReviewPrompt._requestedThisRun) return false;
  final review = InAppReview.instance;
  if (!await review.isAvailable()) {
    StreakReviewPrompt._requestedThisRun = true;
    unawaited(
      AppAnalytics.logEvent(
        name: 'puan_istendi',
        parameters: {'tip': tip, 'sonuc': 'musait_degil'},
      ),
    );
    return false;
  }
  if (!canShow() || StreakReviewPrompt._requestedThisRun) return false;
  StreakReviewPrompt._requestedThisRun = true;
  final nextCount = (prefs.getInt(StreakReviewPrompt.requestCountKey) ?? 0) + 1;
  await Future.wait([
    prefs.setBool(StreakReviewPrompt.requestedKey, true),
    prefs.setInt(
      StreakReviewPrompt.lastRequestedAtKey,
      now.millisecondsSinceEpoch,
    ),
    prefs.setInt(StreakReviewPrompt.requestCountKey, nextCount),
  ]);
  try {
    await review.requestReview();
    unawaited(
      AppAnalytics.logEvent(
        name: 'puan_istendi',
        parameters: {'tip': tip, 'sonuc': 'basarili'},
      ),
    );
  } catch (e) {
    debugPrint('Değerlendirme akışı başlatılamadı: $e');
    unawaited(
      AppAnalytics.logEvent(
        name: 'puan_istendi',
        parameters: {'tip': tip, 'sonuc': 'hata'},
      ),
    );
  }
  return true;
}
