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

  @override
  State<AdBannerWidget> createState() => _AdBannerWidgetState();
}

class _AdBannerWidgetState extends State<AdBannerWidget> {
  BannerAd? _bannerAd;
  bool _isLoaded = false;
  bool _loading = false;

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
    if (AdConsent.canRequestAds.value && _bannerAd == null && !_loading) {
      unawaited(_loadAd());
    }
  }

  void _onConsentChanged() {
    if (!AdConsent.canRequestAds.value || !mounted) return;
    AdConsent.canRequestAds.removeListener(_onConsentChanged);
    unawaited(_loadAd());
  }

  Future<void> _loadAd() async {
    if (_bannerAd != null || _loading) return;
    _loading = true;
    try {
      final width = MediaQuery.sizeOf(context).width.truncate();
      AdSize size = AdSize.banner;
      if (width > 0) {
        try {
          final adaptive =
              await AdSize.getCurrentOrientationAnchoredAdaptiveBannerAdSize(
                width,
              );
          if (adaptive != null) size = adaptive;
        } catch (_) {}
      }
      if (!mounted || !AdConsent.canRequestAds.value || _bannerAd != null) {
        _loading = false;
        return;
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
