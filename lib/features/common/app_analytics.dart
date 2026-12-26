import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum ConsentRequirement { pending, required, notRequired, unknown }

@immutable
class AnalyticsConsent {
  const AnalyticsConsent({
    required this.analyticsStorage,
    required this.adStorage,
    required this.adUserData,
    required this.adPersonalization,
  });

  static const AnalyticsConsent granted = AnalyticsConsent(
    analyticsStorage: true,
    adStorage: true,
    adUserData: true,
    adPersonalization: true,
  );

  static const AnalyticsConsent denied = AnalyticsConsent(
    analyticsStorage: false,
    adStorage: false,
    adUserData: false,
    adPersonalization: false,
  );

  final bool analyticsStorage;
  final bool adStorage;
  final bool adUserData;
  final bool adPersonalization;

  factory AnalyticsConsent.fromTcf({
    required int? gdprApplies,
    required String? purposeConsents,
    required ConsentRequirement requirement,
    required bool updated,
  }) {
    if (gdprApplies == 0) return granted;
    if (requirement == ConsentRequirement.pending) return denied;
    if (gdprApplies == 1) {
      final purposes = purposeConsents ?? '';
      bool purpose(int n) => purposes.length >= n && purposes[n - 1] == '1';
      final storage = purpose(1);
      final personalized = storage && purpose(3) && purpose(4);
      return AnalyticsConsent(
        analyticsStorage: storage,
        adStorage: storage,
        adUserData: personalized,
        adPersonalization: personalized,
      );
    }
    return updated && requirement == ConsentRequirement.notRequired
        ? granted
        : denied;
  }

  @override
  bool operator ==(Object other) =>
      other is AnalyticsConsent &&
      other.analyticsStorage == analyticsStorage &&
      other.adStorage == adStorage &&
      other.adUserData == adUserData &&
      other.adPersonalization == adPersonalization;

  @override
  int get hashCode =>
      Object.hash(analyticsStorage, adStorage, adUserData, adPersonalization);

  @override
  String toString() =>
      'AnalyticsConsent(analyticsStorage: $analyticsStorage, adStorage: '
      '$adStorage, adUserData: $adUserData, adPersonalization: '
      '$adPersonalization)';
}

class AppAnalytics {
  AppAnalytics._();

  static const Set<String> allowedParameters = {
    'tip',
    'sonuc',
    'ekran',
    'adim',
  };

  static const String internalOptOutKey = 'internal_analytics_opt_out';

  static bool _internalOptOut = false;

  static bool get isInternalOptOut => _internalOptOut;

  @visibleForTesting
  static Future<void> Function(String name, Map<String, Object>? parameters)
  sink = _firebase;

  @visibleForTesting
  static Future<void> Function(String screenName) screenSink =
      _firebaseScreenView;

  @visibleForTesting
  static Future<void> Function(AnalyticsConsent consent) consentSink =
      _firebaseConsent;

  @visibleForTesting
  static Future<void> Function(bool enabled) collectionSink =
      _firebaseCollection;

  @visibleForTesting
  static void debugReset() => _internalOptOut = false;

  static Future<void> _firebase(
    String name,
    Map<String, Object>? parameters,
  ) async {
    if (Firebase.apps.isEmpty) return;
    await FirebaseAnalytics.instance.logEvent(
      name: name,
      parameters: parameters,
    );
  }

  static Future<void> _firebaseScreenView(String screenName) async {
    if (Firebase.apps.isEmpty) return;
    await FirebaseAnalytics.instance.logScreenView(screenName: screenName);
  }

  static Future<void> _firebaseConsent(AnalyticsConsent consent) async {
    if (Firebase.apps.isEmpty) return;
    await FirebaseAnalytics.instance.setConsent(
      analyticsStorageConsentGranted: consent.analyticsStorage,
      adStorageConsentGranted: consent.adStorage,
      adUserDataConsentGranted: consent.adUserData,
      adPersonalizationSignalsConsentGranted: consent.adPersonalization,
    );
  }

  static Future<void> _firebaseCollection(bool enabled) async {
    if (Firebase.apps.isEmpty) return;
    await FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(enabled);
  }

  static List<NavigatorObserver> createNavigatorObservers() {
    try {
      if (Firebase.apps.isEmpty) return const [];
      return [FirebaseAnalyticsObserver(analytics: FirebaseAnalytics.instance)];
    } catch (_) {
      return const [];
    }
  }

  static Future<bool> initInternalOptOut() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _internalOptOut = prefs.getBool(internalOptOutKey) ?? false;
      if (_internalOptOut) {
        await collectionSink(false);
      }
    } catch (e) {
      debugPrint('Analytics dahili bayrağı okunamadı: $e');
    }
    return _internalOptOut;
  }

  static Future<bool> setInternalOptOut(bool optOut) async {
    _internalOptOut = optOut;
    try {
      final prefs = await SharedPreferences.getInstance();
      if (optOut) {
        await prefs.setBool(internalOptOutKey, true);
        await collectionSink(false);
      } else {
        await prefs.remove(internalOptOutKey);
        if (!kDebugMode) {
          await collectionSink(true);
        }
      }
    } catch (e) {
      debugPrint('Analytics dahili bayrağı kaydedilemedi: $e');
    }
    return _internalOptOut;
  }

  static Future<void> logEvent({
    required String name,
    Map<String, Object>? parameters,
  }) async {
    if (_internalOptOut) return;
    final safe = <String, Object>{
      for (final entry in (parameters ?? const <String, Object>{}).entries)
        if (allowedParameters.contains(entry.key)) entry.key: entry.value,
    };
    try {
      await sink(name, safe.isEmpty ? null : safe);
    } catch (e) {
      debugPrint('Analytics olayı gönderilemedi: $e');
    }
  }

  static Future<void> logScreenView(String screenName) async {
    if (_internalOptOut) return;
    try {
      await screenSink(screenName);
    } catch (e) {
      debugPrint('Analytics ekran görüntüsü gönderilemedi: $e');
    }
  }

  static Future<void> logFeatureOpen(String feature) async {
    await logScreenView(feature);
    await logEvent(name: 'ozellik_acildi', parameters: {'ekran': feature});
  }

  static Future<void> applyConsent(
    AnalyticsConsent consent, {
    bool enableCollection = false,
  }) async {
    final effective = _internalOptOut ? AnalyticsConsent.denied : consent;
    try {
      await consentSink(effective).timeout(const Duration(seconds: 5));
      if (enableCollection && !_internalOptOut) {
        await collectionSink(true).timeout(const Duration(seconds: 5));
      }
    } catch (e) {
      debugPrint('Analytics izni verilemedi: $e');
    }
  }
}
