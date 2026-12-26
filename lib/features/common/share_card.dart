import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ezan_saati/core/app_links.dart';
import 'package:ezan_saati/core/ui/ui.dart';
import 'package:ezan_saati/l10n/app_localizations.dart';

import 'app_analytics.dart';
import 'share_card_style.dart';

import 'share_card_sheet.dart';

export 'share_card_sheet.dart';
export 'share_card_style.dart';

/// Paylaşım metninin sonu: "<başlık> · Vaktinde" + kampanyalı Play bağlantısı
/// ([campaign]: friday / daily / greeting)
String shareCaption(String title, String campaign) =>
    '$title · Vaktinde\n${AppLinks.playStoreLink(campaign)}';

final RegExp _arabicLetters = RegExp(
  r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF]',
);
final RegExp _latinLetters = RegExp(r'[A-Za-z\u00C0-\u024F]');

/// Metnin ağırlıklı olarak Arapça karakterlerden oluşup oluşmadığını kontrol eder.
/// Karışık metinlerde (ör. Türkçe meal içinde tek Arapça kelime) yönü bozmaz.
bool _isArabic(String text) {
  final arabicCount = _arabicLetters.allMatches(text).length;
  if (arabicCount == 0) return false;
  final latinCount = _latinLetters.allMatches(text).length;
  return arabicCount >= latinCount;
}

/// Kart metninin seçili formata sığma durumu (önizleme uyarısı için)
enum ShareCardFitStatus {
  /// Metin (ve varsa Arapçası) eksiksiz sığdı
  ok,

  /// Yer darlığından Arapça metin çıkarıldı
  arabicDropped,

  /// En küçük ölçekte bile sığmadığı için sonu (…) ile kısaltıldı
  truncated,
}

/// Paylaşılan resim kartı:
/// - Varsayılan (`theme == null`, `format == ShareCardFormat.post`): 4:5
///   (360×450; ×3 = 1080×1350 px) klasik marka gradyanı.
/// - Temalı (`theme != null`): 6 WCAG-uyumlu tema paleti, kodsal CustomPainter
///   motifi ve 4:5 (1080×1350) / 9:16 (1080×1920) oran desteği.
/// Renkler uygulama temasından bağımsızdır: resim her cihazda aynı görünür.
class ShareCard extends StatelessWidget {
  static const double width = 360;
  static const double height = 450;

  /// Altbilgideki uygulama simgesi (paylaşmadan önce önbelleğe alınır)
  static const ImageProvider logo = ResizeImage(
    AssetImage('assets/icon/icon.png'),
    width: 144,
  );

  final String title;
  final String message;

  /// Ayetin Arapçası (mealin üstünde)
  final String? arabic;

  /// Sure/ayet ya da hadis kaynağı
  final String? source;
  final String footer;

  /// `null` ise klasik tasarım çizilir (mevcut testlerle tam uyumlu).
  final ShareCardTheme? theme;

  /// Kart oranı (varsayılan: 4:5 gönderi).
  final ShareCardFormat format;

  /// Önizleme ekranında metin sığma durumunu bildirmek için (isteğe bağlı).
  final ValueChanged<ShareCardFitStatus>? onFitStatus;

  const ShareCard({
    super.key,
    required this.title,
    required this.message,
    this.arabic,
    this.source,
    required this.footer,
    this.theme,
    this.format = ShareCardFormat.post,
    this.onFitStatus,
  });

