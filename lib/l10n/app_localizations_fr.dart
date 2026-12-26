// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Vaktinde';

  @override
  String get navZikir => 'Dhikr';

  @override
  String get todayHubTitle => 'Pour aujourd\'hui';

  @override
  String get todayQuranOpen => 'Ouvrir le Saint Coran';

  @override
  String get todayFridayMessage => 'Envoyer un message du vendredi';

  @override
  String get a11yAlarmSettingsHint => 'Ouvrir les réglages d\'alarme';

  @override
  String get navQuran => 'Coran';

  @override
  String get showcaseQuran =>
      'Lisez le Saint Coran ici et reprenez là où vous vous êtes arrêté.';

  @override
  String zikirRound(int round) {
    return 'Tour $round';
  }

  @override
  String zikirProgress(int count, int target) {
    return '$count / $target';
  }

  @override
  String get zikirPrevious => 'Dhikr précédent';

  @override
  String get zikirNext => 'Dhikr suivant';

  @override
  String get zikirCountingSection => 'Comptage';

  @override
  String get zikirRoundMode =>
      'Recommencer à zéro à l\'objectif (compter les tours)';

  @override
  String get zikirVolumeKeys => 'Compter avec les touches de volume';

  @override
  String get zikirVolumeKeysDesc =>
      'Volume haut +1, volume bas −1. Uniquement lorsque l\'écran Dhikr est ouvert ; le volume du système ne change pas.';

  @override
  String get adPrivacySettings => 'Confidentialité des annonces';

  @override
  String get adPrivacySettingsSub =>
      'Modifier votre consentement aux annonces personnalisées';

  @override
  String get showcaseLanguage =>
      'Vous pouvez changer ici la langue de l\'application et les autres réglages.';

  @override
  String get showcaseStory => 'Lisez ici le verset et le hadith du jour.';

  @override
  String get showcaseAlarms =>
      'Réglez ici les alarmes d\'adhan et de rappel pour chaque prière.';

  @override
  String get showcaseQibla =>
      'Trouvez la direction de la Qibla avec la boussole.';

  @override
  String get showcaseZikir => 'Comptez vos dhikrs ici.';

  @override
  String get showcaseTracker =>
      'Cochez ici les prières accomplies. Pendant vos jours d\'excuse, appuyez longuement sur « Aujourd\'hui ».';

  @override
  String get showcaseTools =>
      'Calendrier des prières, guide de la prière, calculateur de qada et bien plus.';

  @override
  String get tipGotIt => 'Compris';

  @override
  String get tipTracker =>
      'Pendant vos jours d\'excuse, appuyez longuement sur le nom du jour ou touchez l\'icône de fleur dans le coin de la carte ; ces jours n\'interrompent pas votre série. Tout en bas, « Ajouter les prières non faites au qada » les reporte dans vos compteurs de qada.';

  @override
  String get tipZikir =>
      'Faites glisser la carte du haut vers la gauche ou la droite pour changer de dhikr. Activez « Compter avec les touches de volume » dans les Paramètres pour compter sans regarder l\'écran.';

  @override
  String get tipQuranReader =>
      'Avec le bouton « Affichage » en haut, choisissez Page, Verset par verset ou Traduction. Sur une page, touchez un verset pour sa traduction, un signet ou le partage.';

  @override
  String get tipAlarmsSilent =>
      'Pour l\'entendre même téléphone en silencieux, activez « Jouer aussi en mode silencieux ».';

  @override
  String get tipWidget =>
      'Ajoutez un widget Vaktinde à l\'écran d\'accueil pour voir les horaires sans ouvrir l\'application.';

  @override
  String get tipWidgetAction => 'Ajouter un widget';

  @override
  String get whatsNewTitle => 'Nouveautés';

  @override
  String get whatsNewStopTitle => 'Arrêtez l\'adhan d\'une touche';

  @override
  String get whatsNewStopDesc =>
      'Pendant l\'adhan, « Arrêter » dans la notification coupe le son aussitôt.';

  @override
  String get whatsNewStoriesDesc =>
      'De courts récits sur les prophètes, la vie du Prophète Muhammad, les Compagnons et de grands savants de l\'islam.';

  @override
  String get whatsNewDuasDesc =>
      '87 invocations en 10 catégories, avec texte arabe, translittération, sens et source, et une recherche.';

  @override
  String get whatsNewDhikrsTitle => 'Plus de dhikr';

  @override
  String get whatsNewDhikrsDesc =>
      '35 dhikr prêts à l\'emploi, avec leur sens, dans la liste.';

  @override
  String get whatsNewHatimDesc =>
      'Nouvel écran Khatm : « C\'est lu » d\'un geste, progression par juz, intention et khatm en groupe.';

  @override
  String get appGuideTitle => 'Découvrir l\'application';

  @override
  String get appGuideSub => 'Toutes les fonctions et comment les utiliser';

  @override
  String get appGuideReplayTour => 'Revoir la visite guidée';

  @override
  String get appGuideReplayTourSub =>
      'Relancer la courte visite de l\'écran d\'accueil';

  @override
  String get guideGroupTimes => 'Horaires & alarmes';

  @override
  String get guideGroupPrayer => 'Prière';

  @override
  String get guideGroupQuran => 'Coran & invocations';

  @override
  String get guideGroupWidgets => 'Widgets';

  @override
  String get guideLocation =>
      'Touchez le nom de la ville sur l\'écran d\'accueil ; la liste des villes fonctionne aussi hors ligne.';

  @override
  String get guideAlarms =>
      'Adhan, notification silencieuse et rappel anticipé pour chaque prière. Toucher un horaire sur l\'écran d\'accueil ouvre aussi ces réglages.';

  @override
  String get guideTracker =>
      'Cochez vos prières ; « J\'ai prié » dans la notification le fait aussi. Pendant vos jours d\'excuse, appuyez longuement sur le nom du jour.';

  @override
  String get guideKaza =>
      'Tenez vos compteurs de qada ; le « Calculateur de qada » les estime à partir de la période manquée.';

  @override
  String get guideQibla =>
      'Tenez le téléphone à plat ; il vibre quand vous êtes face à la Qibla.';

  @override
  String get guideZikir =>
      'Touchez l\'écran pour compter et faites glisser la carte pour changer de dhikr. Le comptage avec les touches de volume se trouve dans les paramètres du dhikr.';

  @override
  String get guideQuran =>
      'Choisissez Page, Verset par verset ou Traduction dans « Affichage » ; touchez un verset pour sa traduction, un signet ou le partage. Votre position est enregistrée automatiquement.';

  @override
  String get guideWidgets =>
      'Horaires, compte à rebours, anneau de prière, Ramadan et suivi des prières (touchez une prière pour la cocher). Vous pouvez aussi les ajouter par un appui long sur un espace libre de l\'écran d\'accueil, puis « Widgets ».';

  @override
  String get refreshLocation => 'Actualiser la position';

  @override
  String get countryTurkey => 'Turquie';

  @override
  String get locationEuropeKktc => 'Europe / Chypre du Nord';

  @override
  String get countryGermany => 'Allemagne';

  @override
  String get countryNetherlands => 'Pays-Bas';

  @override
  String get countryBelgium => 'Belgique';

  @override
  String get countryFrance => 'France';

  @override
  String get countryAustria => 'Autriche';

  @override
  String get countrySwitzerland => 'Suisse';

  @override
  String get countryUnitedKingdom => 'Royaume-Uni';

  @override
  String get countryDenmark => 'Danemark';

  @override
  String get countrySweden => 'Suède';

  @override
  String get countryNorway => 'Norvège';

  @override
  String get countryNorthernCyprus => 'Chypre du Nord';

  @override
  String get provinceCenter => 'Chef-lieu de la province';

  @override
  String get searchOnline => 'Rechercher en ligne';

  @override
  String get timesFollowPhoneClock =>
      'Ce lieu est dans un autre fuseau horaire : les horaires sont affichés à l\'heure de votre téléphone.';

  @override
  String get whatsNewSilenceDesc =>
      'Met le téléphone en silencieux pendant les prières et le vendredi, puis rétablit le son automatiquement.';

  @override
  String get whatsNewCityClockTitle => 'Heure locale de la ville choisie';

  @override
  String get whatsNewCityClockDesc =>
      'Les horaires suivent le fuseau horaire de la ville choisie, avec une gestion améliorée d\'Isha après minuit.';

  @override
  String get whatsNewKazaEstTitle => 'Estimation de fin de Qada';

  @override
  String get whatsNewKazaEstDesc =>
      'Consultez la durée estimée pour rattraper vos prières selon votre rythme quotidien.';

  @override
  String get whatsNewOfflineHadithTitle =>
      'Hadiths hors ligne & jours religieux';

  @override
  String get whatsNewOfflineHadithDesc =>
      'Collection de hadiths hors ligne enrichie et ouverture directe depuis les notifications des jours religieux.';

  @override
  String get prayerSilenceTitle => 'En prière (silencieux auto)';

  @override
  String get prayerSilenceSub =>
      'Met le téléphone en silencieux pendant la prière puis rétablit le son.';

  @override
  String prayerSilenceActiveSub(int minutes) {
    return 'Activé · $minutes min (appuyer pour modifier)';
  }

  @override
  String get prayerSilencePermissionNeeded =>
      'Accès Ne pas déranger requis · Appuyer pour autoriser';

  @override
  String get prayerSilencePermissionBanner =>
      'Cette autorisation sert uniquement à mettre le téléphone en silencieux pendant la prière puis à rétablir le son. Sélectionnez Vaktinde dans la liste.';

  @override
  String get prayerSilenceGrantAccess => 'Autoriser l\'accès';

  @override
  String get prayerSilenceDuration => 'Durée du silence';

  @override
  String prayerSilenceMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get prayerSilencePrayers => 'Prières';

  @override
  String get prayerSilenceFridayTitle => 'Créneau de la prière du vendredi';

  @override
  String get prayerSilenceFridaySub =>
      'Commence 15 min avant Dhuhr le vendredi et se termine 45 min après.';

  @override
  String get prayerSilenceNote =>
      'Ne modifie rien si le mode Ne pas déranger est déjà actif. Démarre 1 min après un adhan sonore.';

  @override
  String get timesFollowCityClock =>
      'Les horaires sont affichés à l\'heure locale de la ville choisie.';

  @override
  String cityLocalTime(String time) {
    return 'Heure locale : $time';
  }

  @override
  String get navTools => 'Outils';

  @override
  String a11yHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count heures',
      one: '$count heure',
    );
    return '$_temp0';
  }

  @override
  String a11yMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '$count minute',
    );
    return '$_temp0';
  }

  @override
  String a11yHoursMinutes(String hours, String minutes) {
    return '$hours $minutes';
  }

  @override
  String a11yTimeUntil(String vakit, String duration) {
    return '$vakit dans $duration';
  }

  @override
  String get a11yPrayerPassed => 'heure passée';

  @override
  String a11yTrackerCell(String day, String prayer, String state) {
    return '$day, $prayer : $state';
  }

  @override
  String get a11yNotPrayed => 'Non accomplie';

  @override
  String get a11yNotDue => 'Pas encore l\'heure';

  @override
  String get a11yExcusedDay => 'Jour d\'excuse';

  @override
  String a11yQiblaTurnRight(int deg) {
    String _temp0 = intl.Intl.pluralLogic(
      deg,
      locale: localeName,
      other: 'Tournez de $deg degrés vers la droite pour faire face à la qibla',
      one: 'Tournez de $deg degré vers la droite pour faire face à la qibla',
    );
    return '$_temp0';
  }

  @override
  String a11yQiblaTurnLeft(int deg) {
    String _temp0 = intl.Intl.pluralLogic(
      deg,
      locale: localeName,
      other: 'Tournez de $deg degrés vers la gauche pour faire face à la qibla',
      one: 'Tournez de $deg degré vers la gauche pour faire face à la qibla',
    );
    return '$_temp0';
  }

  @override
  String get a11yQiblaAligned => 'Vous faites face à la qibla';

  @override
  String get a11yDecrease => 'Diminuer';

  @override
  String get a11yIncrease => 'Augmenter';

  @override
  String a11yPlaySound(String sound) {
    return 'Écouter $sound';
  }

  @override
  String get a11yStopSound => 'Arrêter';

  @override
  String get hadithNotFound => 'Texte du hadith introuvable.';

  @override
  String get timesLoadError =>
      'Les horaires de prière n\'ont pas pu être chargés. Veuillez réessayer.';

  @override
  String get sunriseNotPrayer => 'Lever du soleil, pas une prière';

  @override
  String get currentPrayer => 'Prière en cours';

  @override
  String get textCopied => 'Texte copié';

  @override
  String get updateDownloaded => 'Une nouvelle version a été téléchargée.';

  @override
  String get restartAction => 'Redémarrer';

  @override
  String get qiblaTurnRight => 'Tournez à droite';

  @override
  String get qiblaTurnSlightRight => 'Tournez légèrement à droite';

  @override
  String get qiblaTurnLeft => 'Tournez à gauche';

  @override
  String get qiblaTurnSlightLeft => 'Tournez légèrement à gauche';

  @override
  String phoneHeading(String deg) {
    return 'Orientation du téléphone : $deg°';
  }

  @override
  String get usingSavedLocation => 'Utilisation de la position enregistrée.';

  @override
  String exampleHint(int n) {
    return 'Ex. : $n';
  }

  @override
  String get noCustomDhikr =>
      'Vous n\'avez pas encore ajouté de dhikr personnalisé.';

  @override
  String get messagesShuffled => 'Messages mélangés';

  @override
  String get shareAsImage => 'Partager en image';

  @override
  String get shareAsText => 'Partager le texte';

  @override
  String get shareCardFooter => 'Vaktinde sur Google Play';

  @override
  String get fridayGreeting => 'Vendredi béni';

  @override
  String get sendGreeting => 'Envoyer des vœux';

  @override
  String get greetingsTitle => 'Messages de vœux';

  @override
  String get shuffle => 'Mélanger';

  @override
  String get copy => 'Copier';

  @override
  String get messageCopied => 'Message copié';

  @override
  String versionLabel(String v) {
    return 'Version $v';
  }

  @override
  String get supportMailSubject => 'Vaktinde - Assistance';

  @override
  String get madeBy => 'Fait avec ❤️ par mmdigital';

  @override
  String get permissionPrimingTitle => 'Ne manquez aucune prière';

  @override
  String get permissionPrimingBody =>
      'Nous avons besoin de l\'autorisation des notifications pour les alertes d\'adhan et de la localisation pour calculer les horaires là où vous êtes.';

  @override
  String get continueAction => 'Continuer';

  @override
  String get nextPrayer => 'Prochaine prière';

  @override
  String get hadithTitle => 'Hadith du jour';

  @override
  String get share => 'Partager';

  @override
  String get close => 'Fermer';

  @override
  String get loading => 'Calcul des horaires...';

  @override
  String get retry => 'Réessayer';

  @override
  String get noData => 'Aucune donnée.';

  @override
  String get imsak => 'Imsak';

  @override
  String get gunes => 'Lever du soleil';

  @override
  String get ogle => 'Dhuhr';

  @override
  String get ikindi => 'Asr';

  @override
  String get aksam => 'Maghrib';

  @override
  String get yatsi => 'Isha';

  @override
  String get exactAlarm => 'Notifier à l\'heure exacte';

  @override
  String get reminderTitleAt => 'Rappel de prière';

  @override
  String notifBodyUpcomingAt(String vakit, String time) {
    return '$vakit : début à $time';
  }

  @override
  String get endReminderTitleAt => 'Fin du temps de prière';

  @override
  String endReminderNotifBodyAt(String vakit, String time) {
    return '$vakit : fin du temps de prière à $time';
  }

  @override
  String ramadanImsakBodyAt(String time) {
    return 'Le temps du suhoor s\'est terminé à $time. Bon jeûne !';
  }

  @override
  String get alarmHealthExactOff =>
      'Autorisation d\'alarme désactivée : l\'adhan et les rappels peuvent avoir jusqu\'à environ une heure de retard (imsak et suhoor compris).';

  @override
  String get healthTitle => 'Vérifier les notifications';

  @override
  String get healthSub =>
      'L\'adhan ne retentit pas ? Vérifiez vos paramètres étape par étape';

  @override
  String get healthSectionStatus => 'État';

  @override
  String get healthEzansTitle => 'Alarmes d\'adhan';

  @override
  String healthEzansOn(String names) {
    return 'Activées : $names';
  }

  @override
  String get healthEzansNone => 'L\'adhan n\'est activé pour aucune prière.';

  @override
  String get healthNextTitle => 'Prochain adhan';

  @override
  String get healthNextNone => 'Aucun adhan programmé.';

  @override
  String get healthReschedule => 'Reprogrammer';

  @override
  String get healthNotificationsTitle => 'Notifications';

  @override
  String get healthNotificationsOk => 'Activées.';

  @override
  String get healthOpenSettings => 'Ouvrir les paramètres';

  @override
  String get healthExactTitle => 'Alarmes et rappels';

  @override
  String get healthExactOk => 'Autorisé : l\'adhan retentit à l\'heure exacte.';

  @override
  String get healthVolumeTitle => 'Son';

  @override
  String get healthVolumeOk => 'Le son des notifications est activé.';

  @override
  String get healthVolumeAlarmOk => 'Le son des alarmes est activé.';

  @override
  String get healthVolumeSilent =>
      'Votre téléphone est en mode silencieux ou vibreur : vous n\'entendrez pas l\'adhan.';

  @override
  String get healthVolumeNotificationMuted =>
      'Le son des notifications est coupé : vous n\'entendrez pas l\'adhan.';

  @override
  String get healthVolumeAlarmMuted =>
      'Le son des alarmes est coupé : vous n\'entendrez pas l\'adhan.';

  @override
  String healthAlarmStreamTip(String setting) {
    return 'Si « $setting » est activé, l\'adhan retentit au volume de l\'alarme.';
  }

  @override
  String get healthDndTitle => 'Ne pas déranger';

  @override
  String get healthDndOff => 'Désactivé.';

  @override
  String get healthDndOn =>
      'Activé : vous risquez de ne pas entendre l\'adhan.';

  @override
  String healthDndAlarm(String setting) {
    return 'Activé, mais grâce à « $setting », l\'adhan retentit au volume de l\'alarme.';
  }

  @override
  String get healthBatteryTitle => 'Utilisation de la batterie';

  @override
  String get healthBatteryOk =>
      'L\'optimisation de la batterie est désactivée pour Vaktinde.';

  @override
  String get healthBatteryOptimized =>
      'L\'optimisation de la batterie est activée : votre téléphone peut arrêter Vaktinde en arrière-plan. Dans les paramètres de l\'application, ouvrez Batterie et choisissez « Sans restriction » (l\'intitulé peut varier selon le téléphone).';

  @override
  String get healthBackgroundTitle => 'Activité en arrière-plan';

  @override
  String healthBackgroundToday(String time) {
    return 'Dernière exécution : aujourd\'hui à $time';
  }

  @override
  String healthBackgroundYesterday(String time) {
    return 'Dernière exécution : hier à $time';
  }

  @override
  String get healthBackgroundStale =>
      'Vaktinde ne s\'est pas exécuté en arrière-plan depuis 48 heures : votre téléphone l\'arrête peut-être.';

  @override
  String get healthWidgetTitle => 'Widgets et notification permanente';

  @override
  String healthWidgetLate(int minutes) {
    return 'Ces 7 derniers jours, le compte à rebours a été mis à jour avec $minutes min de retard à l\'heure de la prière : votre téléphone retient Vaktinde en arrière-plan. Réglez la batterie sur « Sans restriction » et suivez les étapes ci-dessous.';
  }

  @override
  String get healthShowSteps => 'Voir les étapes';

  @override
  String healthGuideTitle(String brand) {
    return 'Paramètres pour $brand';
  }

  @override
  String get healthGuideTitleGeneric => 'Paramètres pour votre téléphone';

  @override
  String get healthGuideStale =>
      'L\'activité en arrière-plan semble arrêtée. Pour que l\'adhan ne soit pas retardé, modifiez les paramètres suivants :';

  @override
  String get healthGuideMore =>
      'Guides détaillés selon votre modèle (en anglais)';

  @override
  String get healthTestTitle => 'Adhan de test';

  @override
  String get healthTestInfo =>
      'Vous recevrez une notification de test dans 1 minute, avec le même son et les mêmes paramètres que le véritable adhan.';

  @override
  String get healthTestButton => 'Adhan de test dans 1 min';

  @override
  String get healthTestScheduled =>
      'L\'adhan de test retentira dans 1 minute. Vous pouvez fermer l\'application.';

  @override
  String get healthTestNotifBody =>
      'Si vous voyez cette notification, les notifications d\'adhan fonctionnent.';

  @override
  String get testEzanOfferTitle => 'L\'adhan sonne-t-il sur votre téléphone ?';

  @override
  String get notNow => 'Pas maintenant';

  @override
  String get tipVendorGuide =>
      'Ce téléphone a besoin de quelques réglages pour que l\'adhan ne soit pas retardé.';

  @override
  String get tipVendorGuideAction => 'Voir les réglages';

  @override
  String get weeklySummaryTitle => 'Bilan hebdomadaire des prières';

  @override
  String get weeklySummarySub =>
      'Le lundi, le bilan de la semaine passée si vous utilisez le suivi des prières';

  @override
  String weeklySummaryBody(int done, int total) {
    return 'La semaine dernière, vous avez accompli $done prières sur $total.';
  }

  @override
  String weeklySummaryFull(int total) {
    return 'La semaine dernière, vous avez accompli les $total prières. Qu\'Allah les accepte.';
  }

  @override
  String get healthStepXiaomiAutostart =>
      'Dans les paramètres de l\'application, activez le démarrage automatique.';

  @override
  String get healthStepXiaomiBattery =>
      'Sur le même écran, dans l\'économiseur de batterie (ou Batterie), supprimez toutes les restrictions.';

  @override
  String get healthStepHuaweiLaunch =>
      'Dans les paramètres, ouvrez la gestion du lancement des applications (sous Batterie ou Applications). Désactivez la gestion automatique pour Vaktinde et laissez toutes les options activées dans la fenêtre qui s\'affiche.';

  @override
  String get healthStepOppoBackground =>
      'Dans les paramètres de l\'application, sous Utilisation de la batterie, autorisez l\'activité en arrière-plan et le lancement automatique.';

  @override
  String get healthStepVivoBackground =>
      'Dans Paramètres > Batterie, autorisez une consommation d\'énergie élevée en arrière-plan pour Vaktinde.';

  @override
  String healthStepAutostartIn(String app) {
    return 'Activez le démarrage automatique de Vaktinde dans les paramètres ou dans l\'application $app.';
  }

  @override
  String get healthStepAppBattery =>
      'Dans les paramètres de l\'application, sous Batterie, choisissez « Sans restriction ».';

  @override
  String get healthStepSamsungSleeping =>
      'Dans Paramètres > Batterie > Limites d\'utilisation en arrière-plan, ajoutez Vaktinde aux applications jamais mises en veille.';

  @override
  String get healthStepLockRecents =>
      'Verrouillez Vaktinde sur l\'écran des applications récentes (si votre téléphone le permet).';

  @override
  String get healthDetails => 'Détails';

  @override
  String get alarmHealthExactAction => 'Autoriser';

  @override
  String get alarmHealthNotificationsOff =>
      'Les notifications sont désactivées, l\'adhan ne retentira pas.';

  @override
  String get alarmHealthNotificationsAction => 'Activer';

  @override
  String get ezanAlarmStreamTitle => 'Jouer aussi en mode silencieux';

  @override
  String get ezanAlarmStreamSub =>
      'L\'adhan retentit au volume de l\'alarme, même si le téléphone est en mode silencieux.';

  @override
  String channelAlarmSound(String soundName) {
    return 'Son : $soundName (même en silencieux)';
  }

  @override
  String get exactAlarmSub => 'Envoie une notification.';

  @override
  String get silentNotif => 'Notification textuelle uniquement';

  @override
  String get silentNotifSub =>
      'Ni adhan ni son, uniquement une alerte visuelle.';

  @override
  String warningAlarm(String minute) {
    return 'Avertir $minute min avant';
  }

  @override
  String get warningAlarmSub => 'Son de notification court.';

  @override
  String get settings => 'Paramètres';

  @override
  String get changeLanguage => 'Changer de langue';

  @override
  String get waitingLocation => 'En attente de la position...';

  @override
  String get noInternet =>
      'Pas de connexion internet et aucune donnée enregistrée trouvée.';

  @override
  String get gpsOff =>
      'Le GPS est désactivé. Veuillez activer la localisation.';

  @override
  String get permissionDenied => 'Autorisation de localisation refusée.';

  @override
  String get locationError => 'Impossible d\'obtenir la position.';

  @override
  String get internetNeeded => 'Une connexion internet est requise.';

  @override
  String get soundEzan => 'Adhan';

  @override
  String get soundBeep => 'Bip court';

  @override
  String get notifTitleTime => 'Heure de prière';

  @override
  String notifBodyTime(String vakit) {
    return '$vakit : c\'est l\'heure.';
  }

  @override
  String get notifTitleUpcoming => 'L\'heure approche';

  @override
  String notifBodyUpcoming(String vakit, int minute) {
    return '$vakit dans $minute minutes.';
  }

  @override
  String get navPrayer => 'Accueil';

  @override
  String get navQibla => 'Qibla';

  @override
  String get menuTitle => 'Paramètres';

  @override
  String get aboutAds => 'À propos des publicités';

  @override
  String get adInfoTitle => 'Pourquoi Vaktinde affiche-t-il des publicités ?';

  @override
  String get adInfoBody =>
      'Afin de proposer Vaktinde gratuitement et sans inscription, nous affichons un nombre limité de publicités dans l\'application. Les revenus publicitaires nous aident à couvrir les frais de développement et de maintenance de l\'application.\n\nAucune publicité plein écran n\'est affichée à l\'ouverture du Coran, de la Qibla, du Compteur de dhikr, des Invocations et du Guide de la prière ; sur les autres écrans également, nous veillons à ce que les publicités restent peu fréquentes.\n\nMerci de votre compréhension.';

  @override
  String get adInfoGotIt => 'J\'ai compris';

  @override
  String get sectionLocation => 'POSITION & HORAIRES';

  @override
  String get changeLocation => 'Changer la position';

  @override
  String get citySelect => 'Sélectionner la ville';

  @override
  String get save => 'Enregistrer';

  @override
  String get cancel => 'Annuler';

  @override
  String get timeAdjustTitle => 'Ajustement des horaires';

  @override
  String get tapToCount => 'Appuyez pour compter';

  @override
  String get timeAdjustSub => 'Corriger les horaires à la minute près';

  @override
  String get timeAdjustInfo =>
      'Les horaires sont calculés pour votre position selon la méthode Diyanet. S\'ils diffèrent légèrement de ceux de votre mosquée, vous pouvez avancer ou retarder chaque horaire de quelques minutes. Le réglage s\'applique à l\'écran d\'accueil, aux widgets et aux notifications de prière.';

  @override
  String get timeAdjustReset => 'Réinitialiser';

  @override
  String timeAdjustMinutes(String value) {
    return '$value min';
  }

  @override
  String get timeAdjustSaved => 'Horaires mis à jour';

  @override
  String get trackerTitle => 'Suivi des prières';

  @override
  String get trackerExcusedTitle => 'Jours d\'excuse (menstruation)';

  @override
  String get trackerExcusedInfo =>
      'Les prières manquées pendant les menstrues ou les lochies (nifas) n\'ont pas à être rattrapées. Les jours marqués comme jours d\'excuse n\'interrompent pas la série et ne comptent ni dans le taux ni dans les prières ajoutées au qada. Les jeûnes du Ramadan manqués ces jours-là doivent en revanche être rattrapés. Marquer aujourd\'hui commence une période d\'excuse : les jours suivants sont marqués automatiquement (10 jours au maximum) ; retirez la marque d\'aujourd\'hui quand elle se termine. Pour marquer un jour passé ou retirer la marque, appuyez longuement sur le nom du jour.';

  @override
  String get trackerExcusedToday => 'Marquer aujourd\'hui comme jour d\'excuse';

  @override
  String get trackerExcusedMark => 'Marquer comme jour d\'excuse';

  @override
  String get trackerExcusedUnmark => 'Retirer la marque de jour d\'excuse';

  @override
  String get trackerExcusedMarked => 'Marqué comme jour d\'excuse.';

  @override
  String get notifStopAction => 'Arrêter';

  @override
  String get trackerExcusedPeriodStarted =>
      'Période d\'excuse commencée : les jours suivants sont marqués automatiquement (10 jours au maximum). Quand elle se termine, appuyez de nouveau longuement sur « Aujourd\'hui ».';

  @override
  String get trackerExcusedPeriodEnded => 'Période d\'excuse terminée.';

  @override
  String get excusedSilentEzanTitle => 'Adhan silencieux les jours d\'excuse';

  @override
  String get excusedSilentEzanSub =>
      'Les jours d\'excuse, les notifications des heures de prière arrivent sans son et les rappels ne sont pas programmés.';

  @override
  String get trackerExcusedUnmarked => 'Marque de jour d\'excuse retirée.';

  @override
  String get trackerExcusedCellSnack =>
      'Ce jour est marqué comme jour d\'excuse : ses prières ne sont pas comptées. Pour retirer la marque, appuyez longuement sur le nom du jour.';

  @override
  String trackerExcusedKazaConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count prières de ce jour ajoutées au qada seront déduites des compteurs de qada.',
      one:
          '1 prière de ce jour ajoutée au qada sera déduite des compteurs de qada.',
    );
    return '$_temp0';
  }

  @override
  String get trackerLegendExcused => 'Jour d\'excuse (appui long sur le jour)';

  @override
  String get fastLegendExcused => 'Jour d\'excuse (à rattraper)';

  @override
  String get trackerToday => 'Aujourd\'hui';

  @override
  String get trackerYesterday => 'Hier';

  @override
  String get trackerPrayedAction => 'J\'ai prié';

  @override
  String get trackerLast7Days => '7 derniers jours';

  @override
  String get trackerCompletion => 'Taux sur 30 jours';

  @override
  String get trackerStreak => 'Série';

  @override
  String trackerStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
      zero: '0 jour',
    );
    return '$_temp0';
  }

  @override
  String get trackerNotYet =>
      'L\'heure de cette prière n\'est pas encore arrivée.';

  @override
  String get trackerKazaButton => 'Ajouter les prières non faites au qada';

  @override
  String get trackerKazaInfo =>
      'Les prières non cochées des 30 derniers jours (depuis le début du suivi) sont ajoutées aux compteurs de qada. Chaque prière n\'est ajoutée qu\'une fois. Si vous avez accompli une prière ajoutée au qada, appuyez dessus : elle sera marquée comme accomplie et déduite du compteur de qada.';

  @override
  String trackerKazaConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count prières non cochées seront ajoutées aux compteurs de qada. Continuer ?',
      one:
          '1 prière non cochée sera ajoutée aux compteurs de qada. Continuer ?',
    );
    return '$_temp0';
  }

  @override
  String get trackerKazaAdd => 'Ajouter';

  @override
  String trackerKazaDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prières ajoutées au qada.',
      one: '1 prière ajoutée au qada.',
    );
    return '$_temp0';
  }

  @override
  String get trackerKazaNone => 'Aucune prière à ajouter au qada.';

  @override
  String get trackerKazaRemoveTitle => 'Retirer du qada ?';

  @override
  String trackerKazaRemoveConfirm(String name, int from, int to) {
    return 'Cette prière sera marquée comme accomplie. $name : le nombre à rattraper passera de $from à $to.';
  }

  @override
  String get addWidgetTitle => 'Ajouter un widget à l\'écran d\'accueil';

  @override
  String get addWidgetSub => 'Voir les horaires sans ouvrir l\'application';

  @override
  String get addWidgetHint =>
      'Choisissez-en un ; votre écran d\'accueil vous demandera de confirmer.';

  @override
  String get widgetRingName => 'Anneau de prière';

  @override
  String get widgetRingDesc =>
      'Carré : temps restant avant la prochaine prière ; l\'anneau montre le temps écoulé depuis la précédente';

  @override
  String get widgetTrackerName => 'Suivi des prières';

  @override
  String get widgetTrackerDesc =>
      'Bandeau horizontal : les cinq prières du jour ; touchez-en une pour la marquer comme accomplie';

  @override
  String get widgetLargeName => 'Horaires du jour';

  @override
  String get widgetLargeDesc =>
      'Grand format : lieu, date hégirienne, horaires du jour et temps restant';

  @override
  String get widgetWideName => 'Prochaine prière';

  @override
  String get widgetWideDesc =>
      'Bandeau horizontal : lieu, date hégirienne et temps restant avant la prochaine prière';

  @override
  String get widgetSmallName => 'Compte à rebours';

  @override
  String get widgetSmallDesc =>
      'Petit carré : temps restant avant la prochaine prière';

  @override
  String get trackerLegendPrayed => 'Accomplie';

  @override
  String get trackerLegendKaza => 'Ajoutée au qada';

  @override
  String kerahatActive(String range) {
    return 'Temps makruh en cours : $range';
  }

  @override
  String kerahatUpcoming(String range) {
    return 'Le temps makruh approche : $range';
  }

  @override
  String get endReminderTitle => 'Rappel avant la fin du temps de prière';

  @override
  String get dailyContentNotifTitle =>
      'Notifications du verset et du hadith du jour';

  @override
  String get persistentNotifTitle => 'Notification permanente';

  @override
  String get persistentNotifSub =>
      'Affiche dans la barre de notifications le temps restant avant la prochaine prière et les horaires du jour.';

  @override
  String get dailyContentNotifSub =>
      'Envoie un verset chaque matin et un hadith chaque soir.';

  @override
  String get religiousDaysNotifTitle =>
      'Notifications des jours religieux et des nuits bénies';

  @override
  String get religiousDaysNotifSub =>
      'Vous rappelle le matin même les nuits bénies, les fêtes et les autres jours religieux.';

  @override
  String get fridayNotifTitle => 'Notification du vendredi';

  @override
  String get fridayNotifSub =>
      'Vous rappelle le vendredi matin de lire la sourate Al-Kahf et d\'envoyer des messages du vendredi.';

  @override
  String get fridayNotifBody =>
      'N\'oubliez pas de lire la sourate Al-Kahf et d\'envoyer un message du vendredi à vos proches.';

  @override
  String get fridayKehfAction => 'Sourate Al-Kahf';

  @override
  String get religiousDaysChannel => 'Jours religieux et nuits bénies';

  @override
  String get ucAylarBaslangici => 'Début des trois mois bénis';

  @override
  String get ramazanArefesi => 'Dernier jour du Ramadan';

  @override
  String get kurbanArefesi => 'Jour d\'Arafat';

  @override
  String get ucAylarNotifBody =>
      'Les trois mois bénis de Rajab, Chaabane et Ramadan commencent aujourd\'hui. Qu\'ils vous apportent de nombreuses bénédictions.';

  @override
  String get ucAylarRegaipTitle => 'Trois mois bénis et Nuit du Raghaïb';

  @override
  String get ucAylarRegaipNotifBody =>
      'Les trois mois bénis commencent aujourd\'hui, et ce soir, c\'est la Nuit du Raghaïb. Que cette nuit et ces mois soient bénis pour vous.';

  @override
  String get regaipKandiliNotifBody =>
      'Ce soir commence la Nuit du Raghaïb. Qu\'elle soit bénie pour vous.';

  @override
  String get miracKandiliNotifBody =>
      'Ce soir commence la nuit d\'Isra et Mi\'raj. Qu\'elle soit bénie pour vous.';

  @override
  String get beratKandiliNotifBody =>
      'Ce soir commence la nuit de la mi-Chaabane (Bara\'at). Qu\'elle soit bénie pour vous.';

  @override
  String get mevlidKandiliNotifBody =>
      'Ce soir commence la nuit du Mawlid. Qu\'elle soit bénie pour vous.';

  @override
  String get kadirGecesiNotifBody =>
      'Ce soir commence la Nuit du Destin (Qadr). Qu\'elle soit bénie pour vous.';

  @override
  String get ramazanBaslangiciNotifBody =>
      'Le Ramadan commence demain : la première prière de tarawih et le premier suhoor ont lieu cette nuit. Bon Ramadan !';

  @override
  String get ramazanArefesiNotifBody =>
      'Demain, c\'est l\'Aïd al-Fitr. Aïd Moubarak par avance !';

  @override
  String get ramazanBayramiNotifBody =>
      'Aïd Moubarak ! Qu\'Allah accepte notre jeûne et nos prières.';

  @override
  String get kurbanArefesiNotifBody =>
      'Demain, c\'est l\'Aïd al-Adha. Aïd Moubarak par avance !';

  @override
  String get kurbanBayramiNotifBody =>
      'Aïd Moubarak ! Qu\'Allah accepte vos sacrifices et vos bonnes actions.';

  @override
  String get hicriYilbasiNotifBody =>
      'Aujourd\'hui, c\'est le Nouvel An islamique. Que cette nouvelle année soit source de bien et de bénédictions.';

  @override
  String get asureGunuNotifBody =>
      'Aujourd\'hui, c\'est le jour d\'Achoura. Qu\'il soit source de bien et de bénédictions.';

  @override
  String get privacyPolicy => 'Politique de confidentialité';

  @override
  String get endReminderSub =>
      'Vous avertit avant la fin du temps d\'une prière non cochée.';

  @override
  String get endReminderNotifTitle => 'Fin du temps de prière';

  @override
  String endReminderNotifBody(String vakit, int minute) {
    return '$vakit : le temps de prière se termine dans $minute minutes.';
  }

  @override
  String get endReminderChannel => 'Rappels de fin du temps de prière';

  @override
  String get ramadanIftarTitle => 'Heure de l\'iftar';

  @override
  String ramadanIftarBody(String vakit) {
    return 'L\'heure de $vakit est arrivée. Bon iftar !';
  }

  @override
  String get ramadanImsakTitle => 'Heure de l\'imsak';

  @override
  String get ramadanImsakBody => 'Le temps du suhoor est terminé. Bon jeûne !';

  @override
  String get sectionSupport => 'SUPPORT';

  @override
  String get shareApp => 'Partager avec un ami';

  @override
  String get rateApp => 'Évaluez-nous';

  @override
  String get contactUs => 'Contact et signalement de bug';

  @override
  String shareText(String link) {
    return 'J\'ai trouvé une super application d\'horaires de prière ! Téléchargez-la ici : $link';
  }

  @override
  String get okUnderstood => 'OK, j\'ai compris';

  @override
  String get religiousDaysTitle => 'Jours religieux';

  @override
  String get noDataFound => 'Aucune donnée trouvée.';

  @override
  String noDataForYear(int year) {
    return 'Aucune donnée trouvée pour l\'année $year.';
  }

  @override
  String religiousDaysListTitle(int year) {
    return 'Liste des jours religieux de $year';
  }

  @override
  String get missedPrayersTitle => 'Suivi des prières manquées';

  @override
  String get kazaCalcTitle => 'Calculateur de qada';

  @override
  String get kazaCalcSubtitle =>
      'Estimez votre qada à partir de la période sans prière';

  @override
  String get kazaCalcPeriod => 'Période sans prière';

  @override
  String get kazaCalcYears => 'Années';

  @override
  String get kazaCalcMonths => 'Mois';

  @override
  String get kazaCalcOptional => 'Facultatif';

  @override
  String get kazaCalcExcused => 'Jours de menstrues par mois (en moyenne)';

  @override
  String get kazaCalcRamadans => 'Ramadans non jeûnés';

  @override
  String get kazaCalcFastDays => 'Jeûnes manqués (jours)';

  @override
  String get kazaCalcAddRamadan => '+1 Ramadan (+30 jours)';

  @override
  String get kazaCalcOptionalInfo =>
      'Les prières manquées pendant les menstrues n\'ont pas à être rattrapées : les jours saisis sont déduits des prières. Ils ne sont pas déduits du jeûne : les jeûnes manqués pendant les menstrues doivent aussi être rattrapés. Vous pouvez saisir les jeûnes manqués jour par jour ou ajouter +30 jours pour un Ramadan complet.';

  @override
  String get kazaCalcResult => 'Qada estimé';

  @override
  String get kazaCalcEachPrayer => 'Chaque prière et witr';

  @override
  String get kazaCalcNote =>
      'Il s\'agit d\'une estimation (une année compte 365 jours, un mois 30). Pour un avis sûr, consultez un imam ou un savant.';

  @override
  String get kazaCalcAdd => 'Ajouter aux compteurs de qada';

  @override
  String get kazaCalcConfirmTitle => 'Ajouter aux compteurs de qada ?';

  @override
  String kazaCalcConfirm(int prayers, int fasts) {
    return 'Chaque prière et witr : +$prayers\nJeûne : +$fasts\n\nCes nombres s\'ajoutent aux compteurs actuels, rien n\'est remplacé.';
  }

  @override
  String get kazaCalcAdded => 'Estimation ajoutée aux compteurs de qada.';

  @override
  String kazaDurationYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String kazaDurationMonths(int count) {
    return '$count mois';
  }

  @override
  String kazaDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String kazaCompletionEstimate(String duration) {
    return 'En rattrapant 1 journée de prières par jour, vos prières manquées seront terminées dans environ $duration.';
  }

  @override
  String get missedPrayersInfo =>
      'Notez ici vos prières manquées et déduisez-les au fur et à mesure.\n(Appuyez sur le nombre pour une saisie manuelle)';

  @override
  String editMissedTitle(String title) {
    return 'Modifier le compteur : $title';
  }

  @override
  String get missedCountLabel => 'Nombre à rattraper';

  @override
  String get missedCountHint => 'Ex. : 150';

  @override
  String get sabah => 'Fajr';

  @override
  String get vitir => 'Witr';

  @override
  String get oruc => 'Jeûne';

  @override
  String timeLeftFor(String vakit) {
    return '$vakit dans';
  }

  @override
  String get tomorrow => '(Demain)';

  @override
  String get fridayMessagesTitle => 'Messages du vendredi';

  @override
  String get esmaulHusnaTitle => 'Noms d\'Allah';

  @override
  String get zakatTitle => 'Calculatrice de Zakat';

  @override
  String get fitreTitle => 'Fitra et fidya';

  @override
  String get toolFitreDesc => 'Calcul de la fitra et de la fidya';

  @override
  String get trackerTabTrack => 'Suivi';

  @override
  String get trackerTabKaza => 'Qada';

  @override
  String get trackerBadgesTitle => 'Objectifs';

  @override
  String trackerBadgeEarned(String date) {
    return 'Atteint · $date';
  }

  @override
  String trackerBadgeSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Félicitations ! Vous avez atteint votre objectif de série de $count jours.',
    );
    return '$_temp0';
  }

  @override
  String get fitreInfo =>
      'Le montant par personne est la fitra (sadaqat al-fitr) minimale fixée par la Diyanet, l\'autorité religieuse turque ; la fitra peut être donnée en argent ou en nourriture. La fidya est due par les personnes qui ne peuvent pas jeûner en raison de leur grand âge ou d\'une maladie sans espoir de guérison : une fitra pour chaque jour. Si vous vivez hors de Turquie, vous pouvez saisir le montant fixé là où vous vivez.';

  @override
  String get fitreAmountLabel => 'Montant par personne';

  @override
  String fitreSource(String source, String year) {
    return 'Source : $source, $year';
  }

  @override
  String get fitreResetAmount => 'Rétablir le montant par défaut';

  @override
  String get fitreSectionTitle => 'Fitra';

  @override
  String get fitrePeopleLabel => 'Nombre de personnes';

  @override
  String get fidyeSectionTitle => 'Fidya';

  @override
  String get fidyeDaysLabel => 'Nombre de jours';

  @override
  String get fitreTotal => 'Total';

  @override
  String get fastTitle => 'Jeûne du Ramadan';

  @override
  String fastCount(int done, int total) {
    return '$done/$total jours';
  }

  @override
  String get fastInfo =>
      'Appuyez sur les jours où vous avez jeûné. Les jours manqués sont ajoutés une seule fois au compteur de jeûnes à rattraper ; si vous avez finalement jeûné un jour ajouté au qada, appuyez dessus pour le déduire du compteur.';

  @override
  String get fastLegendFasted => 'Jeûné';

  @override
  String get fastLegendKaza => 'Ajouté au qada';

  @override
  String get fastKazaButton => 'Ajouter les jeûnes manqués au qada';

  @override
  String fastKazaConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count jours non cochés seront ajoutés au compteur de jeûnes à rattraper. Continuer ?',
      one:
          '1 jour non coché sera ajouté au compteur de jeûnes à rattraper. Continuer ?',
    );
    return '$_temp0';
  }

  @override
  String fastKazaDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours ajoutés au qada.',
      one: '1 jour ajouté au qada.',
    );
    return '$_temp0';
  }

  @override
  String get fastKazaNone => 'Aucun jour à ajouter au qada.';

  @override
  String get fastKazaRemoveTitle => 'Retirer du qada ?';

  @override
  String fastKazaRemoveConfirm(int from, int to) {
    return 'Ce jour sera marqué comme jeûné et le nombre de jeûnes à rattraper passera de $from à $to.';
  }

  @override
  String get fastFastedAction => 'J\'ai jeûné';

  @override
  String get zakatCalculatorTitle => 'Calculatrice intelligente de Zakat';

  @override
  String get liveRatesLoading => 'Récupération des taux de change...';

  @override
  String get liveRatesInfo =>
      'Vous pouvez modifier manuellement les taux récupérés automatiquement.';

  @override
  String get goldType => 'Type d\'or';

  @override
  String get goldAmount => 'Quantité / Grammes';

  @override
  String get goldUnitPrice => 'Prix unitaire';

  @override
  String get currencyType => 'Type de devise';

  @override
  String get currencyAmount => 'Montant';

  @override
  String get currencyRate => 'Taux actuel';

  @override
  String get calculateButton => 'CALCULER';

  @override
  String get zakatResultTitle => 'Votre Zakat à payer';

  @override
  String get netAssets => 'Actifs nets :';

  @override
  String get qiblaTitle => 'Boussole Qibla';

  @override
  String get locationServiceOff =>
      'Service de localisation désactivé. Veuillez l\'activer.';

  @override
  String get locationPermissionDenied =>
      'Autorisation de localisation refusée.';

  @override
  String get noCompass => 'Pas de boussole sur cet appareil.';

  @override
  String get qiblaFound => 'VOUS AVEZ TROUVÉ LA QIBLA !';

  @override
  String qiblaAngle(String angle) {
    return 'Angle de la Qibla : $angle°';
  }

  @override
  String get keepAwayMetal =>
      'Tenez le téléphone éloigné des objets métalliques.';

  @override
  String get goldGram => 'Gramme d\'or (24 carats)';

  @override
  String get goldQuarter => 'Quart d\'or';

  @override
  String get goldFull => 'Pièce d\'or entière';

  @override
  String get typeOther => 'Autre (saisie manuelle)';

  @override
  String get usd => 'Dollar US (USD)';

  @override
  String get eur => 'Euro (EUR)';

  @override
  String get gbp => 'Livre sterling (GBP)';

  @override
  String get sectionAppearance => 'APPARENCE & LANGUE';

  @override
  String get appearanceSettings => 'Paramètres d\'apparence';

  @override
  String get appearanceSub => 'Thème, arrière-plan et taille du texte';

  @override
  String get textSizeTitle => 'Taille du texte';

  @override
  String get textSizeNormal => 'Normale';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeExtraLarge => 'Très grande';

  @override
  String get whatsNewTextSizeDesc =>
      'Agrandissez le texte directement dans l\'application.';

  @override
  String get sectionNotifications => 'NOTIFICATIONS';

  @override
  String get notificationSettingsTitle => 'Paramètres des notifications';

  @override
  String get notificationSettingsSub =>
      'Rappels, verset du jour, nuits bénies, vendredi, notification permanente';

  @override
  String get ezanAlarmsTitle => 'Alarmes d\'adhan';

  @override
  String get ezanAlarmsSub =>
      'Son de l\'adhan et rappel anticipé pour chaque prière';

  @override
  String get privacyAdsTitle => 'Confidentialité et publicités';

  @override
  String get privacyAdsSub =>
      'Politique de confidentialité et informations sur les publicités';

  @override
  String get privacyAdsConsentSub =>
      'Confidentialité des annonces et politique de confidentialité';

  @override
  String get themeMode => 'Thème';

  @override
  String get themeSystem => 'Système';

  @override
  String get themeLight => 'Clair';

  @override
  String get themeDark => 'Sombre';

  @override
  String get bgImage => 'Image de fond';

  @override
  String get bgDefault => 'Par défaut';

  @override
  String get bgPlain => 'Uni';

  @override
  String get bgMosque => 'Mosquée';

  @override
  String get bgKaaba => 'Kaaba';

  @override
  String get zakatEligible => 'La Zakat est due';

  @override
  String get zakatNotEligible => 'La Zakat n\'est pas due';

  @override
  String get nisabLimit => 'Seuil du nisab (80,18 g d\'or)';

  @override
  String get belowNisabMessage =>
      'Vos actifs nets étant inférieurs au seuil du nisab, la Zakat n\'est pas obligatoire.';

  @override
  String get searchLocationTitle => 'Rechercher un lieu (monde entier)';

  @override
  String get searchLocationHint => 'Ville ou pays (ex. : Paris)';

  @override
  String get searchInitial => 'Tapez le lieu que vous souhaitez rechercher...';

  @override
  String get searchNotFound => 'Position introuvable.';

  @override
  String get searchError => 'Aucun résultat trouvé. Veuillez réessayer.';

  @override
  String locationSelected(String city) {
    return 'Lieu sélectionné : $city';
  }

  @override
  String channelSoundPrefix(String soundName) {
    return 'Son : $soundName';
  }

  @override
  String get channelSilentPrayers => 'Notifications d\'adhan silencieuses';

  @override
  String get tickerEzan => 'Heure de prière';

  @override
  String get fetchingLocation => 'Localisation en cours...';

  @override
  String get directionNorth => 'N';

  @override
  String get directionSouth => 'S';

  @override
  String get directionEast => 'E';

  @override
  String get directionWest => 'O';

  @override
  String get zakatDescription =>
      'Calculez votre Zakat en détail selon les directives religieuses et les taux actuels du marché.';

  @override
  String get cashAndCurrencyTitle => 'Espèces et devises';

  @override
  String get goldAndSilverTitle => 'Or et argent';

  @override
  String get silverGram => 'Argent (grammes)';

  @override
  String get unitPrice => 'Prix unitaire';

  @override
  String get commercialGoodsTitle => 'Biens commerciaux';

  @override
  String get commercialEvalCurrency => 'Devise d\'évaluation';

  @override
  String get commercialGoodsValue => 'Valeur des biens';

  @override
  String get exchangeRateValue => 'Taux de change';

  @override
  String get receivablesTitle => 'Créances (recouvrables)';

  @override
  String get receivableType => 'Type (espèces, devise, or)';

  @override
  String get amountOrCount => 'Montant / Quantité';

  @override
  String get otherAssetsTitle => 'Autres actifs';

  @override
  String get assetType => 'Type d\'actif';

  @override
  String get currencyLabel => 'Devise';

  @override
  String get valueOrAmount => 'Valeur / Montant';

  @override
  String get agriProductsTitle => 'Produits agricoles (ouchr)';

  @override
  String get agriDiyanetNote =>
      'Comme le nisab ne s\'applique pas aux produits agricoles, le montant déclaré est directement ajouté à votre total de Zakat.';

  @override
  String get harvestedProductValue => 'Valeur du produit récolté';

  @override
  String get irrigationMethod => 'Méthode d\'irrigation';

  @override
  String get debtsTitle => 'Dettes (à déduire)';

  @override
  String get debtType => 'Type de dette (espèces, devise, or)';

  @override
  String get zakatAgriIncluded =>
      'Incluant la Zakat des produits agricoles (ouchr)';

  @override
  String get assetCheck => 'Chèque';

  @override
  String get assetBond => 'Billet à ordre';

  @override
  String get assetSukuk => 'Sukuk';

  @override
  String get assetLeaseCert => 'Certificat de location';

  @override
  String get assetStock => 'Actions';

  @override
  String get agriSoil => 'Agriculture (en terre)';

  @override
  String get agriSoilless => 'Agriculture (hors-sol)';

  @override
  String get agriRateNoCost => 'Sans frais (pluie/rivière) - 10 %';

  @override
  String get agriRateCostly => 'Avec frais (moteur/transport) - 5 %';

  @override
  String get toImsak => 'Imsak dans';

  @override
  String get toGunes => 'Lever du soleil dans';

  @override
  String get toOgle => 'Dhuhr dans';

  @override
  String get toIkindi => 'Asr dans';

  @override
  String get toAksam => 'Maghrib dans';

  @override
  String get toYatsi => 'Isha dans';

  @override
  String get lowAccuracyWarning =>
      'La boussole est mal étalonnée. Veuillez dessiner un « 8 » en l\'air avec votre téléphone.';

  @override
  String get qiblaDirection => 'Direction de la Qibla';

  @override
  String get zikirmatikTitle => 'Compteur de dhikr';

  @override
  String get targetReached => 'Objectif atteint !';

  @override
  String get resetCounter => 'Réinitialiser';

  @override
  String targetCount(int target) {
    return 'Objectif : $target';
  }

  @override
  String get setTarget => 'Définir l\'objectif';

  @override
  String get dhikrOther => 'Autre (dhikr personnalisé)';

  @override
  String get customDhikrHint => 'Tapez votre dhikr';

  @override
  String get zikirSettings => 'Paramètres';

  @override
  String get vibration => 'Vibration';

  @override
  String get sound => 'Effet sonore';

  @override
  String get keepAwake => 'Garder l\'écran allumé';

  @override
  String get appearance => 'Apparence';

  @override
  String get themeModern => 'Bouton moderne';

  @override
  String get themeClassic => 'Tasbih classique';

  @override
  String get dhikrListTitle => 'Liste des dhikrs';

  @override
  String get addCustomDhikr => 'Ajouter un nouveau dhikr';

  @override
  String get customDhikrAdded => 'Dhikr ajouté avec succès.';

  @override
  String get customDhikrLimit =>
      'Vous pouvez ajouter jusqu\'à 20 dhikrs personnalisés !';

  @override
  String get deleteDhikr => 'Supprimer';

  @override
  String get dhikrInfo => 'Sens et source';

  @override
  String get statisticsTitle => 'Statistiques';

  @override
  String zikirTodayCount(int count) {
    return 'Aujourd\'hui : $count';
  }

  @override
  String get monthly => 'Mensuel';

  @override
  String get yearly => 'Annuel';

  @override
  String get totalDhikr => 'Total des dhikrs';

  @override
  String get today => 'Aujourd\'hui';

  @override
  String get statsEmpty => 'Pas encore de données de dhikr.';

  @override
  String get dhikrYaAllah => 'Ya Allah (J.J.)';

  @override
  String get dhikrYaRahman => 'Ya Rahman (J.J.)';

  @override
  String get dhikrYaRahim => 'Ya Rahim (J.J.)';

  @override
  String get dhikrYaSafi => 'Ya Shafi (J.J.)';

  @override
  String get dhikrYaRezzak => 'Ya Razzaq (J.J.)';

  @override
  String get dhikrYaFettah => 'Ya Fattah (J.J.)';

  @override
  String get mainDhikrs => 'Dhikrs de base';

  @override
  String get esmaulHusnaTab => 'Noms d\'Allah';

  @override
  String get qiblaCalibration =>
      'Pour que la boussole soit précise, dessinez un « 8 » en l\'air avec votre téléphone.';

  @override
  String get hicriYilbasi => 'Nouvel An islamique';

  @override
  String get asureGunu => 'Jour d\'Achoura';

  @override
  String get mevlidKandili => 'Mawlid';

  @override
  String get miracKandili => 'Isra et Mi\'raj';

  @override
  String get beratKandili => 'Nuit de la mi-Chaabane (Bara\'at)';

  @override
  String get ramazanBaslangici => 'Début du Ramadan';

  @override
  String get kadirGecesi => 'Nuit du Destin (Qadr)';

  @override
  String get ramazanBayrami => 'Aïd al-Fitr';

  @override
  String get kurbanBayrami => 'Aïd al-Adha';

  @override
  String get regaipKandili => 'Nuit du Raghaïb';

  @override
  String get tabTimes => 'Horaires';

  @override
  String get tabAlarms => 'Alarmes';

  @override
  String get locationFoundNoName =>
      'Position trouvée, mais le nom du lieu est introuvable.';

  @override
  String get dailyAyahTitle => 'Verset du jour';

  @override
  String get onboardingWelcome => 'Hoş Geldiniz / Bienvenue';

  @override
  String get onboardingSelectLanguage =>
      'Lütfen kullanmak istediğiniz dili seçin.\nVeuillez sélectionner votre langue.';

  @override
  String get calibrationRequired => 'Étalonnage requis';

  @override
  String get qiblaAccuracyNote =>
      'La boussole indique une direction approximative ; le métal, les aimants et les appareils électroniques peuvent la fausser.';

  @override
  String get qiblaTipsTitle => 'Pour un résultat précis';

  @override
  String get qiblaTipFlat => 'Tenez le téléphone à plat, parallèle au sol.';

  @override
  String get qiblaTipCalibrate =>
      'Étalonnez la boussole en dessinant un « 8 » en l\'air avec votre téléphone.';

  @override
  String get qiblaTipMagneticCase =>
      'Retirez la coque aimantée, le cas échéant.';

  @override
  String get qiblaTipMetal =>
      'Éloignez-vous des objets métalliques et des appareils électroniques.';

  @override
  String get qiblaTipMosque =>
      'Si possible, comparez avec la direction de la Qibla d\'une mosquée.';

  @override
  String qiblaAngleTrueNorth(String angle) {
    return 'Angle de la Qibla : $angle° (par rapport au nord géographique)';
  }

  @override
  String qiblaDeclination(String deg) {
    return 'Déclinaison magnétique : $deg° (corrigée automatiquement)';
  }

  @override
  String get qiblaInterferenceWarning =>
      'Interférence magnétique détectée : éloignez le téléphone des objets métalliques, des coques aimantées et des appareils électroniques.';

  @override
  String get gold22kGram => 'Gramme d\'or 22 carats';

  @override
  String get goldAtaToptan => 'Ata (prix de gros)';

  @override
  String get goldAtaCumhuriyet => 'Ata Cumhuriyet';

  @override
  String get gold22kBracelet => 'Bracelet 22 carats';

  @override
  String get gold18k => 'Or 18 carats';

  @override
  String get gold14k => 'Or 14 carats';

  @override
  String get goldHalf => 'Demi-or';

  @override
  String get goldGremse => 'Or Gremse';

  @override
  String get goldAtaBesli => 'Ata Besli';

  @override
  String get goldResat => 'Or Resat';

  @override
  String get goldHamit => 'Or Hamit';

  @override
  String get currencyChf => 'Franc suisse';

  @override
  String get currencyJpy => 'Yen japonais';

  @override
  String get currencySar => 'Riyal saoudien';

  @override
  String get currencyAud => 'Dollar australien';

  @override
  String get currencyCad => 'Dollar canadien';

  @override
  String get currencyRub => 'Rouble russe';

  @override
  String get currencyAzn => 'Manat azerbaïdjanais';

  @override
  String get currencyCny => 'Yuan chinois';

  @override
  String get currencyRon => 'Leu roumain';

  @override
  String get currencyAed => 'Dirham des EAU';

  @override
  String get currencyBgn => 'Lev bulgare';

  @override
  String get currencyKwd => 'Dinar koweïtien';

  @override
  String get currencyTry => 'Livre turque';

  @override
  String get editCounterTitle => 'Modifier le compteur';

  @override
  String get resetCounterConfirm =>
      'Voulez-vous vraiment réinitialiser le compteur ?';

  @override
  String get imsakiyeTitle => 'Calendrier des prières';

  @override
  String get widgetRamadanName => 'Compte à rebours du Ramadan';

  @override
  String get widgetRamadanDesc =>
      'Carré : temps restant avant l\'iftar et la fin du suhoor ; hors Ramadan, jours restants avant son début';

  @override
  String widgetRamadanDay(String day) {
    return 'Ramadan · jour $day';
  }

  @override
  String get widgetRamadanUntil => 'Jours avant le Ramadan';

  @override
  String get toolsGroupPrayer => 'Prière';

  @override
  String get toolsGroupInfo => 'Connaissances';

  @override
  String get toolsGroupCalc => 'Calculs';

  @override
  String get toolImsakiyeDesc => 'Horaires du mois et du Ramadan';

  @override
  String get toolTrackerDesc => 'Prières accomplies et compteurs de qada';

  @override
  String get toolReligiousDaysDesc => 'Nuits bénies et fêtes';

  @override
  String get nearbyMosquesTitle => 'Mosquées à proximité';

  @override
  String get toolNearbyMosquesDesc =>
      'Trouvez les mosquées les plus proches sur la carte';

  @override
  String get nearbyMosquesQuery => 'mosquée';

  @override
  String get nearbyMosquesError => 'Impossible d\'ouvrir la carte.';

  @override
  String get toolEsmaDesc => 'Les 99 noms et leur sens';

  @override
  String get duasTitle => 'Invocations';

  @override
  String get duaSearchHint => 'Rechercher une invocation';

  @override
  String get duaNoResults =>
      'Aucune invocation ne correspond à votre recherche';

  @override
  String duaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count invocations',
      one: '1 invocation',
    );
    return '$_temp0';
  }

  @override
  String get storiesTitle => 'Récits';

  @override
  String get toolStoriesDesc =>
      'Prophètes, vie du Prophète, Compagnons et savants';

  @override
  String get storiesNote =>
      'Les résumés s\'appuient sur le Noble Coran et sur des sources de hadith, de sira et de biographie. Pour les détails religieux, consultez un savant.';

  @override
  String storyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count récits',
      one: '1 récit',
    );
    return '$_temp0';
  }

  @override
  String get storyLesson => 'Leçon';

  @override
  String get prayerGuideTitle => 'Guide de la prière';

  @override
  String get toolPrayerGuideDesc =>
      'Ablutions et déroulement de la prière, pas à pas';

  @override
  String get prayerGuideTabWudu => 'Ablutions';

  @override
  String get prayerGuideTabFards => 'Obligations';

  @override
  String get prayerGuideTabRakats => 'Rak\'as';

  @override
  String get prayerGuideTabSteps => 'Déroulement';

  @override
  String prayerGuideTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count fois',
      one: 'une fois',
    );
    return '$_temp0';
  }

  @override
  String get toolDuasDesc =>
      'Tasbih, invocations du matin, du soir et du quotidien';

  @override
  String get duaTransliteration => 'Translittération';

  @override
  String get duaMeaning => 'Signification';

  @override
  String get tesbihatTitle => 'Tasbih après la prière';

  @override
  String get tesbihatDesc => 'Ayat al-Kursi, 33 × 3 tasbih et invocation';

  @override
  String tesbihatStep(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get tesbihatTapWhenRead => 'Appuyez après la récitation';

  @override
  String get tesbihatRestart => 'Recommencer';

  @override
  String ramadanShareTitle(int day) {
    return 'Ramadan · Jour $day';
  }

  @override
  String ramadanShareIftarIn(String time) {
    return 'Iftar dans $time';
  }

  @override
  String ramadanShareSahurIn(String time) {
    return 'Fin du suhoor dans $time';
  }

  @override
  String ramadanShareIftarAt(String time) {
    return 'Iftar $time';
  }

  @override
  String ramadanShareImsakAt(String time) {
    return 'Imsak $time';
  }

  @override
  String ramadanShareHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String ramadanShareHours(int hours) {
    return '$hours h';
  }

  @override
  String ramadanShareMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get toolFridayDesc => 'Messages prêts à partager';

  @override
  String get quranTitle => 'Le Saint Coran';

  @override
  String get quranTabSurahs => 'Sourates';

  @override
  String get quranTabJuz => 'Juz';

  @override
  String get quranSearchHint => 'Rechercher une sourate (nom ou numéro)';

  @override
  String get quranNoResults => 'Aucune sourate ne correspond à votre recherche';

  @override
  String quranJuz(int juz) {
    return 'Juz $juz';
  }

  @override
  String quranPage(int page) {
    return 'Page $page';
  }

  @override
  String quranAyahRange(int from, int to) {
    return 'Versets $from à $to';
  }

  @override
  String get quranBookmark => 'Signet';

  @override
  String get quranViewSettings => 'Affichage';

  @override
  String get quranModePage => 'Page';

  @override
  String get quranModePageDesc => 'Texte arabe continu, comme dans le Mushaf';

  @override
  String get quranModeAyah => 'Verset par verset';

  @override
  String get quranModeAyahDesc =>
      'Chaque verset sur sa propre carte, avec sa traduction';

  @override
  String get quranModeTranslation => 'Traduction';

  @override
  String get quranModeTranslationDesc =>
      'Traduction seule, en lecture continue';

  @override
  String get quranArabicSize => 'Texte arabe';

  @override
  String get quranTranslationSize => 'Texte de la traduction';

  @override
  String get quranTranslationSmaller => 'Réduire la traduction';

  @override
  String get quranTranslationLarger => 'Agrandir la traduction';

  @override
  String get quranGoToAyah => 'Aller au verset';

  @override
  String quranAyahNumberLabel(int count) {
    return 'Numéro du verset (1–$count)';
  }

  @override
  String get quranGo => 'Aller';

  @override
  String get quranPreviousSurah => 'Sourate précédente';

  @override
  String get quranNextSurah => 'Sourate suivante';

  @override
  String get quranSwipeNextHint =>
      'Balayez vers le haut pour passer à la sourate suivante';

  @override
  String get toolQuranDesc => 'Sourates, texte arabe et traduction';

  @override
  String get quranContinue => 'Reprendre la lecture';

  @override
  String quranAyahRef(String surah, int ayah) {
    return '$surah, verset $ayah';
  }

  @override
  String quranAyahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count versets',
      one: '1 verset',
    );
    return '$_temp0';
  }

  @override
  String get quranMeccan => 'Mecquoise';

  @override
  String get quranMedinan => 'Médinoise';

  @override
  String get quranLoadError =>
      'Impossible de charger la sourate. Vérifiez votre connexion Internet et réessayez.';

  @override
  String get quranBookmarkSave => 'Ajouter un signet';

  @override
  String get quranBookmarkRemove => 'Retirer le signet';

  @override
  String get quranBookmarkSaved => 'Signet ajouté';

  @override
  String get quranBookmarkRemoved => 'Signet retiré';

  @override
  String get quranShareAyah => 'Partager le verset';

  @override
  String get quranFontSmaller => 'Réduire le texte arabe';

  @override
  String get quranFontLarger => 'Agrandir le texte arabe';

  @override
  String get quranTextSource => 'Texte arabe : projet Tanzil (tanzil.net)';

  @override
  String get hatimTitle => 'Khatm';

  @override
  String get hatimIntro => 'Lisez tout le Coran avec un programme quotidien.';

  @override
  String get hatimStart => 'Lancer un khatm';

  @override
  String hatimPagesPerDay(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pages par jour',
      one: '1 page par jour',
    );
    return '$_temp0';
  }

  @override
  String hatimDuration(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'en $months mois',
      one: 'en 30 jours',
    );
    return '$_temp0';
  }

  @override
  String get hatimRamadan => 'Khatm pendant le Ramadan';

  @override
  String hatimProgress(int page, int total, String percent) {
    return 'Page $page sur $total · $percent';
  }

  @override
  String hatimToday(int read, int goal) {
    return 'Aujourd\'hui $read / $goal pages';
  }

  @override
  String get hatimContinue => 'Continuer';

  @override
  String get hatimEnterPage => 'Saisir la page';

  @override
  String hatimPageLabel(int total) {
    return 'Dernière page lue (1–$total)';
  }

  @override
  String get hatimReminder => 'Rappel';

  @override
  String get hatimReminderDaily => 'Me le rappeler chaque jour';

  @override
  String get hatimReminderTime => 'Heure';

  @override
  String get hatimChangePlan => 'Modifier le programme';

  @override
  String get hatimDelete => 'Supprimer le khatm';

  @override
  String get hatimDeleteConfirm =>
      'Supprimer votre programme de khatm et votre progression ? Le nombre de khatms terminés est conservé.';

  @override
  String get hatimDone => 'Khatm terminé';

  @override
  String get hatimNew => 'Nouveau khatm';

  @override
  String hatimCount(int count) {
    return 'Khatms terminés : $count';
  }

  @override
  String get hatimCompleted =>
      'Votre khatm est terminé. Qu\'Allah l\'accepte !';

  @override
  String get hatimReminderChannel => 'Rappel de khatm';

  @override
  String get hatimReminderBody =>
      'N\'oubliez pas votre lecture du khatm aujourd\'hui.';

  @override
  String hatimTodayRange(int from, int to) {
    return 'Lecture du jour : pages $from–$to';
  }

  @override
  String get hatimMarkRead => 'C\'est lu';

  @override
  String get hatimGoalMet => 'Lecture du jour terminée';

  @override
  String get hatimDetails => 'Détails du khatm';

  @override
  String hatimTargetLine(String date) {
    return 'Objectif : $date';
  }

  @override
  String get hatimJuzHint =>
      'Touchez un juz lu dans un mushaf imprimé pour le marquer.';

  @override
  String hatimJuzMarkRead(int juz) {
    return 'Marquer comme lu tout jusqu\'à la fin du juz $juz ?';
  }

  @override
  String hatimJuzMarkUnread(int juz) {
    return 'Marquer le juz $juz et la suite comme non lus ?';
  }

  @override
  String get hatimMark => 'Marquer';

  @override
  String get hatimUnmark => 'Retirer la marque';

  @override
  String get hatimJuzDone => 'lu';

  @override
  String get hatimJuzCurrent => 'en cours';

  @override
  String get hatimJuzPending => 'non lu';

  @override
  String get hatimNote => 'Intention';

  @override
  String get hatimNoteHint => 'Ex. : pour ma défunte mère';

  @override
  String get hatimNoteAdd => 'Ajouter une intention (facultatif)';

  @override
  String get hatimGroup => 'Khatm collectif';

  @override
  String get hatimGroupDesc => 'Répartir les 30 juz et envoyer la liste';

  @override
  String get hatimGroupPeople => 'Nombre de personnes';

  @override
  String hatimGroupLine(int person, String juz) {
    return 'Personne $person : $juz';
  }

  @override
  String hatimGroupRange(int from, int to) {
    return 'Juz $from–$to';
  }

  @override
  String get hatimGroupFooter =>
      'Prévenez quand vous avez terminé votre partie. Qu\'Allah l\'accepte.';

  @override
  String get hatimGroupShare => 'Partager la liste';

  @override
  String get hatimDuaHeader => 'Invocation après le khatm';

  @override
  String quranTranslationSource(String name) {
    return 'Traduction : $name';
  }

  @override
  String get toolZakatDesc => 'Calcul de la zakat et de l\'ouchr';

  @override
  String get toolSettingsDesc => 'Position, notifications, apparence';

  @override
  String get sectionBackup => 'SAUVEGARDE';

  @override
  String get backupExportTitle => 'Sauvegarder les données';

  @override
  String get backupExportSub =>
      'Suivi et rattrapage des prières, dhikr et paramètres (position comprise) dans un seul fichier';

  @override
  String get backupImportTitle => 'Restaurer une sauvegarde';

  @override
  String get backupImportSub =>
      'Choisissez un fichier de sauvegarde enregistré auparavant';

  @override
  String get backupShareSubject => 'Sauvegarde Vaktinde';

  @override
  String get backupRestoreConfirmTitle => 'Restaurer la sauvegarde ?';

  @override
  String backupRestoreConfirmMessage(String date) {
    return 'La sauvegarde du $date va être chargée. Vos données actuelles seront remplacées par celles de la sauvegarde : suivi des prières et du jeûne, compteurs de rattrapage, dhikr, paramètres de l\'adhan et des notifications, position et apparence. Cette action est irréversible.';
  }

  @override
  String get backupRestoreConfirm => 'Restaurer';

  @override
  String get backupRestored => 'Sauvegarde restaurée.';

  @override
  String get backupInvalidFile =>
      'Ce fichier n\'est pas une sauvegarde Vaktinde valide.';

  @override
  String get backupNewerVersion =>
      'Cette sauvegarde a été créée avec une version plus récente de l\'application. Mettez l\'application à jour, puis réessayez.';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Dans $count jours',
      one: 'Demain',
      zero: 'Aujourd\'hui',
    );
    return '$_temp0';
  }

  @override
  String get previousYear => 'Année précédente';

  @override
  String get nextYear => 'Année suivante';

  @override
  String get previousItem => 'Précédent';

  @override
  String get nextItem => 'Suivant';

  @override
  String missedChangeConfirm(String name, int from, int to) {
    return '$name : le nombre à rattraper passera de $from à $to. Enregistrer ?';
  }

  @override
  String get shareFailed => 'L\'opération a échoué. Veuillez réessayer.';

  @override
  String get zakatCurrencyNote =>
      'Tous les montants sont en livres turques (₺).';

  @override
  String get zakatCashTry => 'Espèces (₺)';

  @override
  String get zakatRatesUnavailable =>
      'Les prix de l\'or et les taux de change actuels sont indisponibles. Veuillez saisir les prix vous-même.';

  @override
  String get zakatGoldGramPrice => 'Prix du gramme d\'or 24 carats (₺)';

  @override
  String get zakatGoldGramPriceHelp => 'Sert à calculer le seuil du nisab.';

  @override
  String get zakatNisabUnknown =>
      'Sans prix de l\'or, le seuil du nisab ne peut pas être calculé. Saisissez le prix de l\'or pour un résultat correct.';

  @override
  String get imsakiyeRamadan => 'Ramadan';

  @override
  String imsakiyeRamadanTitle(int year) {
    return 'Calendrier du Ramadan $year';
  }

  @override
  String get imsakiyeDay => 'Jour';

  @override
  String get imsakiyeSunriseShort => 'Lever';

  @override
  String get imsakiyePrevMonth => 'Mois précédent';

  @override
  String get imsakiyeNextMonth => 'Mois suivant';

  @override
  String get imsakiyeNoLocation =>
      'Veuillez d\'abord choisir votre position pour afficher le calendrier. Vous pouvez la définir sur l\'écran d\'accueil ou dans les Paramètres.';

  @override
  String get imsakiyeShareError =>
      'Impossible de partager le calendrier. Veuillez réessayer.';

  @override
  String get ramadanSahurLeft => 'Temps avant le suhoor';

  @override
  String get ramadanIftarLeft => 'Temps avant l\'iftar';

  @override
  String ramadanDayLabel(int day) {
    return 'Ramadan, jour $day';
  }

  @override
  String get tipPrayerSilence =>
      'Ne soyez plus dérangé pendant la prière : le mode En prière met votre téléphone en silencieux automatiquement.';

  @override
  String get tipPrayerSilenceAction => 'Configurer';

  @override
  String get shareCardPreviewTitle => 'Style de la carte';

  @override
  String get shareCardFormatPost => 'Publication';

  @override
  String get shareCardFormatStory => 'Story';

  @override
  String get shareCardShuffle => 'Aléatoire';

  @override
  String get shareCardFitHint => 'Texte long — essayez le format Story';

  @override
  String get shareThemeEmerald => 'Émeraude';

  @override
  String get shareThemeIvory => 'Ivoire';

  @override
  String get shareThemeMidnight => 'Nuit';

  @override
  String get shareThemeSage => 'Sauge';

  @override
  String get shareThemeTerracotta => 'Argile';

  @override
  String get shareThemeGraphite => 'Graphite';

  @override
  String get whatsNewShareCardTitle => 'Nouvelles cartes de partage';

  @override
  String get whatsNewShareCardDesc =>
      'Partagez versets, hadiths, invocations et messages du vendredi en 6 thèmes, format Publication ou Story';

  @override
  String get whatsNewZakatRatesTitle => 'Cours Zakat et argent en direct';

  @override
  String get whatsNewZakatRatesDesc =>
      'Or, argent au gramme et 15 devises mis à jour automatiquement 4 fois par jour, avec cache hors ligne';
}
