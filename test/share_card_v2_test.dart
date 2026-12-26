import 'dart:io';
import 'dart:math' as math;

import 'package:ezan_saati/core/app_links.dart';
import 'package:ezan_saati/features/common/share_card.dart';
import 'package:ezan_saati/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('tr')}) => MaterialApp(
  locale: locale,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  supportedLocales: AppLocalizations.supportedLocales,
  home: Scaffold(body: Center(child: child)),
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('ShareCardTheme & ShareCardFormat', () {
    test('fromId bilinmeyen değerlerde varsayılana döner', () {
      expect(ShareCardThemeId.fromId(null), ShareCardThemeId.emerald);
      expect(ShareCardThemeId.fromId('unknown'), ShareCardThemeId.emerald);
      expect(ShareCardThemeId.fromId('ivory'), ShareCardThemeId.ivory);

      expect(ShareCardFormat.fromId(null), ShareCardFormat.post);
      expect(ShareCardFormat.fromId('unknown'), ShareCardFormat.post);
      expect(ShareCardFormat.fromId('story'), ShareCardFormat.story);
    });

    test('randomOther hiçbir zaman mevcut temayı geri döndürmez', () {
      final rng = math.Random(42);
      for (final current in ShareCardTheme.all) {
        for (var i = 0; i < 20; i++) {
          final next = ShareCardTheme.randomOther(current, rng);
          expect(next.id, isNot(current.id));
        }
      }
    });
  });

  group('ShareCard 2.0 render ve çoklu dil', () {
    testWidgets(
      '6 tema × 2 oran (4:5 ve 9:16) TR ve AR (RTL) modunda hatasız çizilir',
      (tester) async {
        tester.view.physicalSize = const Size(500, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        for (final locale in const [Locale('tr'), Locale('ar')]) {
          final loc = lookupAppLocalizations(locale);
          for (final cardTheme in ShareCardTheme.all) {
            for (final format in ShareCardFormat.values) {
              await tester.pumpWidget(
                _wrap(
                  ShareCard(
                    title: locale.languageCode == 'ar'
                        ? 'آية اليوم'
                        : 'Günün Ayeti',
                    arabic: 'وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ',
                    message: locale.languageCode == 'ar'
                        ? 'وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ'
                        : 'Nerede olursanız olun O sizinle beraberdir.',
                    source: locale.languageCode == 'ar'
                        ? 'سورة الحديد، ٤'
                        : 'Hadîd Suresi, 4. ayet',
                    footer: loc.shareCardFooter,
                    theme: cardTheme,
                    format: format,
                  ),
                  locale: locale,
                ),
              );
              await tester.pump();
              expect(
                tester.getSize(find.byType(ShareCard)),
                format.size,
                reason:
                    '${locale.languageCode} / ${cardTheme.id.id} / ${format.id}',
              );
              expect(tester.takeException(), isNull);
            }
          }
        }
      },
    );

    testWidgets(
      'karışık dil: Türkçe metin içinde tek Arapça kelime LTR kalır',
      (tester) async {
        const mixed = 'Allah (الله) sabredenlerle beraberdir.';
        final loc = lookupAppLocalizations(const Locale('tr'));

        await tester.pumpWidget(
          _wrap(
            ShareCard(
              title: 'Günün Sözü',
              message: mixed,
              footer: loc.shareCardFooter,
              theme: ShareCardTheme.ivory,
            ),
          ),
        );
        await tester.pump();

        final messageWidget = tester
            .widgetList<RichText>(find.byType(RichText))
            .firstWhere((w) => w.text.toPlainText() == mixed);
        expect(messageWidget.textDirection, TextDirection.ltr);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('showShareCardSheet akışı ve 9:16 PNG export', () {
    testWidgets(
      'tema seçimi, 9:16 geçişi, karıştırma, tercih kaydı ve 1080×1920 PNG üretimi',
      (tester) async {
        tester.view.physicalSize = const Size(412, 915);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final temp = Directory.systemTemp.createTempSync('vaktinde_share_v2');
        addTearDown(() => temp.deleteSync(recursive: true));

        final messenger =
            TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
        MethodCall? shared;
        messenger.setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/path_provider'),
          (call) async => temp.path,
        );
        messenger.setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/share'),
          (call) async {
            shared = call;
            return 'dev.fluttercommunity.plus/share/success';
          },
        );
        addTearDown(() {
          messenger.setMockMethodCallHandler(
            const MethodChannel('plugins.flutter.io/path_provider'),
            null,
          );
          messenger.setMockMethodCallHandler(
            const MethodChannel('dev.fluttercommunity.plus/share'),
            null,
          );
        });

        final loc = lookupAppLocalizations(const Locale('tr'));
        await tester.pumpWidget(
          _wrap(
            Builder(
              builder: (context) => ElevatedButton(
                onPressed: () => showShareCardSheet(
                  context,
                  title: 'Günün Ayeti',
                  arabic: 'وَهُوَ مَعَكُمْ أَيْنَ مَا كُنتُمْ',
                  message: 'Nerede olursanız olun O sizinle beraberdir.',
                  source: 'Hadîd, 4',
                  campaign: 'daily',
                ),
                child: const Text('Ac'),
              ),
            ),
          ),
        );

        // Önizleme alt sayfasını aç
        await tester.tap(find.text('Ac'));
        for (
          var i = 0;
          i < 30 && find.byType(ShareCard).evaluate().isEmpty;
          i++
        ) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump(const Duration(milliseconds: 50));
        }
        await tester.pumpAndSettle();

        var card = tester.widget<ShareCard>(find.byType(ShareCard));
        expect(card.theme?.id, ShareCardThemeId.emerald);
        expect(card.format, ShareCardFormat.post);

        // Fildişi temasına geç
        await tester.tap(find.text(loc.shareThemeIvory));
        await tester.pumpAndSettle();
        card = tester.widget<ShareCard>(find.byType(ShareCard));
        expect(card.theme?.id, ShareCardThemeId.ivory);

        // Karıştır: mevcut Fildişi'nden farklı bir tema gelmeli
        await tester.tap(find.text(loc.shareCardShuffle));
        await tester.pumpAndSettle();
        card = tester.widget<ShareCard>(find.byType(ShareCard));
        final shuffledThemeId = card.theme!.id;
        expect(shuffledThemeId, isNot(ShareCardThemeId.ivory));

        // 9:16 Hikâye oranına geç
        await tester.tap(find.text(loc.shareCardFormatStory));
        await tester.pumpAndSettle();
        card = tester.widget<ShareCard>(find.byType(ShareCard));
        expect(card.format, ShareCardFormat.story);

        // Tercihlerin SharedPreferences'a yazıldığını doğrula
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getString('share_card_theme'), shuffledThemeId.id);
        expect(prefs.getString('share_card_format'), 'story');

        // Paylaş: 1080×1920 PNG üretilip paylaşılmalı
        await tester.ensureVisible(find.text(loc.share).last);
        await tester.pump();
        await tester.tap(find.text(loc.share).last);
        for (var i = 0, after = 0; i < 120 && after < 10; i++) {
          await tester.runAsync(
            () => Future<void>.delayed(const Duration(milliseconds: 20)),
          );
          await tester.pump(const Duration(milliseconds: 50));
          if (shared != null) after++;
        }

        expect(shared?.method, 'shareFiles');
        final args = shared!.arguments as Map;
        expect(
          args['text'],
          'Günün Ayeti · Vaktinde\n${AppLinks.playStoreLink('daily')}',
        );
        final png = File(
          (args['paths'] as List).single as String,
        ).readAsBytesSync();
        final header = ByteData.sublistView(png, 16, 24);
        expect([header.getUint32(0), header.getUint32(4)], [1080, 1920]);
        expect(find.byType(ShareCard), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );

    testWidgets('önizleme paylaşmadan kapatılırsa PNG üretilmez', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(412, 915);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      var shareCalled = false;
      messenger.setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/share'),
        (call) async {
          shareCalled = true;
          return 'dev.fluttercommunity.plus/share/success';
        },
      );
      addTearDown(() {
        messenger.setMockMethodCallHandler(
          const MethodChannel('dev.fluttercommunity.plus/share'),
          null,
        );
      });

      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => showShareCardSheet(
                context,
                title: 'Test',
                message: 'Kısa mesaj',
                campaign: 'daily',
              ),
              child: const Text('Ac'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Ac'));
      for (
        var i = 0;
        i < 30 && find.byType(ShareCard).evaluate().isEmpty;
        i++
      ) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 20)),
        );
        await tester.pump(const Duration(milliseconds: 50));
      }
      await tester.pumpAndSettle();
      expect(find.byType(ShareCard), findsOneWidget);

      // Geri tuşuyla kapat
      final navigator = tester.state<NavigatorState>(find.byType(Navigator));
      navigator.pop();
      await tester.pumpAndSettle();

      expect(find.byType(ShareCard), findsNothing);
      expect(shareCalled, isFalse);
      expect(tester.takeException(), isNull);
    });
  });
}
