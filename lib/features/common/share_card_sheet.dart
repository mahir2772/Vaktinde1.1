import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ezan_saati/core/ui/ui.dart';
import 'package:ezan_saati/l10n/app_localizations.dart';

import 'share_card.dart';

const String _prefThemeKey = 'share_card_theme';
const String _prefFormatKey = 'share_card_format';

/// Paylaşım kartı önizleme ve stil seçim alt sayfasını açar.
/// Kullanıcı son seçtiği tema ve oranı (4:5 / 9:16) cihazda hatırlar;
/// tek dokunuşla tema değiştirip, karıştırıp veya direkt paylaşabilir.
Future<void> showShareCardSheet(
  BuildContext context, {
  required String title,
  required String message,
  String? arabic,
  String? source,
  required String campaign,
}) async {
  // Son seçilen tema ve oranı açılmadan önce hızlıca oku
  var initialTheme = ShareCardTheme.emerald;
  var initialFormat = ShareCardFormat.post;
  try {
    final prefs = await SharedPreferences.getInstance();
    initialTheme = ShareCardTheme.byId(
      ShareCardThemeId.fromId(prefs.getString(_prefThemeKey)),
    );
    initialFormat = ShareCardFormat.fromId(prefs.getString(_prefFormatKey));
  } catch (_) {
    // Tercih okunamazsa varsayılanlarla devam et
  }

  if (!context.mounted) return;

  await showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _ShareCardPreviewSheet(
      title: title,
      message: message,
      arabic: arabic,
      source: source,
      campaign: campaign,
      initialTheme: initialTheme,
      initialFormat: initialFormat,
    ),
  );
}

class _ShareCardPreviewSheet extends StatefulWidget {
  final String title;
  final String message;
  final String? arabic;
  final String? source;
  final String campaign;
  final ShareCardTheme initialTheme;
  final ShareCardFormat initialFormat;

  const _ShareCardPreviewSheet({
    required this.title,
    required this.message,
    this.arabic,
    this.source,
    required this.campaign,
    required this.initialTheme,
    required this.initialFormat,
  });

  @override
  State<_ShareCardPreviewSheet> createState() => _ShareCardPreviewSheetState();
}

class _ShareCardPreviewSheetState extends State<_ShareCardPreviewSheet> {
  final math.Random _rng = math.Random();
  late ShareCardTheme _theme = widget.initialTheme;
  late ShareCardFormat _format = widget.initialFormat;
  ShareCardFitStatus _fitStatus = ShareCardFitStatus.ok;
  bool _exporting = false;

  void _selectTheme(ShareCardTheme theme) {
    if (_exporting || theme.id == _theme.id) return;
    setState(() => _theme = theme);
    unawaited(_savePrefs());
  }

  void _selectFormat(ShareCardFormat format) {
    if (_exporting || format == _format) return;
    setState(() {
      _format = format;
      _fitStatus = ShareCardFitStatus.ok;
    });
    unawaited(_savePrefs());
  }

  void _shuffleTheme() {
    if (_exporting) return;
    setState(() => _theme = ShareCardTheme.randomOther(_theme, _rng));
    unawaited(_savePrefs());
  }

  void _handleFitStatus(ShareCardFitStatus status) {
    if (!mounted || status == _fitStatus) return;
    setState(() => _fitStatus = status);
  }

