import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'http_client.dart';

typedef RatesHttpGet =
    Future<http.Response> Function(Uri url, {Map<String, String>? headers});

/// Zekat hesaplayıcı için sıfır API anahtarlı kur servisi.
///
/// Kurlar GitHub Actions ile günde 4 kez TCMB + açık piyasa verilerinden
/// üretilip statik JSON olarak yayınlanır; istemci tarafında hiçbir API key
/// gerekmez. Ağ yoksa son 7 gün içinde cihazda saklanan geçerli kurlar kullanılır.
class EconomyService {
  static const String gold24kKey = '24 Ayar Gram Altın';
  static const String silverGramKey = 'Gümüş (Gram)';

  static const String _cacheKey = 'zakat_rates_cache_v1';
  static const Duration _maxCacheAge = Duration(days: 7);

  static final List<Uri> _endpoints = [
    Uri.parse('https://mahir2772.github.io/vaktinde-rates/rates.json'),
    Uri.parse(
      'https://raw.githubusercontent.com/mahir2772/vaktinde-rates/main/docs/rates.json',
    ),
  ];

  static const Map<String, String> _currencyKeys = {
    'USD': 'Amerikan Doları (USD)',
    'EUR': 'Euro (EUR)',
    'CHF': 'İsviçre Frangı (CHF)',
    'GBP': 'İngiliz Sterlini (GBP)',
    'JPY': 'Japon Yeni (JPY)',
    'SAR': 'Suudi Arabistan Riyali (SAR)',
    'AUD': 'Avustralya Doları (AUD)',
    'CAD': 'Kanada Doları (CAD)',
    'RUB': 'Rus Rublesi (RUB)',
    'AZN': 'Azerbaycan Manatı (AZN)',
    'CNY': 'Çin Yuanı (CNY)',
    'RON': 'Romanya Leyi (RON)',
    'AED': 'BAE Dirhemi (AED)',
    'BGN': 'Bulgar Levası (BGN)',
    'KWD': 'Kuveyt Dinarı (KWD)',
  };

  final RatesHttpGet _get;
  final DateTime Function() _now;

  EconomyService({RatesHttpGet? fetcher, DateTime Function()? now})
    : _get = fetcher ?? httpGet,
      _now = now ?? DateTime.now;

  Future<Map<String, double>> getLiveRates() async {
    // 1. Birincil (GitHub Pages CDN) ve yedek (GitHub Raw) uç noktaları dene
    for (final url in _endpoints) {
      try {
        final response = await _get(
          url,
          headers: const {'accept': 'application/json'},
        );
        if (response.statusCode != 200) continue;

        final parsed = _parseRatesJson(response.body);
        if (parsed.containsKey(gold24kKey)) {
          await _writeCache(response.body);
          return parsed;
        }
      } catch (e) {
        debugPrint('Ekonomi kuru alınamadı ($url): $e');
      }
    }

    // 2. Ağ yoksa cihazdaki son geçerli önbelleğe dön (en fazla 7 günlük)
    return _readCache();
  }

  Map<String, double> _parseRatesJson(String rawBody) {
    final rates = <String, double>{};
    final decoded = json.decode(rawBody);
    if (decoded is! Map<String, dynamic>) return rates;

    final metals = decoded['metals'];
    if (metals is Map<String, dynamic>) {
      final gramFiyati = _parsePrice(metals['gold24kGram']);
      if (gramFiyati > 0) {
        // Diyanet İşleri Başkanlığı altın ve ziynet has ağırlık oranları
        rates[gold24kKey] = gramFiyati;
        rates['22 Ayar Gram Altın'] = gramFiyati * (22 / 24);
        rates['Ata Toptan'] = gramFiyati * 6.6146;
        rates['Ata Cumhuriyet'] = gramFiyati * 6.6146;
        rates['22 Ayar Bilezik'] = gramFiyati * (22 / 24);
        rates['18 Ayar Altın'] = gramFiyati * (18 / 24);
        rates['14 Ayar Altın'] = gramFiyati * (14 / 24);
        rates['Çeyrek Altın'] = gramFiyati * 1.6065;
        rates['Yarım Altın'] = gramFiyati * 3.213;
        rates['Teklik (Tam) Altın'] = gramFiyati * 6.426;
        rates['Gremse Altın'] = gramFiyati * 16.065;
        rates['Ata Beşli'] = gramFiyati * 33.073;
        rates['Reşat Altın'] = gramFiyati * 6.6146;
        rates['Hamit Altın'] = gramFiyati * 6.6146;
      }

      final silverGram = _parsePrice(metals['silverGram']);
      if (silverGram > 0) {
        rates[silverGramKey] = silverGram;
      }
    }

    final currencies = decoded['currencies'];
    if (currencies is Map<String, dynamic>) {
      for (final entry in _currencyKeys.entries) {
        final value = _parsePrice(currencies[entry.key]);
        if (value > 0) {
          rates[entry.value] = value;
        }
      }
    }

    return rates;
  }

  Future<void> _writeCache(String rawBody) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final payload = json.encode({
        'savedAt': _now().toUtc().toIso8601String(),
        'body': rawBody,
      });
      await prefs.setString(_cacheKey, payload);
    } catch (_) {
      // Önbellek yazılamazsa canlı sonucu engelleme
    }
  }

  Future<Map<String, double>> _readCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString(_cacheKey);
      if (cached == null || cached.isEmpty) return {};

      final envelope = json.decode(cached);
      if (envelope is! Map<String, dynamic>) return {};

      final savedAtRaw = envelope['savedAt'];
      final body = envelope['body'];
      if (savedAtRaw is! String || body is! String) return {};

      final savedAt = DateTime.tryParse(savedAtRaw);
      if (savedAt == null) return {};

      final age = _now().toUtc().difference(savedAt).abs();
      if (age > _maxCacheAge) return {};

      return _parseRatesJson(body);
    } catch (_) {
      return {};
    }
  }

  double _parsePrice(dynamic price) {
    if (price == null) return 0.0;
    if (price is num) {
      final v = price.toDouble();
      return (v.isNaN || v.isInfinite || v <= 0) ? 0.0 : v;
    }
    if (price is String) {
      final clean = price.trim().replaceAll(',', '.');
      final v = double.tryParse(clean) ?? 0.0;
      return (v.isNaN || v.isInfinite || v <= 0) ? 0.0 : v;
    }
    return 0.0;
  }
}