import 'dart:convert';

import 'package:ezan_saati/data/services/economy_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

const String _sampleRatesJson = '''
{
  "version": 1,
  "updatedAt": "2026-12-26T18:02:28Z",
  "base": "TRY",
  "metals": {
    "gold24kGram": 6000.0,
    "silverGram": 70.54
  },
  "currencies": {
    "USD": 51.5,
    "EUR": 55.2,
    "CHF": 59.8,
    "GBP": 66.0,
    "JPY": 0.32,
    "SAR": 13.7,
    "AUD": 33.7,
    "CAD": 36.0,
    "RUB": 0.63,
    "AZN": 30.5,
    "CNY": 7.75,
    "RON": 10.37,
    "AED": 14.11,
    "BGN": 28.46,
    "KWD": 167.16
  }
}
''';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'canlı JSON tüm 14 altın türünü, gümüşü ve 15 dövizi hesaplar',
    () async {
      final service = EconomyService(
        fetcher: (url, {headers}) async => http.Response(
          _sampleRatesJson,
          200,
          headers: {'content-type': 'application/json; charset=utf-8'},
        ),
      );

      final rates = await service.getLiveRates();

      expect(rates[EconomyService.gold24kKey], 6000.0);
      expect(rates['22 Ayar Gram Altın'], closeTo(5500.0, 0.01));
      expect(rates['Çeyrek Altın'], closeTo(6000.0 * 1.6065, 0.01));
      expect(rates['Ata Cumhuriyet'], closeTo(6000.0 * 6.6146, 0.01));
      expect(rates[EconomyService.silverGramKey], 70.54);
      expect(rates['Amerikan Doları (USD)'], 51.5);
      expect(rates['Kuveyt Dinarı (KWD)'], 167.16);
      // 14 altın + 1 gümüş + 15 döviz = 30 kalem
      expect(rates.length, 30);
    },
  );

  test('birincil CDN düşerse yedek GitHub Raw URL üzerinden çeker', () async {
    final called = <String>[];
    final service = EconomyService(
      fetcher: (url, {headers}) async {
        called.add(url.host);
        if (url.host.contains('github.io')) {
          return http.Response('err', 503);
        }
        return http.Response(_sampleRatesJson, 200);
      },
    );

    final rates = await service.getLiveRates();

    expect(called.length, 2);
    expect(rates[EconomyService.gold24kKey], 6000.0);
  });

  test(
    'çevrimdışı durumda 7 gün içindeki önbelleği döner, eski önbelleği reddeder',
    () async {
      final t0 = DateTime.utc(2026, 12, 26, 18);
      final online = EconomyService(
        now: () => t0,
        fetcher: (url, {headers}) async => http.Response(_sampleRatesJson, 200),
      );
      expect((await online.getLiveRates())[EconomyService.gold24kKey], 6000.0);

      // 3 gün sonra internet yok: önbellekten dönmeli
      final offlineRecent = EconomyService(
        now: () => t0.add(const Duration(days: 3)),
        fetcher: (url, {headers}) async => throw Exception('offline'),
      );
      final cached = await offlineRecent.getLiveRates();
      expect(cached[EconomyService.gold24kKey], 6000.0);
      expect(cached[EconomyService.silverGramKey], 70.54);

      // 9 gün sonra internet yok: eski kur zekat hesabını yanıltmasın diye boş dönmeli
      final offlineStale = EconomyService(
        now: () => t0.add(const Duration(days: 9)),
        fetcher: (url, {headers}) async => throw Exception('offline'),
      );
      expect(await offlineStale.getLiveRates(), isEmpty);
    },
  );

  test('ağ ve önbellek yoksa boş harita döner (elle giriş modu)', () async {
    final service = EconomyService(
      fetcher: (url, {headers}) async =>
          http.Response(json.encode({'broken': true}), 200),
    );

    expect(await service.getLiveRates(), isEmpty);
  });
}
