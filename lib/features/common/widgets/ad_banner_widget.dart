import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../ad_consent.dart';
import '../ad_helper.dart';

/// Anchored adaptive banner (genişliğe göre otomatik boyut; alınamazsa 320x50).
/// Reklam rızası/SDK hazır olunca yüklenir; yüklenemezse yer kaplamaz.
class AdBannerWidget extends StatefulWidget {
  /// Varsayılan: iç ekran banner'ı
  final String? adUnitId;

  const AdBannerWidget({super.key, this.adUnitId});

  /// Testler: iç sayfa istek aralığı sayacını sıfırlar
  @visibleForTesting
  static void debugResetThrottle() {
    _AdBannerWidgetState._lastInnerRequestAt = null;
  }

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  static const Duration _innerMinInterval = Duration(seconds: 15);
  static DateTime? _lastInnerRequestAt;

  BannerAd? _bannerAd;
  Timer? _delayTimer;
  bool _isLoaded = false;
  bool _loading = false;
  bool _loadAttempted = false;
  int _width = 0;

  bool get _isInnerBanner =>
      widget.adUnitId == null || widget.adUnitId == AdIds.innerBanner;

  @override
  void initState() {
    super.initState();
    if (!AdConsent.canRequestAds.value) {
      AdConsent.canRequestAds.addListener(_onConsentChanged);
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final width = MediaQuery.sizeOf(context).width.truncate();
    if (width > 0) _width = width;
    if (AdConsent.canRequestAds.value && !_loadAttempted) {
      _scheduleOrLoad();
    }
  }

  void _onConsentChanged() {
    if (!AdConsent.canRequestAds.value || !mounted) return;
    AdConsent.canRequestAds.removeListener(_onConsentChanged);
    if (!_loadAttempted) {
      _scheduleOrLoad();
    }
  }

  void _scheduleOrLoad() {
    if (_bannerAd != null ||
        _loading ||
        _loadAttempted ||
        _delayTimer != null) {
      return;
    }
    if (_isInnerBanner && _lastInnerRequestAt != null) {
      final elapsed = DateTime.now().difference(_lastInnerRequestAt!);
      if (!elapsed.isNegative && elapsed < _innerMinInterval) {
        final remaining = _innerMinInterval - elapsed;
        _delayTimer = Timer(remaining, () {
          _delayTimer = null;
          if (mounted && AdConsent.canRequestAds.value) {
            unawaited(_loadAd());
          }
        });
        return;
      }
    }
    unawaited(_loadAd());
  }

  Future<void> _loadAd() async {
    if (_bannerAd != null || _loading || _loadAttempted) return;
    _loading = true;
    _loadAttempted = true;
    try {
      AdSize size = AdSize.banner;
      if (_width > 0) {
        try {
          final adaptive =
              await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
                _width,
              );
          if (adaptive != null) size = adaptive;
        } catch (_) {}
      }
      if (!mounted || !AdConsent.canRequestAds.value || _bannerAd != null) {
        _loading = false;
        return;
      }
      if (_isInnerBanner) {
        _lastInnerRequestAt = DateTime.now();
      }
      final ad = BannerAd(
        adUnitId: widget.adUnitId ?? AdIds.innerBanner,
        request: const AdRequest(),
        size: size,
        listener: BannerAdListener(
          onAdLoaded: (loaded) {
            _loading = false;
            if (mounted && identical(_bannerAd, loaded)) {
              setState(() => _isLoaded = true);
            } else {
              loaded.dispose();
            }
          },
          onAdFailedToLoad: (failed, err) {
            _loading = false;
            debugPrint('Banner yüklenemedi: $err');
            failed.dispose();
            if (identical(_bannerAd, failed)) _bannerAd = null;
          },
        ),
      );
      _bannerAd = ad;
      await ad.load();
    } catch (e) {
      _loading = false;
      debugPrint('Banner oluşturulamadı: $e');
      _bannerAd = null;
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _delayTimer = null;
    AdConsent.canRequestAds.removeListener(_onConsentChanged);
    _bannerAd?.dispose();
    _bannerAd = null;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ad = _bannerAd;
    if (_isLoaded && ad != null) {
      return Container(
        alignment: Alignment.center,
        width: double.infinity,
        height: ad.size.height.toDouble(),
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
