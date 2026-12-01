import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app_analytics.dart';

class LanguageProvider extends ChangeNotifier {
  static const Set<String> supportedCodes = {'tr', 'en', 'de', 'fr', 'ar'};

  Locale _locale;
  bool _isLanguageSelected;

  Locale get locale => _locale;
  bool get isLanguageSelected => _isLanguageSelected;

  LanguageProvider({
    Locale initialLocale = const Locale('tr'),
    bool initialSelected = false,
    bool loadOnCreate = true,
  }) : _locale = initialLocale,
       _isLanguageSelected = initialSelected {
    if (loadOnCreate) {
      _loadLanguage();
    }
  }

  /// Açılışta (main.dart, BackgroundManager sonrası): ilk kurulumda telefonun
  /// dili desteklenen 5 dilden biriyse dil seçimi ekranını atlar ve o dili
  /// kaydeder. Desteklenmiyorsa dil seçimi ekranı açılır.
  static Future<({Locale locale, bool selected})> prepare({
    Locale? deviceLocale,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final savedSelected = prefs.getBool('is_language_selected');
    final savedCode = prefs.getString('language_code');

    if (savedSelected == true) {
      return (
        locale: Locale(supportedCodes.contains(savedCode) ? savedCode! : 'tr'),
        selected: true,
      );
    }

    if (savedSelected == null) {
      final code =
          (deviceLocale ?? PlatformDispatcher.instance.locale).languageCode;
      if (supportedCodes.contains(code)) {
        final effective = supportedCodes.contains(savedCode)
            ? savedCode!
            : code;
        await prefs.setString('language_code', effective);
        await prefs.setBool('is_language_selected', true);
        unawaited(
          AppAnalytics.logEvent(
            name: 'dil_secildi',
            parameters: {'tip': 'otomatik'},
          ),
        );
        return (locale: Locale(effective), selected: true);
      }
    }

    return (
      locale: Locale(supportedCodes.contains(savedCode) ? savedCode! : 'tr'),
      selected: false,
    );
  }

  // Hafızadan dili ve seçim durumunu yükle
  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();

    // 1. Dil daha önce seçilmiş mi?
    _isLanguageSelected = prefs.getBool('is_language_selected') ?? false;

    // 2. Hangi dil seçilmiş?
    String? languageCode = prefs.getString('language_code');
    if (languageCode != null) {
      _locale = Locale(languageCode);
    } else {
      // Hiç seçilmediyse varsayılan TR
      _locale = const Locale('tr');
    }
    notifyListeners();
  }

  /// Yedekten geri yüklemeden sonra kayıttan yeniden okunur
  Future<void> reload() => _loadLanguage();

  // Dili değiştir ve hafızaya kaydet
  Future<void> setLanguage(Locale locale) async {
    _locale = locale;
    _isLanguageSelected = true; // Artık seçim yapıldı sayıyoruz
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language_code', locale.languageCode);
    await prefs.setBool('is_language_selected', true);
  }
}
