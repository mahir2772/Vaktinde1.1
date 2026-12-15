import 'dart:async';

import 'package:flutter/material.dart';
import 'package:showcaseview/showcaseview.dart';

import 'package:ezan_saati/l10n/app_localizations.dart';
import '../../core/ui/app_tokens.dart';
import '../onboarding/view/onboarding_language_view.dart';

// İlk açılış tanıtım turu hedefleri (aktif tur 3 adım: Alarmlar, Araçlar,
// Ayarlar/Dil; diğer anahtarlar uyumluluk için korunur)
final GlobalKey homeLangKey = GlobalKey();
final GlobalKey homeTrackerKey = GlobalKey();
final GlobalKey homeStoryKey = GlobalKey();
final GlobalKey homeAlarmsKey = GlobalKey();
final GlobalKey quranKey = GlobalKey();
final GlobalKey qiblaKey = GlobalKey();
final GlobalKey zikirmatikKey = GlobalKey();
final GlobalKey toolsKey = GlobalKey();

/// Turu yeniden izleme istekleri (Uygulamayı Tanı): MainWrapper ana sekmeye
/// döner ve turu başlatır
class TourRequests {
  TourRequests._();

  static final ValueNotifier<int> replays = ValueNotifier(0);

  static void replay() => replays.value++;
}

/// Tanıtım turu baloncuğu (marka renginde, okunur yazı + atlama/devam düğmesi)
class AppShowcase extends StatelessWidget {
  final GlobalKey showcaseKey;
  final String description;
  final Widget child;
  final bool autoScroll;

  const AppShowcase({
    super.key,
    required this.showcaseKey,
    required this.description,
    required this.child,
    this.autoScroll = false,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final loc = AppLocalizations.of(context);
    return Showcase(
      key: showcaseKey,
      description: description,
      descTextStyle: theme.textTheme.bodyLarge!.copyWith(color: Colors.white),
      overlayColor: Colors.black,
      overlayOpacity: 0.75,
      tooltipBackgroundColor: AppColors.lightOnPrimaryContainer,
      textColor: Colors.white,
      tooltipBorderRadius: BorderRadius.circular(AppRadius.md),
      targetBorderRadius: BorderRadius.circular(AppRadius.md),
      enableAutoScroll: autoScroll,
      tooltipActions: loc == null
          ? null
          : [
              TooltipActionButton(
                type: TooltipDefaultActionType.skip,
                name: loc.close,
                backgroundColor: Colors.black.withValues(alpha: 0.35),
                textStyle: theme.textTheme.labelLarge!.copyWith(
                  color: Colors.white70,
                ),
                onTap: () {
                  ShowcaseView.get().dismiss();
                  // Tur atlandığında ilk kurulum izin akışı sonraki açılışa kalmasın
                  unawaited(primePermissionsIfNeeded(context));
                },
              ),
              TooltipActionButton(
                type: TooltipDefaultActionType.next,
                name: loc.continueAction,
                backgroundColor: Colors.white.withValues(alpha: 0.18),
                textStyle: theme.textTheme.labelLarge!.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
      child: child,
    );
  }
}