  @override
  Widget build(BuildContext context) {
    final t = theme;
    final cardSize = format.size;
    final fgColor = t?.foreground ?? Colors.white;
    final titleColor = t?.accent ?? Colors.white.withValues(alpha: 0.85);
    final accentBarColor = t != null
        ? t.accent.withValues(alpha: 0.65)
        : Colors.white.withValues(alpha: 0.5);
    final sourceColor = t?.secondary ?? Colors.white.withValues(alpha: 0.8);
    final dividerColor = t != null
        ? t.ornament.withValues(alpha: t.isDark ? 0.35 : 0.45)
        : Colors.white.withValues(alpha: 0.2);
    final footerColor = t?.secondary ?? Colors.white;

    // Arapça harfler (başlık, kaynak, altbilgi) de Amiri ile çizilir
    final base = Theme.of(context).textTheme.bodyMedium!.copyWith(
      color: fgColor,
      fontFamilyFallback: const [
        AppTheme.arabicFamily,
        ...AppTheme.fontFallback,
      ],
    );

    Widget circle(double size) => Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white.withValues(alpha: 0.06),
      ),
    );

    final isTitleArabic = _isArabic(title);

    return SizedBox(
      width: cardSize.width,
      height: cardSize.height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: t != null
                ? [t.backgroundStart, t.backgroundEnd]
                : const [AppColors.brand, AppColors.darkPrimaryContainer],
          ),
        ),
        child: Material(
          type: MaterialType.transparency,
          child: Stack(
            fit: StackFit.expand,
            children: [
              if (t == null) ...[
                Positioned(top: -80, right: -60, child: circle(220)),
                Positioned(bottom: -100, left: -70, child: circle(260)),
              ] else
                CustomPaint(
                  painter: t.createPainter(
                    textDirection: Directionality.of(context),
                  ),
                ),
              Padding(
                padding: t != null
                    ? format.contentPadding
                    : const EdgeInsets.all(AppSpacing.xl),
                child: Column(
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      textDirection: isTitleArabic
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      style: base.copyWith(
                        fontSize: t != null ? (isTitleArabic ? 16 : 13.5) : 15,
                        fontWeight: FontWeight.w600,
                        letterSpacing: t != null && !isTitleArabic ? 0.6 : 0,
                        color: titleColor,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      width: t != null ? 40 : 36,
                      height: t != null ? 2 : 3,
                      decoration: BoxDecoration(
                        color: accentBarColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Expanded(
                      child: _CardText(
                        arabic: arabic,
                        message: message,
                        source: source,
                        base: base,
                        sourceColor: sourceColor,
                        onFitStatus: onFitStatus,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Divider(
                      height: 1,
                      thickness: t != null ? 0.8 : 1,
                      indent: t != null ? 24 : 0,
                      endIndent: t != null ? 24 : 0,
                      color: dividerColor,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (t != null)
                          Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(
                                color: t.ornament.withValues(
                                  alpha: t.isDark ? 0.35 : 0.4,
                                ),
                                width: 0.8,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: const Image(
                              image: logo,
                              width: 24,
                              height: 24,
                              fit: BoxFit.cover,
                            ),
                          )
                        else
                          const Image(image: logo, width: 28, height: 28),
                        const SizedBox(width: AppSpacing.sm),
                        Flexible(
                          child: Text(
                            footer,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: base.copyWith(
                              fontSize: t != null ? 12.5 : 14,
                              fontWeight: FontWeight.w600,
                              color: footerColor,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartın metni, sığan en büyük boyutta: önce Arapçasıyla, sığmazsa
/// Arapçasız %100'den %60'a küçültülür; yine sığmazsa satır sınırı (…).
class _CardText extends StatelessWidget {
  static const double _minScale = 0.6;
  static const double _gap = AppSpacing.lg;

  final String? arabic;
  final String message;
  final String? source;
  final TextStyle base;
  final Color sourceColor;
  final ValueChanged<ShareCardFitStatus>? onFitStatus;

  const _CardText({
    required this.arabic,
    required this.message,
    required this.source,
    required this.base,
    required this.sourceColor,
    this.onFitStatus,
  });

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final arabicText = arabic?.trim() ?? '';
    final messageText = message.trim();
    final sourceText = (source?.trim() ?? '').isEmpty
        ? ''
        : '— ${source!.trim()}';
    final hasArabic = arabicText.isNotEmpty && arabicText != messageText;

    TextStyle arabicStyle(double scale) => base.copyWith(
      fontFamily: AppTheme.arabicFamily,
      fontSize: 24 * scale,
      height: 1.8,
    );
    TextStyle messageStyle(double scale) => _isArabic(messageText)
        ? arabicStyle(scale * 26 / 24).copyWith(height: 1.7)
        : base.copyWith(
            fontSize: 21 * scale,
            fontWeight: FontWeight.w500,
            height: 1.45,
          );
    final sourceStyle = base.copyWith(
      // Amiri'nin harfleri küçük: Arapça kaynak (sure adı) biraz büyük
      fontSize: _isArabic(sourceText) ? 16 : 13,
      fontWeight: FontWeight.w500,
      color: sourceColor,
    );

    TextDirection direction(String text) =>
        _isArabic(text) ? TextDirection.rtl : TextDirection.ltr;
    // Çizim (RichText) ve ölçüm (TextPainter) aynı ayarlarla
    Widget paragraph(String text, TextStyle style, {int? maxLines}) => RichText(
      text: TextSpan(text: text, style: style),
      textAlign: TextAlign.center,
      textDirection: direction(text),
      textScaler: scaler,
      maxLines: maxLines,
      overflow: maxLines == null ? TextOverflow.clip : TextOverflow.ellipsis,
    );

    return LayoutBuilder(
      builder: (context, box) {
        double heightOf(String text, TextStyle style, {int? maxLines}) {
          final painter = TextPainter(
            text: TextSpan(text: text, style: style),
            textAlign: TextAlign.center,
            textDirection: direction(text),
            textScaler: scaler,
            maxLines: maxLines,
            ellipsis: maxLines == null ? null : '…',
          )..layout(maxWidth: box.maxWidth);
          final height = painter.height;
          painter.dispose();
          return height;
        }

        final available =
            box.maxHeight -
            (sourceText.isEmpty
                ? 0
                : heightOf(sourceText, sourceStyle, maxLines: 2) + _gap);

        ({double scale, bool withArabic})? fit() {
          for (final withArabic in [if (hasArabic) true, false]) {
            for (var step = 0; step <= 8; step++) {
              final scale = 1 - step * 0.05;
              var h = heightOf(messageText, messageStyle(scale));
              if (withArabic) {
                h += heightOf(arabicText, arabicStyle(scale)) + _gap;
              }
              if (h <= available) return (scale: scale, withArabic: withArabic);
            }
          }
          return null;
        }

        final fitted = fit();
        final scale = fitted?.scale ?? _minScale;
        int? maxLines;
        if (fitted == null) {
          // En küçük boyutta da sığmıyor: sığan satır kadar (…)
          var lines = 1;
          final style = messageStyle(scale);
          while (heightOf(messageText, style, maxLines: lines + 1) <=
              available) {
            lines++;
          }
          maxLines = lines;
        }

        if (onFitStatus != null) {
          final status = fitted == null
              ? ShareCardFitStatus.truncated
              : (hasArabic && !fitted.withArabic)
              ? ShareCardFitStatus.arabicDropped
              : ShareCardFitStatus.ok;
          WidgetsBinding.instance.addPostFrameCallback((_) {
            onFitStatus!(status);
          });
        }

        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (fitted?.withArabic ?? false) ...[
                paragraph(arabicText, arabicStyle(scale)),
                const SizedBox(height: _gap),
              ],
              paragraph(messageText, messageStyle(scale), maxLines: maxLines),
              if (sourceText.isNotEmpty) ...[
                const SizedBox(height: _gap),
                paragraph(sourceText, sourceStyle, maxLines: 2),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Mesaj kartı (Cuma mesajları, tebrikler): metin + Kopyala / Metni paylaş /
/// Resimli paylaş. [title]: resimli kartın başlığı ve paylaşım metninin imzası.
class MessageCard extends StatelessWidget {
  final String message;
  final String title;
  final String campaign;

  /// Sağ üstte sıra ("3 / 103")
  final String? position;

  const MessageCard({
    super.key,
    required this.message,
    required this.title,
    required this.campaign,
    this.position,
  });

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(Icons.format_quote, color: scheme.primary, size: 28),
              const Spacer(),
              if (position != null)
                Text(
                  position!,
                  textDirection: TextDirection.ltr,
                  style: theme.textTheme.labelMedium!.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            message,
            style: theme.textTheme.bodyLarge!.copyWith(
              height: 1.6,
              color: scheme.onSurface,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              TextButton.icon(
                onPressed: () => copyText(context, message),
                icon: const Icon(Icons.copy, size: 20),
                label: Text(loc.copy),
              ),
              TextButton.icon(
                onPressed: () => shareAsText(
                  context,
                  text: message,
                  title: title,
                  campaign: campaign,
                ),
                icon: const Icon(Icons.share, size: 20),
                label: Text(loc.shareAsText),
              ),
              FilledButton.tonalIcon(
                onPressed: () => showShareCardSheet(
                  context,
                  title: title,
                  message: message,
                  campaign: campaign,
                ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size(64, AppSizes.minTouch),
                ),
                icon: const Icon(Icons.image_outlined, size: 20),
                label: Text(loc.shareAsImage),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Alt sayfa içeriği kendi ScaffoldMessenger'ıyla: kopyalandı/hata bildirimi
/// sayfanın altında kalmaz, sayfanın içinde görünür.
class SheetMessenger extends StatelessWidget {
  final Widget child;

  const SheetMessenger({super.key, required this.child});

  @override
  Widget build(BuildContext context) => ScaffoldMessenger(
    child: Scaffold(backgroundColor: Colors.transparent, body: child),
  );
}

void _snack(ScaffoldMessengerState? messenger, String text) {
  if (messenger == null || !messenger.mounted) return;
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(text), duration: const Duration(seconds: 2)),
    );
}

Future<void> copyText(BuildContext context, String text) async {
  final loc = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await Clipboard.setData(ClipboardData(text: text));
    _snack(messenger, loc.messageCopied);
  } catch (_) {
    _snack(messenger, loc.shareFailed);
  }
}

/// Düz metin paylaşımı: metin + [shareCaption] (Play bağlantısıyla biter)
Future<void> shareAsText(
  BuildContext context, {
  required String text,
  required String title,
  required String campaign,
}) async {
  final loc = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  try {
    await Share.share('${text.trim()}\n\n${shareCaption(title, campaign)}');
    unawaited(
      AppAnalytics.logEvent(
        name: 'paylasim',
        parameters: {'tip': '${campaign}_metin'},
      ),
    );
  } catch (_) {
    _snack(messenger, loc.shareFailed);
  }
}

bool _sharingImage = false;

/// Resimli paylaşım: [ShareCard] ekran dışında çizilir, PNG'ye çevrilir ve
/// [shareCaption] metniyle paylaşılır. Yazı ölçeği/kalın yazı ayarı resme
/// uygulanmaz (her cihazda aynı resim).
Future<void> shareAsImage(
  BuildContext context, {
  required String title,
  required String message,
  String? arabic,
  String? source,
  required String campaign,
  ShareCardTheme? theme,
  ShareCardFormat format = ShareCardFormat.post,
}) async {
  if (_sharingImage) return;
  _sharingImage = true;
  final loc = AppLocalizations.of(context)!;
  final messenger = ScaffoldMessenger.maybeOf(context);
  final overlay =
      Overlay.maybeOf(context, rootOverlay: true) ?? Overlay.maybeOf(context);
  final media = MediaQuery.of(
    context,
  ).copyWith(textScaler: TextScaler.noScaling, boldText: false);
  final cardSize = format.size;
  final boundaryKey = GlobalKey();
  final entry = OverlayEntry(
    builder: (_) => Positioned(
      left: -cardSize.width * 3,
      top: 0,
      child: ExcludeSemantics(
        child: IgnorePointer(
          child: MediaQuery(
            data: media,
            child: RepaintBoundary(
              key: boundaryKey,
              child: ShareCard(
                title: title,
                message: message,
                arabic: arabic,
                source: source,
                footer: loc.shareCardFooter,
                theme: theme,
                format: format,
              ),
            ),
          ),
        ),
      ),
    ),
  );

  var inserted = false;
  try {
    if (overlay == null) throw StateError('no overlay');
    await precacheImage(ShareCard.logo, context);
    overlay.insert(entry);
    inserted = true;
    await WidgetsBinding.instance.endOfFrame;

    final boundary = boundaryKey.currentContext?.findRenderObject();
    if (boundary is! RenderRepaintBoundary) {
      throw StateError('share card not rendered');
    }
    final image = await boundary.toImage(pixelRatio: 3);
    final ByteData? png;
    try {
      png = await image.toByteData(format: ui.ImageByteFormat.png);
    } finally {
      image.dispose();
    }
    if (png == null) throw StateError('png encode failed');
    entry.remove();
    inserted = false;

    const fileName = 'vaktinde.png';
    await Share.shareXFiles(
      [
        XFile.fromData(
          png.buffer.asUint8List(png.offsetInBytes, png.lengthInBytes),
          mimeType: 'image/png',
          name: fileName,
        ),
      ],
      fileNameOverrides: const [fileName],
      text: shareCaption(title, campaign),
    );
    unawaited(
      AppAnalytics.logEvent(
        name: 'paylasim',
        parameters: {
          'tip': '${campaign}_resim',
          if (theme != null) 'tema': theme.id.id,
          if (theme != null) 'format': format.id,
        },
      ),
    );
  } catch (_) {
    _snack(messenger, loc.shareFailed);
  } finally {
    if (inserted) entry.remove();
    entry.dispose();
    _sharingImage = false;
  }
}