  Future<void> _savePrefs() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_prefThemeKey, _theme.id.id);
      await prefs.setString(_prefFormatKey, _format.id);
    } catch (_) {
      // Kayıt başarısız olursa paylaşım akışını etkileme
    }
  }

  Future<void> _share() async {
    if (_exporting) return;
    setState(() => _exporting = true);
    try {
      await shareAsImage(
        context,
        title: widget.title,
        message: widget.message,
        arabic: widget.arabic,
        source: widget.source,
        campaign: widget.campaign,
        theme: _theme,
        format: _format,
      );
      if (mounted) Navigator.of(context).pop();
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  String _themeLabel(AppLocalizations loc, ShareCardThemeId id) => switch (id) {
    ShareCardThemeId.emerald => loc.shareThemeEmerald,
    ShareCardThemeId.ivory => loc.shareThemeIvory,
    ShareCardThemeId.midnight => loc.shareThemeMidnight,
    ShareCardThemeId.sage => loc.shareThemeSage,
    ShareCardThemeId.terracotta => loc.shareThemeTerracotta,
    ShareCardThemeId.graphite => loc.shareThemeGraphite,
  };

  @override
  Widget build(BuildContext context) {
    final loc = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final screenH = MediaQuery.sizeOf(context).height;
    final previewMaxH = (screenH * 0.36).clamp(180.0, 320.0);
    final previewMedia = MediaQuery.of(
      context,
    ).copyWith(textScaler: TextScaler.noScaling, boldText: false);

    final showFitHint =
        _fitStatus != ShareCardFitStatus.ok && _format == ShareCardFormat.post;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.lg,
        0,
        AppSpacing.lg,
        AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üst başlık + Karıştır butonu
          Row(
            children: [
              Expanded(
                child: Text(
                  loc.shareCardPreviewTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              TextButton.icon(
                onPressed: _exporting ? null : _shuffleTheme,
                icon: const Icon(Icons.shuffle_rounded, size: 18),
                label: Text(loc.shareCardShuffle),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),

          // Canlı önizleme (PNG çıktısıyla birebir aynı ShareCard widget'ı)
          SizedBox(
            height: previewMaxH,
            child: Center(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.16),
                      blurRadius: 18,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: FittedBox(
                    fit: BoxFit.contain,
                    child: MediaQuery(
                      data: previewMedia,
                      child: ShareCard(
                        title: widget.title,
                        message: widget.message,
                        arabic: widget.arabic,
                        source: widget.source,
                        footer: loc.shareCardFooter,
                        theme: _theme,
                        format: _format,
                        onFitStatus: _handleFitStatus,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Uzun metin 4:5'te kesiliyorsa tek tıkla 9:16 önerisi
          if (showFitHint) ...[
            const SizedBox(height: AppSpacing.sm),
            InkWell(
              onTap: () => _selectFormat(ShareCardFormat.story),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.md,
                  vertical: AppSpacing.xs,
                ),
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.65),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.aspect_ratio_rounded,
                      size: 16,
                      color: scheme.onSecondaryContainer,
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Flexible(
                      child: Text(
                        loc.shareCardFitHint,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: scheme.onSecondaryContainer,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],

          const SizedBox(height: AppSpacing.md),

          // 6 tema renk önizleme şeridi
          SizedBox(
            height: 68,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: ShareCardTheme.all.length,
              separatorBuilder: (_, _) => const SizedBox(width: AppSpacing.sm),
              itemBuilder: (context, index) {
                final item = ShareCardTheme.all[index];
                final selected = item.id == _theme.id;
                return _ThemeSwatch(
                  theme: item,
                  label: _themeLabel(loc, item.id),
                  selected: selected,
                  onTap: () => _selectTheme(item),
                );
              },
            ),
          ),

          const SizedBox(height: AppSpacing.md),

          // Oran seçici (4:5 Gönderi / 9:16 Hikâye)
          SegmentedButton<ShareCardFormat>(
            showSelectedIcon: false,
            segments: [
              ButtonSegment<ShareCardFormat>(
                value: ShareCardFormat.post,
                icon: const Icon(Icons.crop_portrait_rounded, size: 18),
                label: Text(loc.shareCardFormatPost),
              ),
              ButtonSegment<ShareCardFormat>(
                value: ShareCardFormat.story,
                icon: const Icon(Icons.smartphone_rounded, size: 18),
                label: Text(loc.shareCardFormatStory),
              ),
            ],
            selected: {_format},
            onSelectionChanged: _exporting
                ? null
                : (selection) => _selectFormat(selection.first),
          ),

          const SizedBox(height: AppSpacing.md),

          // Tek ana Paylaş butonu
          FilledButton.icon(
            onPressed: _exporting ? null : _share,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(AppSizes.minTouch),
            ),
            icon: _exporting
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: scheme.onPrimary,
                    ),
                  )
                : const Icon(Icons.share_rounded, size: 20),
            label: Text(loc.share),
          ),
        ],
      ),
    );
  }
}

class _ThemeSwatch extends StatelessWidget {
  final ShareCardTheme theme;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _ThemeSwatch({
    required this.theme,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final uiTheme = Theme.of(context);
    final scheme = uiTheme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        width: 68,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 62,
              height: 40,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(10),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [theme.backgroundStart, theme.backgroundEnd],
                ),
                border: Border.all(
                  color: selected
                      ? scheme.primary
                      : scheme.outlineVariant.withValues(alpha: 0.7),
                  width: selected ? 2.4 : 1,
                ),
              ),
              child: Center(
                child: selected
                    ? Icon(
                        Icons.check_rounded,
                        size: 18,
                        color: theme.foreground,
                      )
                    : Container(
                        width: 18,
                        height: 2.5,
                        decoration: BoxDecoration(
                          color: theme.accent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 5),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textAlign: TextAlign.center,
              style: uiTheme.textTheme.labelSmall?.copyWith(
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
