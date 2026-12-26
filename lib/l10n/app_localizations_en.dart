// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Vaktinde';

  @override
  String get navZikir => 'Dhikr';

  @override
  String get todayHubTitle => 'For today';

  @override
  String get todayQuranOpen => 'Open the Holy Quran';

  @override
  String get todayFridayMessage => 'Send a Friday message';

  @override
  String get a11yAlarmSettingsHint => 'Open alarm settings';

  @override
  String get navQuran => 'Quran';

  @override
  String get showcaseQuran =>
      'Read the Holy Quran here and continue where you left off.';

  @override
  String zikirRound(int round) {
    return 'Round $round';
  }

  @override
  String zikirProgress(int count, int target) {
    return '$count / $target';
  }

  @override
  String get zikirPrevious => 'Previous dhikr';

  @override
  String get zikirNext => 'Next dhikr';

  @override
  String get zikirCountingSection => 'Counting';

  @override
  String get zikirRoundMode => 'Restart at the target (count rounds)';

  @override
  String get zikirVolumeKeys => 'Count with volume keys';

  @override
  String get zikirVolumeKeysDesc =>
      'Volume up +1, volume down −1. Only while the Dhikr screen is open; the system volume does not change.';

  @override
  String get adPrivacySettings => 'Ad Privacy Settings';

  @override
  String get adPrivacySettingsSub => 'Change your consent for personalised ads';

  @override
  String get showcaseLanguage =>
      'You can change the app language and other settings here.';

  @override
  String get showcaseStory => 'Read the ayah and hadith of the day here.';

  @override
  String get showcaseAlarms =>
      'Set adhan and reminder alarms for each prayer here.';

  @override
  String get showcaseQibla => 'Find the Qibla direction with the compass.';

  @override
  String get showcaseZikir => 'Keep track of your dhikr here.';

  @override
  String get showcaseTracker =>
      'Mark the prayers you have prayed here. On excused days, press and hold “Today”.';

  @override
  String get showcaseTools =>
      'Prayer timetable, Prayer Guide, qada calculator and more.';

  @override
  String get tipGotIt => 'Got it';

  @override
  String get tipTracker =>
      'On excused days, press and hold the day\'s name or tap the flower icon in the card\'s corner; those days won\'t break your streak. Use “Add missed prayers to qada” at the bottom to move missed prayers to your qada counters.';

  @override
  String get tipZikir =>
      'Swipe the card above left or right to change the dhikr. Turn on “Count with volume keys” in Settings to count without looking at the screen.';

  @override
  String get tipQuranReader =>
      'Use the View button at the top to choose Page, Verse by verse or Translation. On a page, tap a verse for its translation, a bookmark or sharing.';

  @override
  String get tipAlarmsSilent =>
      'To hear it even when your phone is on silent, turn on “Play in silent mode too”.';

  @override
  String get tipWidget =>
      'Add a Vaktinde widget to your home screen to see prayer times without opening the app.';

  @override
  String get tipWidgetAction => 'Add widget';

  @override
  String get whatsNewTitle => 'What\'s new';

  @override
  String get whatsNewStopTitle => 'Stop the adhan with one tap';

  @override
  String get whatsNewStopDesc =>
      'While the adhan plays, “Stop” in the notification silences it at once.';

  @override
  String get whatsNewStoriesDesc =>
      'Short stories of the prophets, the life of Prophet Muhammad, the Companions and great Islamic scholars.';

  @override
  String get whatsNewDuasDesc =>
      '87 duas in 10 categories with Arabic text, transliteration, meaning and source, now searchable.';

  @override
  String get whatsNewDhikrsTitle => 'More dhikr';

  @override
  String get whatsNewDhikrsDesc =>
      '35 ready-made dhikr with their meanings in the dhikr list.';

  @override
  String get whatsNewHatimDesc =>
      'New Khatm screen: “I\'ve read it” with one tap, juz-by-juz progress, intention and group khatm.';

  @override
  String get appGuideTitle => 'Get to know the app';

  @override
  String get appGuideSub => 'All features and how to use them';

  @override
  String get appGuideReplayTour => 'Replay the welcome tour';

  @override
  String get appGuideReplayTourSub =>
      'Restart the short tour of the home screen';

  @override
  String get guideGroupTimes => 'Prayer times & alarms';

  @override
  String get guideGroupPrayer => 'Prayer';

  @override
  String get guideGroupQuran => 'Quran & duas';

  @override
  String get guideGroupWidgets => 'Widgets';

  @override
  String get guideLocation =>
      'Tap the city name on the home screen; the list of cities works offline too.';

  @override
  String get guideAlarms =>
      'Adhan, silent notification and early reminder for each prayer. Tapping a prayer time on the home screen opens this too.';

  @override
  String get guideTracker =>
      'Mark your prayers; “Prayed” in the notification does it too. On excused days, press and hold the day\'s name.';

  @override
  String get guideKaza =>
      'Keep your qada counters; the “Qada calculator” estimates them from the time you missed.';

  @override
  String get guideQibla =>
      'Hold your phone flat; it vibrates when you face the Qibla.';

  @override
  String get guideZikir =>
      'Tap the screen to count and swipe the card to change the dhikr. Counting with volume keys is in the dhikr settings.';

  @override
  String get guideQuran =>
      'Choose Page, Verse by verse or Translation under View; tap a verse for its translation, a bookmark or sharing. Your place is saved automatically.';

  @override
  String get guideWidgets =>
      'Prayer times, countdown, prayer ring, Ramadan and prayer tracker (tap a prayer to mark it). You can also add them by pressing and holding an empty spot on your home screen and choosing Widgets.';

  @override
  String get refreshLocation => 'Refresh location';

  @override
  String get countryTurkey => 'Türkiye';

  @override
  String get locationEuropeKktc => 'Europe / Northern Cyprus';

  @override
  String get countryGermany => 'Germany';

  @override
  String get countryNetherlands => 'Netherlands';

  @override
  String get countryBelgium => 'Belgium';

  @override
  String get countryFrance => 'France';

  @override
  String get countryAustria => 'Austria';

  @override
  String get countrySwitzerland => 'Switzerland';

  @override
  String get countryUnitedKingdom => 'United Kingdom';

  @override
  String get countryDenmark => 'Denmark';

  @override
  String get countrySweden => 'Sweden';

  @override
  String get countryNorway => 'Norway';

  @override
  String get countryNorthernCyprus => 'Northern Cyprus';

  @override
  String get provinceCenter => 'Provincial capital';

  @override
  String get searchOnline => 'Search online';

  @override
  String get timesFollowPhoneClock =>
      'This place is in a different time zone: times are shown in your phone\'s time.';

  @override
  String get whatsNewSilenceDesc =>
      'Automatically silences your phone during prayers and Jumu\'ah, then restores it afterward.';

  @override
  String get whatsNewCityClockTitle => 'Selected city local time';

  @override
  String get whatsNewCityClockDesc =>
      'Prayer times follow the selected city\'s own time zone, with improved late-night Isha handling.';

  @override
  String get whatsNewKazaEstTitle => 'Qada completion estimate';

  @override
  String get whatsNewKazaEstDesc =>
      'See your estimated completion time based on your daily qada pace.';

  @override
  String get whatsNewOfflineHadithTitle => 'Offline hadiths & religious days';

  @override
  String get whatsNewOfflineHadithDesc =>
      'Expanded offline hadith collection and direct navigation from religious day notifications.';

  @override
  String get prayerSilenceTitle => 'Prayer silence (auto DND)';

  @override
  String get prayerSilenceSub =>
      'Automatically silences your phone during prayer times and restores it afterward.';

  @override
  String prayerSilenceActiveSub(int minutes) {
    return 'On · $minutes min (tap to edit)';
  }

  @override
  String get prayerSilencePermissionNeeded =>
      'Do Not Disturb access needed · Tap to grant';

  @override
  String get prayerSilencePermissionBanner =>
      'This permission is only used to silence your phone during prayer times and restore it afterward. Find Vaktinde in the list and allow access.';

  @override
  String get prayerSilenceGrantAccess => 'Grant Do Not Disturb access';

  @override
  String get prayerSilenceDuration => 'Silence duration';

  @override
  String prayerSilenceMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get prayerSilencePrayers => 'Prayers';

  @override
  String get prayerSilenceFridayTitle => 'Jumu\'ah prayer window';

  @override
  String get prayerSilenceFridaySub =>
      'Starts 15 min before Dhuhr on Fridays and ends 45 min after.';

  @override
  String get prayerSilenceNote =>
      'Leaves your phone untouched if already in Do Not Disturb. Starts 1 min after audible adhan so it isn\'t cut off.';

  @override
  String get timesFollowCityClock =>
      'Prayer times are shown in the selected city\'s local time.';

  @override
  String cityLocalTime(String time) {
    return 'City time: $time';
  }

  @override
  String get navTools => 'Tools';

  @override
  String a11yHours(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count hours',
      one: '1 hour',
    );
    return '$_temp0';
  }

  @override
  String a11yMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String a11yHoursMinutes(String hours, String minutes) {
    return '$hours $minutes';
  }

  @override
  String a11yTimeUntil(String vakit, String duration) {
    return '$duration left until $vakit';
  }

  @override
  String get a11yPrayerPassed => 'passed';

  @override
  String a11yTrackerCell(String day, String prayer, String state) {
    return '$day, $prayer: $state';
  }

  @override
  String get a11yNotPrayed => 'Not prayed';

  @override
  String get a11yNotDue => 'Not yet time';

  @override
  String get a11yExcusedDay => 'Excused day';

  @override
  String a11yQiblaTurnRight(int deg) {
    String _temp0 = intl.Intl.pluralLogic(
      deg,
      locale: localeName,
      other: 'Turn $deg degrees to the right to face the qibla',
      one: 'Turn 1 degree to the right to face the qibla',
    );
    return '$_temp0';
  }

  @override
  String a11yQiblaTurnLeft(int deg) {
    String _temp0 = intl.Intl.pluralLogic(
      deg,
      locale: localeName,
      other: 'Turn $deg degrees to the left to face the qibla',
      one: 'Turn 1 degree to the left to face the qibla',
    );
    return '$_temp0';
  }

  @override
  String get a11yQiblaAligned => 'You are facing the qibla';

  @override
  String get a11yDecrease => 'Decrease';

  @override
  String get a11yIncrease => 'Increase';

  @override
  String a11yPlaySound(String sound) {
    return 'Play $sound';
  }

  @override
  String get a11yStopSound => 'Stop';

  @override
  String get hadithNotFound => 'Hadith text not found.';

  @override
  String get timesLoadError =>
      'Prayer times could not be loaded. Please try again.';

  @override
  String get sunriseNotPrayer => 'Sunrise, not a prayer time';

  @override
  String get currentPrayer => 'Current prayer';

  @override
  String get textCopied => 'Text copied';

  @override
  String get updateDownloaded => 'A new version has been downloaded.';

  @override
  String get restartAction => 'Restart';

  @override
  String get qiblaTurnRight => 'Turn right';

  @override
  String get qiblaTurnSlightRight => 'Turn slightly right';

  @override
  String get qiblaTurnLeft => 'Turn left';

  @override
  String get qiblaTurnSlightLeft => 'Turn slightly left';

  @override
  String phoneHeading(String deg) {
    return 'Phone heading: $deg°';
  }

  @override
  String get usingSavedLocation => 'Using your saved location.';

  @override
  String exampleHint(int n) {
    return 'E.g. $n';
  }

  @override
  String get noCustomDhikr => 'You haven\'t added a custom dhikr yet.';

  @override
  String get messagesShuffled => 'Messages shuffled';

  @override
  String get shareAsImage => 'Share as image';

  @override
  String get shareAsText => 'Share text';

  @override
  String get shareCardFooter => 'Vaktinde on Google Play';

  @override
  String get fridayGreeting => 'Jumu\'ah Mubarak';

  @override
  String get sendGreeting => 'Send greetings';

  @override
  String get greetingsTitle => 'Greeting messages';

  @override
  String get shuffle => 'Shuffle';

  @override
  String get copy => 'Copy';

  @override
  String get messageCopied => 'Message copied';

  @override
  String versionLabel(String v) {
    return 'Version $v';
  }

  @override
  String get supportMailSubject => 'Vaktinde - Support';

  @override
  String get madeBy => 'Made with ❤️ by mmdigital';

  @override
  String get permissionPrimingTitle => 'Never miss a prayer time';

  @override
  String get permissionPrimingBody =>
      'We need notification permission for adhan alerts and location permission to calculate prayer times where you are.';

  @override
  String get continueAction => 'Continue';

  @override
  String get nextPrayer => 'Next Prayer';

  @override
  String get hadithTitle => 'Hadith of the Day';

  @override
  String get share => 'Share';

  @override
  String get close => 'Close';

  @override
  String get loading => 'Calculating Times...';

  @override
  String get retry => 'Retry';

  @override
  String get noData => 'No data.';

  @override
  String get imsak => 'Imsak';

  @override
  String get gunes => 'Sunrise';

  @override
  String get ogle => 'Dhuhr';

  @override
  String get ikindi => 'Asr';

  @override
  String get aksam => 'Maghrib';

  @override
  String get yatsi => 'Isha';

  @override
  String get exactAlarm => 'Alert at Prayer Time';

  @override
  String get reminderTitleAt => 'Prayer Time Reminder';

  @override
  String notifBodyUpcomingAt(String vakit, String time) {
    return '$vakit time: $time';
  }

  @override
  String get endReminderTitleAt => 'End of Prayer Time';

  @override
  String endReminderNotifBodyAt(String vakit, String time) {
    return 'End of $vakit time: $time';
  }

  @override
  String ramadanImsakBodyAt(String time) {
    return 'Suhoor time ended at $time. Have a blessed fast!';
  }

  @override
  String get alarmHealthExactOff =>
      'Alarm permission is off: the adhan and reminders can be up to about an hour late (including imsak and suhoor).';

  @override
  String get healthTitle => 'Notification Check';

  @override
  String get healthSub =>
      'If the adhan doesn\'t play, check your settings step by step';

  @override
  String get healthSectionStatus => 'Status';

  @override
  String get healthEzansTitle => 'Adhan alarms';

  @override
  String healthEzansOn(String names) {
    return 'On: $names';
  }

  @override
  String get healthEzansNone => 'The adhan isn\'t turned on for any prayer.';

  @override
  String get healthNextTitle => 'Next adhan';

  @override
  String get healthNextNone => 'No scheduled adhan found.';

  @override
  String get healthReschedule => 'Reschedule';

  @override
  String get healthNotificationsTitle => 'Notifications';

  @override
  String get healthNotificationsOk => 'On.';

  @override
  String get healthOpenSettings => 'Open settings';

  @override
  String get healthExactTitle => 'Alarms & reminders';

  @override
  String get healthExactOk => 'Allowed: the adhan plays right on time.';

  @override
  String get healthVolumeTitle => 'Sound';

  @override
  String get healthVolumeOk => 'Notification sound is on.';

  @override
  String get healthVolumeAlarmOk => 'Alarm sound is on.';

  @override
  String get healthVolumeSilent =>
      'Your phone is on silent or vibrate: you won\'t hear the adhan.';

  @override
  String get healthVolumeNotificationMuted =>
      'Notification sound is off: you won\'t hear the adhan.';

  @override
  String get healthVolumeAlarmMuted =>
      'Alarm sound is off: you won\'t hear the adhan.';

  @override
  String healthAlarmStreamTip(String setting) {
    return 'With “$setting” on, the adhan plays at alarm volume.';
  }

  @override
  String get healthDndTitle => 'Do Not Disturb';

  @override
  String get healthDndOff => 'Off.';

  @override
  String get healthDndOn => 'On: you may not hear the adhan.';

  @override
  String healthDndAlarm(String setting) {
    return 'On, but thanks to “$setting”, the adhan plays at alarm volume.';
  }

  @override
  String get healthBatteryTitle => 'Battery usage';

  @override
  String get healthBatteryOk => 'Battery optimization is off for Vaktinde.';

  @override
  String get healthBatteryOptimized =>
      'Battery optimization is on: your phone may stop Vaktinde in the background. In the app settings, open Battery and choose “Unrestricted” (on some phones “No restrictions”).';

  @override
  String get healthBackgroundTitle => 'Background activity';

  @override
  String healthBackgroundToday(String time) {
    return 'Last run: today at $time';
  }

  @override
  String healthBackgroundYesterday(String time) {
    return 'Last run: yesterday at $time';
  }

  @override
  String get healthBackgroundStale =>
      'Vaktinde hasn\'t run in the background in the last 48 hours: your phone may be stopping it.';

  @override
  String get healthWidgetTitle => 'Widgets and persistent notification';

  @override
  String healthWidgetLate(int minutes) {
    return 'In the last 7 days the countdown was updated $minutes min late at prayer time: your phone is holding Vaktinde back in the background. Set battery to “Unrestricted” and follow the steps below.';
  }

  @override
  String get healthShowSteps => 'Show steps';

  @override
  String healthGuideTitle(String brand) {
    return 'Settings for $brand';
  }

  @override
  String get healthGuideTitleGeneric => 'Settings for your phone';

  @override
  String get healthGuideStale =>
      'Background activity seems to have stopped. To keep the adhan on time, change these settings:';

  @override
  String get healthGuideMore => 'Detailed guides for your phone model';

  @override
  String get healthTestTitle => 'Test adhan';

  @override
  String get healthTestInfo =>
      'You\'ll get a test notification in 1 minute, with the same sound and settings as the real adhan.';

  @override
  String get healthTestButton => 'Test adhan in 1 min';

  @override
  String get healthTestScheduled =>
      'The test adhan will play in 1 minute. You can close the app.';

  @override
  String get healthTestNotifBody =>
      'If you see this notification, adhan notifications are working.';

  @override
  String get testEzanOfferTitle => 'Does the adhan play on your phone?';

  @override
  String get notNow => 'Not now';

  @override
  String get tipVendorGuide =>
      'This phone needs a few settings so the adhan isn\'t delayed.';

  @override
  String get tipVendorGuideAction => 'Show settings';

  @override
  String get weeklySummaryTitle => 'Weekly prayer summary';

  @override
  String get weeklySummarySub =>
      'On Mondays, last week\'s summary if you use the prayer tracker';

  @override
  String weeklySummaryBody(int done, int total) {
    return 'Last week you prayed $done of $total prayers.';
  }

  @override
  String weeklySummaryFull(int total) {
    return 'Last week you prayed all $total prayers. May Allah accept them.';
  }

  @override
  String get healthStepXiaomiAutostart =>
      'In the app settings, turn on “Autostart”.';

  @override
  String get healthStepXiaomiBattery =>
      'On the same screen, under Battery saver (or Battery), choose “No restrictions”.';

  @override
  String get healthStepHuaweiLaunch =>
      'Open “App launch” in Settings (under Battery or Apps). Turn off automatic management for Vaktinde and leave all options on in the window that appears.';

  @override
  String get healthStepOppoBackground =>
      'In the app settings, under Battery usage, allow background activity and auto launch.';

  @override
  String get healthStepVivoBackground =>
      'In Settings > Battery, allow high background power consumption for Vaktinde.';

  @override
  String healthStepAutostartIn(String app) {
    return 'Turn on autostart for Vaktinde in Settings or in the $app app.';
  }

  @override
  String get healthStepAppBattery =>
      'In the app settings, under Battery, choose “Unrestricted”.';

  @override
  String get healthStepSamsungSleeping =>
      'In Settings > Battery > Background usage limits, add Vaktinde to “Never sleeping apps”.';

  @override
  String get healthStepLockRecents =>
      'Lock Vaktinde on the recent apps screen (if your phone has this option).';

  @override
  String get healthDetails => 'Details';

  @override
  String get alarmHealthExactAction => 'Allow';

  @override
  String get alarmHealthNotificationsOff =>
      'Notifications are off, the adhan won\'t play.';

  @override
  String get alarmHealthNotificationsAction => 'Turn on';

  @override
  String get ezanAlarmStreamTitle => 'Play in silent mode too';

  @override
  String get ezanAlarmStreamSub =>
      'The adhan plays at alarm volume even when the phone is on silent.';

  @override
  String channelAlarmSound(String soundName) {
    return 'Sound: $soundName (plays on silent)';
  }

  @override
  String get exactAlarmSub => 'Sends a notification.';

  @override
  String get silentNotif => 'Text Notification Only';

  @override
  String get silentNotifSub => 'No Adhan/Sound, only visual alert.';

  @override
  String warningAlarm(String minute) {
    return 'Reminder $minute Minutes Before';
  }

  @override
  String get warningAlarmSub => 'Short notification sound.';

  @override
  String get settings => 'Settings';

  @override
  String get changeLanguage => 'Change Language';

  @override
  String get waitingLocation => 'Waiting for Location...';

  @override
  String get noInternet => 'No internet connection and no saved data found.';

  @override
  String get gpsOff => 'GPS is off. Please enable location.';

  @override
  String get permissionDenied => 'Location permission denied.';

  @override
  String get locationError => 'Could not get location.';

  @override
  String get internetNeeded => 'Internet connection is required.';

  @override
  String get soundEzan => 'Adhan';

  @override
  String get soundBeep => 'Short Beep';

  @override
  String get notifTitleTime => 'Prayer Time';

  @override
  String notifBodyTime(String vakit) {
    return 'It is time for $vakit.';
  }

  @override
  String get notifTitleUpcoming => 'Prayer Time Approaching';

  @override
  String notifBodyUpcoming(String vakit, int minute) {
    return '$minute minutes left until $vakit.';
  }

  @override
  String get navPrayer => 'Home';

  @override
  String get navQibla => 'Qibla';

  @override
  String get menuTitle => 'Settings';

  @override
  String get aboutAds => 'About Ads';

  @override
  String get adInfoTitle => 'Why does Vaktinde show ads?';

  @override
  String get adInfoBody =>
      'To offer Vaktinde free of charge and with no sign-up required, we show a limited number of ads in the app. Ad revenue helps us cover the costs of developing and maintaining the app.\n\nNo full-screen ads are shown when you open the Quran, Qibla, Dhikr Counter, Duas or Prayer Guide, and we keep ads infrequent on other screens as well.\n\nThank you for your understanding.';

  @override
  String get adInfoGotIt => 'Got it';

  @override
  String get sectionLocation => 'LOCATION & TIMES';

  @override
  String get changeLocation => 'Change Location';

  @override
  String get citySelect => 'Select City';

  @override
  String get save => 'Save';

  @override
  String get cancel => 'Cancel';

  @override
  String get timeAdjustTitle => 'Prayer Time Adjustment';

  @override
  String get tapToCount => 'Tap to count';

  @override
  String get timeAdjustSub => 'Fine-tune times by the minute';

  @override
  String get timeAdjustInfo =>
      'Times are calculated for your location using the Diyanet method. If they differ slightly from your local mosque, you can move each time forward or back by minutes. The adjustment applies to the home screen, widgets and prayer notifications.';

  @override
  String get timeAdjustReset => 'Reset';

  @override
  String timeAdjustMinutes(String value) {
    return '$value min';
  }

  @override
  String get timeAdjustSaved => 'Prayer times updated';

  @override
  String get trackerTitle => 'Prayer Tracker';

  @override
  String get trackerExcusedTitle => 'Excused days (menstruation)';

  @override
  String get trackerExcusedInfo =>
      'Prayers missed during menstruation or postpartum bleeding don\'t need to be made up. Days marked as excused don\'t break your streak and are left out of the rate and of the prayers added to qada. Ramadan fasts missed on these days must still be made up. Marking today starts an excused period: the following days are marked automatically (up to 10 days); remove today\'s mark when it ends. To mark a past day or remove the mark, press and hold the day\'s name.';

  @override
  String get trackerExcusedToday => 'Mark today as excused';

  @override
  String get trackerExcusedMark => 'Mark as excused';

  @override
  String get trackerExcusedUnmark => 'Remove excused mark';

  @override
  String get trackerExcusedMarked => 'Marked as excused.';

  @override
  String get notifStopAction => 'Stop';

  @override
  String get trackerExcusedPeriodStarted =>
      'Excused period started; the following days are marked automatically (up to 10 days). When it ends, press and hold Today again.';

  @override
  String get trackerExcusedPeriodEnded => 'Excused period ended.';

  @override
  String get excusedSilentEzanTitle => 'Silent Adhan on Excused Days';

  @override
  String get excusedSilentEzanSub =>
      'On excused days, prayer time notifications arrive silently and reminders are skipped.';

  @override
  String get trackerExcusedUnmarked => 'Excused mark removed.';

  @override
  String get trackerExcusedCellSnack =>
      'This day is marked as excused, so its prayers aren\'t counted. To remove the mark, press and hold the day\'s name.';

  @override
  String trackerExcusedKazaConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count prayers of this day that were added to qada will be subtracted from your qada counters.',
      one:
          '1 prayer of this day that was added to qada will be subtracted from your qada counters.',
    );
    return '$_temp0';
  }

  @override
  String get trackerLegendExcused => 'Excused (press and hold the day)';

  @override
  String get fastLegendExcused => 'Excused (to be made up)';

  @override
  String get trackerToday => 'Today';

  @override
  String get trackerYesterday => 'Yesterday';

  @override
  String get trackerPrayedAction => 'Prayed';

  @override
  String get trackerLast7Days => 'Last 7 Days';

  @override
  String get trackerCompletion => '30-day rate';

  @override
  String get trackerStreak => 'Streak';

  @override
  String trackerStreakDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get trackerNotYet => 'This prayer time has not started yet.';

  @override
  String get trackerKazaButton => 'Add missed prayers to qada';

  @override
  String get trackerKazaInfo =>
      'Unmarked prayers from the last 30 days (since you started tracking) are added to your qada counters. Each prayer is added only once. If you have performed a prayer that was added to qada, tap it: it will be marked as prayed and subtracted from your qada count.';

  @override
  String trackerKazaConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count unmarked prayers will be added to your qada counters. Continue?',
      one: '1 unmarked prayer will be added to your qada counters. Continue?',
    );
    return '$_temp0';
  }

  @override
  String get trackerKazaAdd => 'Add';

  @override
  String trackerKazaDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count prayers added to qada.',
      one: '1 prayer added to qada.',
    );
    return '$_temp0';
  }

  @override
  String get trackerKazaNone => 'No prayers to add to qada.';

  @override
  String get trackerKazaRemoveTitle => 'Remove from qada?';

  @override
  String trackerKazaRemoveConfirm(String name, int from, int to) {
    return 'This prayer will be marked as prayed and your $name qada count will change from $from to $to.';
  }

  @override
  String get addWidgetTitle => 'Add Home Screen Widget';

  @override
  String get addWidgetSub => 'See prayer times without opening the app';

  @override
  String get addWidgetHint =>
      'Pick one; your home screen will ask you to confirm.';

  @override
  String get widgetRingName => 'Prayer Ring';

  @override
  String get widgetRingDesc =>
      'Square: time left until the next prayer; the ring shows the time passed since the previous one';

  @override
  String get widgetTrackerName => 'Prayer Tracker';

  @override
  String get widgetTrackerDesc =>
      'Wide strip: today\'s five prayers; tap one to mark it as prayed';

  @override
  String get widgetLargeName => 'Today\'s Prayer Times';

  @override
  String get widgetLargeDesc =>
      'Large: location, Hijri date, today\'s prayer times and time left';

  @override
  String get widgetWideName => 'Next Prayer';

  @override
  String get widgetWideDesc =>
      'Wide strip: location, Hijri date and time left until the next prayer';

  @override
  String get widgetSmallName => 'Prayer Countdown';

  @override
  String get widgetSmallDesc => 'Small square: time left until the next prayer';

  @override
  String get trackerLegendPrayed => 'Prayed';

  @override
  String get trackerLegendKaza => 'Added to qada';

  @override
  String kerahatActive(String range) {
    return 'Makruh time now: $range';
  }

  @override
  String kerahatUpcoming(String range) {
    return 'Makruh time soon: $range';
  }

  @override
  String get endReminderTitle => 'Remind Before Prayer Time Ends';

  @override
  String get dailyContentNotifTitle => 'Daily Ayah & Hadith Notifications';

  @override
  String get persistentNotifTitle => 'Persistent Notification';

  @override
  String get persistentNotifSub =>
      'Shows the time left until the next prayer and today\'s prayer times in the notification bar.';

  @override
  String get dailyContentNotifSub =>
      'Sends an ayah every morning and a hadith every evening.';

  @override
  String get religiousDaysNotifTitle =>
      'Religious Day & Holy Night Notifications';

  @override
  String get religiousDaysNotifSub =>
      'Sends a morning reminder for holy nights, Eids and other religious days.';

  @override
  String get fridayNotifTitle => 'Friday Notification';

  @override
  String get fridayNotifSub =>
      'Reminds you on Friday mornings to read Surah Al-Kahf and send Friday messages.';

  @override
  String get fridayNotifBody =>
      'Don\'t forget to read Surah Al-Kahf and send a Friday message to your loved ones.';

  @override
  String get fridayKehfAction => 'Surah Al-Kahf';

  @override
  String get religiousDaysChannel => 'Religious Days & Holy Nights';

  @override
  String get ucAylarBaslangici => 'Start of the Three Holy Months';

  @override
  String get ramazanArefesi => 'Last Day of Ramadan';

  @override
  String get kurbanArefesi => 'Day of Arafah';

  @override
  String get ucAylarNotifBody =>
      'The three holy months of Rajab, Sha\'ban and Ramadan begin today. May they bring you many blessings.';

  @override
  String get ucAylarRegaipTitle => 'Three Holy Months & Laylat al-Raghaib';

  @override
  String get ucAylarRegaipNotifBody =>
      'The three holy months begin today, and tonight is Laylat al-Raghaib. Wishing you a blessed night and blessed months ahead.';

  @override
  String get regaipKandiliNotifBody =>
      'Tonight is Laylat al-Raghaib. Have a blessed night!';

  @override
  String get miracKandiliNotifBody =>
      'Tonight is the Night of Isra and Mi\'raj. Have a blessed night!';

  @override
  String get beratKandiliNotifBody =>
      'Tonight is the Night of Mid-Sha\'ban (Bara\'at). Have a blessed night!';

  @override
  String get mevlidKandiliNotifBody =>
      'Tonight is Mawlid al-Nabi. Have a blessed night!';

  @override
  String get kadirGecesiNotifBody =>
      'Tonight is Laylat al-Qadr. Have a blessed night!';

  @override
  String get ramazanBaslangiciNotifBody =>
      'Ramadan begins tomorrow: the first tarawih and suhoor are tonight. Have a blessed Ramadan!';

  @override
  String get ramazanArefesiNotifBody =>
      'Eid al-Fitr is tomorrow. Wishing you a blessed Eid in advance!';

  @override
  String get ramazanBayramiNotifBody =>
      'Eid Mubarak! May Allah accept from us and from you.';

  @override
  String get kurbanArefesiNotifBody =>
      'Eid al-Adha is tomorrow. Wishing you a blessed Eid in advance!';

  @override
  String get kurbanBayramiNotifBody =>
      'Eid Mubarak! May Allah accept your sacrifices and good deeds.';

  @override
  String get hicriYilbasiNotifBody =>
      'Today is the Islamic New Year. May it bring you goodness and blessings.';

  @override
  String get asureGunuNotifBody =>
      'Today is the Day of Ashura. May it bring you goodness and blessings.';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get endReminderSub =>
      'Notifies you before a prayer\'s time ends if it isn\'t marked as prayed.';

  @override
  String get endReminderNotifTitle => 'Prayer Time Ending';

  @override
  String endReminderNotifBody(String vakit, int minute) {
    return '$minute minutes left until $vakit time ends.';
  }

  @override
  String get endReminderChannel => 'Prayer End Reminders';

  @override
  String get ramadanIftarTitle => 'Iftar Time';

  @override
  String ramadanIftarBody(String vakit) {
    return '$vakit time has begun. Have a blessed iftar!';
  }

  @override
  String get ramadanImsakTitle => 'Imsak Time';

  @override
  String get ramadanImsakBody => 'Suhoor time has ended. Have a blessed fast!';

  @override
  String get sectionSupport => 'SUPPORT';

  @override
  String get shareApp => 'Share with a Friend';

  @override
  String get rateApp => 'Rate Us';

  @override
  String get contactUs => 'Contact Us & Report a Bug';

  @override
  String shareText(String link) {
    return 'I found a great Prayer Time app! Download it here: $link';
  }

  @override
  String get okUnderstood => 'OK, I Understand';

  @override
  String get religiousDaysTitle => 'Religious Days';

  @override
  String get noDataFound => 'No data found.';

  @override
  String noDataForYear(int year) {
    return 'No data found for the year $year.';
  }

  @override
  String religiousDaysListTitle(int year) {
    return 'Religious Days in $year';
  }

  @override
  String get missedPrayersTitle => 'Missed Prayers Tracker';

  @override
  String get kazaCalcTitle => 'Qada calculator';

  @override
  String get kazaCalcSubtitle =>
      'Estimate your qada from the time you didn\'t pray';

  @override
  String get kazaCalcPeriod => 'Time without praying';

  @override
  String get kazaCalcYears => 'Years';

  @override
  String get kazaCalcMonths => 'Months';

  @override
  String get kazaCalcOptional => 'Optional';

  @override
  String get kazaCalcExcused => 'Average menstruation days per month';

  @override
  String get kazaCalcRamadans => 'Ramadans not fasted';

  @override
  String get kazaCalcFastDays => 'Missed fasting (days)';

  @override
  String get kazaCalcAddRamadan => '+1 Ramadan (+30 days)';

  @override
  String get kazaCalcOptionalInfo =>
      'Prayers missed during menstruation don\'t need to be made up, so the days you enter are subtracted from the prayers. They are not subtracted from fasting: fasts missed during menstruation must be made up too. You can enter missed fasts day by day or add +30 days for a full Ramadan.';

  @override
  String get kazaCalcResult => 'Estimated qada';

  @override
  String get kazaCalcEachPrayer => 'Each prayer and witr';

  @override
  String get kazaCalcNote =>
      'This is an estimate (a year counts as 365 days, a month as 30). For a definitive answer, consult an imam or religious scholar.';

  @override
  String get kazaCalcAdd => 'Add to qada counters';

  @override
  String get kazaCalcConfirmTitle => 'Add to qada counters?';

  @override
  String kazaCalcConfirm(int prayers, int fasts) {
    return 'Each prayer and witr: +$prayers\nFasting: +$fasts\n\nThese are added to your current counts; nothing is overwritten.';
  }

  @override
  String get kazaCalcAdded => 'Estimate added to your qada counters.';

  @override
  String kazaDurationYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count years',
      one: '1 year',
    );
    return '$_temp0';
  }

  @override
  String kazaDurationMonths(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count months',
      one: '1 month',
    );
    return '$_temp0';
  }

  @override
  String kazaDurationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String kazaCompletionEstimate(String duration) {
    return 'If you make up 1 day of prayers per day, your missed prayers will take about $duration.';
  }

  @override
  String get missedPrayersInfo =>
      'Note your missed prayers here and subtract them as you make them up.\n(Tap a number to enter it manually)';

  @override
  String editMissedTitle(String title) {
    return 'Edit Missed $title';
  }

  @override
  String get missedCountLabel => 'Missed Count';

  @override
  String get missedCountHint => 'E.g. 150';

  @override
  String get sabah => 'Fajr';

  @override
  String get vitir => 'Witr';

  @override
  String get oruc => 'Fasting';

  @override
  String timeLeftFor(String vakit) {
    return 'Time Left for $vakit';
  }

  @override
  String get tomorrow => '(Tomorrow)';

  @override
  String get fridayMessagesTitle => 'Friday Messages';

  @override
  String get esmaulHusnaTitle => 'Names of Allah';

  @override
  String get zakatTitle => 'Zakat Calculator';

  @override
  String get fitreTitle => 'Fitra & Fidya';

  @override
  String get toolFitreDesc => 'Fitra and fidya amounts';

  @override
  String get trackerTabTrack => 'Tracking';

  @override
  String get trackerTabKaza => 'Qada';

  @override
  String get trackerBadgesTitle => 'Goals';

  @override
  String trackerBadgeEarned(String date) {
    return 'Earned · $date';
  }

  @override
  String trackerBadgeSnack(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Congratulations! You reached your $count-day streak goal.',
    );
    return '$_temp0';
  }

  @override
  String get fitreInfo =>
      'The amount per person is the minimum fitra (sadaqat al-fitr) set by Diyanet, Turkey\'s religious authority; fitra can be given in cash or as food. Fidya is paid by those who cannot fast because of old age or an illness with no hope of recovery: one fitra for each day. If you live outside Turkey, you can enter the amount set where you live.';

  @override
  String get fitreAmountLabel => 'Amount per person';

  @override
  String fitreSource(String source, String year) {
    return 'Source: $source, $year';
  }

  @override
  String get fitreResetAmount => 'Reset to default amount';

  @override
  String get fitreSectionTitle => 'Fitra';

  @override
  String get fitrePeopleLabel => 'Number of people';

  @override
  String get fidyeSectionTitle => 'Fidya';

  @override
  String get fidyeDaysLabel => 'Number of days';

  @override
  String get fitreTotal => 'Total';

  @override
  String get fastTitle => 'Ramadan Fasting';

  @override
  String fastCount(int done, int total) {
    return '$done/$total days';
  }

  @override
  String get fastInfo =>
      'Tap the days you fasted. Missed days are added to your qada fasting counter once; if you did fast a day that was added to qada, tap it and it will be subtracted from the counter.';

  @override
  String get fastLegendFasted => 'Fasted';

  @override
  String get fastLegendKaza => 'Added to qada';

  @override
  String get fastKazaButton => 'Add missed fasts to qada';

  @override
  String fastKazaConfirm(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count unmarked days will be added to your qada fasting counter. Continue?',
      one:
          '1 unmarked day will be added to your qada fasting counter. Continue?',
    );
    return '$_temp0';
  }

  @override
  String fastKazaDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days added to qada.',
      one: '1 day added to qada.',
    );
    return '$_temp0';
  }

  @override
  String get fastKazaNone => 'No days to add to qada.';

  @override
  String get fastKazaRemoveTitle => 'Remove from qada?';

  @override
  String fastKazaRemoveConfirm(int from, int to) {
    return 'This day will be marked as fasted and your qada fasting count will change from $from to $to.';
  }

  @override
  String get fastFastedAction => 'I fasted';

  @override
  String get zakatCalculatorTitle => 'Smart Zakat Calculator';

  @override
  String get liveRatesLoading => 'Fetching current exchange rates...';

  @override
  String get liveRatesInfo =>
      'You can manually edit the automatically fetched rates if you wish.';

  @override
  String get goldType => 'Gold Type';

  @override
  String get goldAmount => 'Quantity / Grams';

  @override
  String get goldUnitPrice => 'Unit Price';

  @override
  String get currencyType => 'Currency Type';

  @override
  String get currencyAmount => 'Amount';

  @override
  String get currencyRate => 'Current Rate';

  @override
  String get calculateButton => 'CALCULATE';

  @override
  String get zakatResultTitle => 'Zakat Due';

  @override
  String get netAssets => 'Net Assets:';

  @override
  String get qiblaTitle => 'Qibla Compass';

  @override
  String get locationServiceOff =>
      'Location service is off. Please enable location.';

  @override
  String get locationPermissionDenied => 'Location permission denied.';

  @override
  String get noCompass => 'No compass on this device.';

  @override
  String get qiblaFound => 'YOU FOUND THE QIBLA!';

  @override
  String qiblaAngle(String angle) {
    return 'Qibla Angle: $angle°';
  }

  @override
  String get keepAwayMetal => 'Keep away from metal objects.';

  @override
  String get goldGram => 'Gram Gold (24 Carat)';

  @override
  String get goldQuarter => 'Quarter Gold';

  @override
  String get goldFull => 'Full Gold';

  @override
  String get typeOther => 'Other (Manual)';

  @override
  String get usd => 'US Dollar (USD)';

  @override
  String get eur => 'Euro (EUR)';

  @override
  String get gbp => 'British Pound (GBP)';

  @override
  String get sectionAppearance => 'APPEARANCE & LANGUAGE';

  @override
  String get appearanceSettings => 'Appearance Settings';

  @override
  String get appearanceSub => 'Theme, background and text size';

  @override
  String get textSizeTitle => 'Text Size';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get whatsNewTextSizeDesc => 'Make text larger right inside the app.';

  @override
  String get sectionNotifications => 'NOTIFICATIONS';

  @override
  String get notificationSettingsTitle => 'Notification Settings';

  @override
  String get notificationSettingsSub =>
      'Reminders, daily ayah, holy nights, Friday, persistent notification';

  @override
  String get ezanAlarmsTitle => 'Adhan Alarms';

  @override
  String get ezanAlarmsSub => 'Adhan sound and early reminder for each prayer';

  @override
  String get privacyAdsTitle => 'Privacy & Ads';

  @override
  String get privacyAdsSub => 'Privacy policy and information about ads';

  @override
  String get privacyAdsConsentSub => 'Ad privacy settings and privacy policy';

  @override
  String get themeMode => 'Theme Mode';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get bgImage => 'Background Image';

  @override
  String get bgDefault => 'Default';

  @override
  String get bgPlain => 'Plain';

  @override
  String get bgMosque => 'Mosque';

  @override
  String get bgKaaba => 'Kaaba';

  @override
  String get zakatEligible => 'Zakat is Required';

  @override
  String get zakatNotEligible => 'Zakat is Not Required';

  @override
  String get nisabLimit => 'Nisab Threshold (80.18 g Gold)';

  @override
  String get belowNisabMessage =>
      'Since your net assets are below the nisab threshold (the minimum wealth on which zakat is due), zakat is not obligatory.';

  @override
  String get searchLocationTitle => 'Search Location (Worldwide)';

  @override
  String get searchLocationHint => 'City or country (e.g. Paris)';

  @override
  String get searchInitial => 'Type the place you want to search...';

  @override
  String get searchNotFound => 'Location not found.';

  @override
  String get searchError => 'No results found. Please try again.';

  @override
  String locationSelected(String city) {
    return '$city selected';
  }

  @override
  String channelSoundPrefix(String soundName) {
    return 'Sound: $soundName';
  }

  @override
  String get channelSilentPrayers => 'Silent Adhan Notifications';

  @override
  String get tickerEzan => 'Prayer Time';

  @override
  String get fetchingLocation => 'Fetching location...';

  @override
  String get directionNorth => 'N';

  @override
  String get directionSouth => 'S';

  @override
  String get directionEast => 'E';

  @override
  String get directionWest => 'W';

  @override
  String get zakatDescription =>
      'Calculate your zakat in detail based on the fatwas of Diyanet (Turkey\'s Presidency of Religious Affairs) and current market rates.';

  @override
  String get cashAndCurrencyTitle => 'Cash and Currency Assets';

  @override
  String get goldAndSilverTitle => 'Gold and Silver';

  @override
  String get silverGram => 'Silver (Grams)';

  @override
  String get unitPrice => 'Unit Price';

  @override
  String get commercialGoodsTitle => 'Commercial Goods';

  @override
  String get commercialEvalCurrency => 'Valuation Currency';

  @override
  String get commercialGoodsValue => 'Goods Value';

  @override
  String get exchangeRateValue => 'Exchange Rate';

  @override
  String get receivablesTitle => 'Receivables (Collectable)';

  @override
  String get receivableType => 'Type (Cash, Currency, Gold)';

  @override
  String get amountOrCount => 'Amount / Quantity';

  @override
  String get otherAssetsTitle => 'Other Assets';

  @override
  String get assetType => 'Asset Type';

  @override
  String get currencyLabel => 'Currency';

  @override
  String get valueOrAmount => 'Value / Amount';

  @override
  String get agriProductsTitle => 'Agricultural Products (Ushr)';

  @override
  String get agriDiyanetNote =>
      'Since no nisab threshold applies to agricultural products, the amount you declare is added directly to your zakat total.';

  @override
  String get harvestedProductValue => 'Harvested Product Value';

  @override
  String get irrigationMethod => 'Irrigation Method';

  @override
  String get debtsTitle => 'Debts (To be deducted)';

  @override
  String get debtType => 'Debt Type (Cash, Currency, Gold)';

  @override
  String get zakatAgriIncluded => 'Included Agricultural Zakat (Ushr)';

  @override
  String get assetCheck => 'Cheque';

  @override
  String get assetBond => 'Promissory Note';

  @override
  String get assetSukuk => 'Sukuk';

  @override
  String get assetLeaseCert => 'Lease Certificate';

  @override
  String get assetStock => 'Stock';

  @override
  String get agriSoil => 'Agriculture (Soil)';

  @override
  String get agriSoilless => 'Agriculture (Soilless)';

  @override
  String get agriRateNoCost => 'No Cost (Rain/River) - 10%';

  @override
  String get agriRateCostly => 'With Cost (Pump/Transport) - 5%';

  @override
  String get toImsak => 'To Imsak';

  @override
  String get toGunes => 'To Sunrise';

  @override
  String get toOgle => 'To Dhuhr';

  @override
  String get toIkindi => 'To Asr';

  @override
  String get toAksam => 'To Maghrib';

  @override
  String get toYatsi => 'To Isha';

  @override
  String get lowAccuracyWarning =>
      'Compass calibration is weak. Please draw an \'8\' in the air with your phone.';

  @override
  String get qiblaDirection => 'Qibla Direction';

  @override
  String get zikirmatikTitle => 'Dhikr Counter';

  @override
  String get targetReached => 'Target Reached!';

  @override
  String get resetCounter => 'Reset';

  @override
  String targetCount(int target) {
    return 'Target: $target';
  }

  @override
  String get setTarget => 'Set Target';

  @override
  String get dhikrOther => 'Other (Custom Dhikr)';

  @override
  String get customDhikrHint => 'Type your dhikr';

  @override
  String get zikirSettings => 'Settings';

  @override
  String get vibration => 'Vibration';

  @override
  String get sound => 'Sound Effect';

  @override
  String get keepAwake => 'Keep Screen Awake';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeModern => 'Modern Button';

  @override
  String get themeClassic => 'Classic Tasbih';

  @override
  String get dhikrListTitle => 'Dhikr List';

  @override
  String get addCustomDhikr => 'Add New Custom Dhikr';

  @override
  String get customDhikrAdded => 'Dhikr added successfully.';

  @override
  String get customDhikrLimit => 'You can add up to 20 custom dhikrs!';

  @override
  String get deleteDhikr => 'Delete';

  @override
  String get dhikrInfo => 'Meaning and source';

  @override
  String get statisticsTitle => 'Statistics';

  @override
  String zikirTodayCount(int count) {
    return 'Today: $count';
  }

  @override
  String get monthly => 'Monthly';

  @override
  String get yearly => 'Yearly';

  @override
  String get totalDhikr => 'Total Dhikr Count';

  @override
  String get today => 'Today';

  @override
  String get statsEmpty => 'No dhikr data yet.';

  @override
  String get dhikrYaAllah => 'Ya Allah (SWT)';

  @override
  String get dhikrYaRahman => 'Ya Rahman (SWT)';

  @override
  String get dhikrYaRahim => 'Ya Rahim (SWT)';

  @override
  String get dhikrYaSafi => 'Ya Shafi (SWT)';

  @override
  String get dhikrYaRezzak => 'Ya Razzaq (SWT)';

  @override
  String get dhikrYaFettah => 'Ya Fattah (SWT)';

  @override
  String get mainDhikrs => 'Basic Dhikrs';

  @override
  String get esmaulHusnaTab => 'Names of Allah';

  @override
  String get qiblaCalibration =>
      'For the compass to work accurately, please draw an \'8\' in the air with your phone.';

  @override
  String get hicriYilbasi => 'Islamic New Year';

  @override
  String get asureGunu => 'Day of Ashura';

  @override
  String get mevlidKandili => 'Mawlid al-Nabi';

  @override
  String get miracKandili => 'Isra and Mi\'raj';

  @override
  String get beratKandili => 'Mid-Sha\'ban (Bara\'at)';

  @override
  String get ramazanBaslangici => 'Start of Ramadan';

  @override
  String get kadirGecesi => 'Laylat al-Qadr';

  @override
  String get ramazanBayrami => 'Eid al-Fitr';

  @override
  String get kurbanBayrami => 'Eid al-Adha';

  @override
  String get regaipKandili => 'Laylat al-Raghaib';

  @override
  String get tabTimes => 'Times';

  @override
  String get tabAlarms => 'Alarms';

  @override
  String get locationFoundNoName =>
      'Location found, but its name is unavailable.';

  @override
  String get dailyAyahTitle => 'Ayah of the Day';

  @override
  String get onboardingWelcome => 'Hoş Geldiniz / Welcome';

  @override
  String get onboardingSelectLanguage =>
      'Lütfen kullanmak istediğiniz dili seçin.\nPlease select your preferred language.';

  @override
  String get calibrationRequired => 'Calibration Required';

  @override
  String get qiblaAccuracyNote =>
      'The compass shows an approximate direction; metal, magnets and electronic devices can throw it off.';

  @override
  String get qiblaTipsTitle => 'For accurate results';

  @override
  String get qiblaTipFlat => 'Hold the phone flat, parallel to the ground.';

  @override
  String get qiblaTipCalibrate =>
      'Calibrate the compass by drawing an \'8\' in the air with your phone.';

  @override
  String get qiblaTipMagneticCase => 'Remove any magnetic phone case.';

  @override
  String get qiblaTipMetal =>
      'Stay away from metal objects and electronic devices.';

  @override
  String get qiblaTipMosque =>
      'If possible, compare with the Qibla direction of a mosque.';

  @override
  String qiblaAngleTrueNorth(String angle) {
    return 'Qibla angle: $angle° (from true north)';
  }

  @override
  String qiblaDeclination(String deg) {
    return 'Magnetic declination: $deg° (corrected automatically)';
  }

  @override
  String get qiblaInterferenceWarning =>
      'Magnetic interference detected: move the phone away from metal objects, magnetic cases and electronic devices.';

  @override
  String get gold22kGram => '22 Carat Gram Gold';

  @override
  String get goldAtaToptan => 'Ata Wholesale';

  @override
  String get goldAtaCumhuriyet => 'Ata Cumhuriyet';

  @override
  String get gold22kBracelet => '22 Carat Bracelet';

  @override
  String get gold18k => '18 Carat Gold';

  @override
  String get gold14k => '14 Carat Gold';

  @override
  String get goldHalf => 'Half Gold';

  @override
  String get goldGremse => 'Gremse Gold';

  @override
  String get goldAtaBesli => 'Ata Besli';

  @override
  String get goldResat => 'Resat Gold';

  @override
  String get goldHamit => 'Hamit Gold';

  @override
  String get currencyChf => 'Swiss Franc';

  @override
  String get currencyJpy => 'Japanese Yen';

  @override
  String get currencySar => 'Saudi Riyal';

  @override
  String get currencyAud => 'Australian Dollar';

  @override
  String get currencyCad => 'Canadian Dollar';

  @override
  String get currencyRub => 'Russian Ruble';

  @override
  String get currencyAzn => 'Azerbaijani Manat';

  @override
  String get currencyCny => 'Chinese Yuan';

  @override
  String get currencyRon => 'Romanian Leu';

  @override
  String get currencyAed => 'UAE Dirham';

  @override
  String get currencyBgn => 'Bulgarian Lev';

  @override
  String get currencyKwd => 'Kuwaiti Dinar';

  @override
  String get currencyTry => 'Turkish Lira';

  @override
  String get editCounterTitle => 'Edit Counter';

  @override
  String get resetCounterConfirm =>
      'Are you sure you want to reset the counter?';

  @override
  String get imsakiyeTitle => 'Prayer Timetable';

  @override
  String get widgetRamadanName => 'Ramadan Countdown';

  @override
  String get widgetRamadanDesc =>
      'Square: time left until iftar and until suhoor ends; outside Ramadan, the days until it begins';

  @override
  String widgetRamadanDay(String day) {
    return 'Ramadan · day $day';
  }

  @override
  String get widgetRamadanUntil => 'Days until Ramadan';

  @override
  String get toolsGroupPrayer => 'Prayer';

  @override
  String get toolsGroupInfo => 'Knowledge';

  @override
  String get toolsGroupCalc => 'Calculators';

  @override
  String get toolImsakiyeDesc => 'Monthly and Ramadan times';

  @override
  String get toolTrackerDesc => 'Your prayers and qada counters';

  @override
  String get toolReligiousDaysDesc => 'Holy nights and Eids';

  @override
  String get nearbyMosquesTitle => 'Nearby Mosques';

  @override
  String get toolNearbyMosquesDesc => 'Find the nearest mosques on the map';

  @override
  String get nearbyMosquesQuery => 'mosque';

  @override
  String get nearbyMosquesError => 'Could not open the map.';

  @override
  String get toolEsmaDesc => 'The 99 names and their meanings';

  @override
  String get duasTitle => 'Duas';

  @override
  String get duaSearchHint => 'Search duas';

  @override
  String get duaNoResults => 'No dua matches your search';

  @override
  String duaCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count duas',
      one: '1 dua',
    );
    return '$_temp0';
  }

  @override
  String get storiesTitle => 'Stories';

  @override
  String get toolStoriesDesc =>
      'Prophets, the Prophet\'s life, Companions and scholars';

  @override
  String get storiesNote =>
      'The summaries are based on the Holy Quran and on hadith, sira and biography sources. Consult a religious scholar for details on religious matters.';

  @override
  String storyCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count stories',
      one: '1 story',
    );
    return '$_temp0';
  }

  @override
  String get storyLesson => 'Lesson';

  @override
  String get prayerGuideTitle => 'Prayer Guide';

  @override
  String get toolPrayerGuideDesc => 'Wudu and how to pray, step by step';

  @override
  String get prayerGuideTabWudu => 'Wudu';

  @override
  String get prayerGuideTabFards => 'Obligations';

  @override
  String get prayerGuideTabRakats => 'Rak\'ahs';

  @override
  String get prayerGuideTabSteps => 'How to Pray';

  @override
  String prayerGuideTimes(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count times',
      one: 'once',
    );
    return '$_temp0';
  }

  @override
  String get toolDuasDesc => 'Tasbih, morning-evening and daily duas';

  @override
  String get duaTransliteration => 'Transliteration';

  @override
  String get duaMeaning => 'Meaning';

  @override
  String get tesbihatTitle => 'Tasbih After Prayer';

  @override
  String get tesbihatDesc => 'Ayat al-Kursi, 33 × 3 tasbih and dua';

  @override
  String tesbihatStep(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get tesbihatTapWhenRead => 'Tap after reciting';

  @override
  String get tesbihatRestart => 'Start Over';

  @override
  String ramadanShareTitle(int day) {
    return 'Ramadan · Day $day';
  }

  @override
  String ramadanShareIftarIn(String time) {
    return 'Iftar in $time';
  }

  @override
  String ramadanShareSahurIn(String time) {
    return 'Suhoor ends in $time';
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
  String get toolFridayDesc => 'Messages ready to share';

  @override
  String get quranTitle => 'Holy Quran';

  @override
  String get quranTabSurahs => 'Surahs';

  @override
  String get quranTabJuz => 'Juz';

  @override
  String get quranSearchHint => 'Search surah by name or number';

  @override
  String get quranNoResults => 'No surah matches your search';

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
    return 'Verses $from–$to';
  }

  @override
  String get quranBookmark => 'Bookmark';

  @override
  String get quranViewSettings => 'View';

  @override
  String get quranModePage => 'Page';

  @override
  String get quranModePageDesc =>
      'Continuous Arabic text, laid out like the Mushaf';

  @override
  String get quranModeAyah => 'Verse by verse';

  @override
  String get quranModeAyahDesc =>
      'Each verse on its own card, with its translation';

  @override
  String get quranModeTranslation => 'Translation';

  @override
  String get quranModeTranslationDesc =>
      'Translation only, for continuous reading';

  @override
  String get quranArabicSize => 'Arabic text';

  @override
  String get quranTranslationSize => 'Translation text';

  @override
  String get quranTranslationSmaller => 'Smaller translation text';

  @override
  String get quranTranslationLarger => 'Larger translation text';

  @override
  String get quranGoToAyah => 'Go to verse';

  @override
  String quranAyahNumberLabel(int count) {
    return 'Verse number (1–$count)';
  }

  @override
  String get quranGo => 'Go';

  @override
  String get quranPreviousSurah => 'Previous surah';

  @override
  String get quranNextSurah => 'Next surah';

  @override
  String get quranSwipeNextHint => 'Swipe up to continue to the next surah';

  @override
  String get toolQuranDesc => 'Surahs with Arabic text and translation';

  @override
  String get quranContinue => 'Continue where you left off';

  @override
  String quranAyahRef(String surah, int ayah) {
    return '$surah, verse $ayah';
  }

  @override
  String quranAyahCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count verses',
      one: '1 verse',
    );
    return '$_temp0';
  }

  @override
  String get quranMeccan => 'Meccan';

  @override
  String get quranMedinan => 'Medinan';

  @override
  String get quranLoadError =>
      'Couldn\'t load the surah. Check your internet connection and try again.';

  @override
  String get quranBookmarkSave => 'Add bookmark';

  @override
  String get quranBookmarkRemove => 'Remove bookmark';

  @override
  String get quranBookmarkSaved => 'Bookmark added';

  @override
  String get quranBookmarkRemoved => 'Bookmark removed';

  @override
  String get quranShareAyah => 'Share verse';

  @override
  String get quranFontSmaller => 'Smaller Arabic text';

  @override
  String get quranFontLarger => 'Larger Arabic text';

  @override
  String get quranTextSource => 'Arabic text: Tanzil Project (tanzil.net)';

  @override
  String get hatimTitle => 'Khatm';

  @override
  String get hatimIntro => 'Read the whole Quran with a daily plan.';

  @override
  String get hatimStart => 'Start Khatm';

  @override
  String hatimPagesPerDay(int pages) {
    String _temp0 = intl.Intl.pluralLogic(
      pages,
      locale: localeName,
      other: '$pages pages a day',
      one: '1 page a day',
    );
    return '$_temp0';
  }

  @override
  String hatimDuration(int months) {
    String _temp0 = intl.Intl.pluralLogic(
      months,
      locale: localeName,
      other: 'in $months months',
      one: 'in 30 days',
    );
    return '$_temp0';
  }

  @override
  String get hatimRamadan => 'Khatm in Ramadan';

  @override
  String hatimProgress(int page, int total, String percent) {
    return 'Page $page of $total · $percent';
  }

  @override
  String hatimToday(int read, int goal) {
    return 'Today $read / $goal pages';
  }

  @override
  String get hatimContinue => 'Continue';

  @override
  String get hatimEnterPage => 'Enter Page';

  @override
  String hatimPageLabel(int total) {
    return 'Last page you read (1–$total)';
  }

  @override
  String get hatimReminder => 'Reminder';

  @override
  String get hatimReminderDaily => 'Remind me every day';

  @override
  String get hatimReminderTime => 'Time';

  @override
  String get hatimChangePlan => 'Change Plan';

  @override
  String get hatimDelete => 'Delete Khatm';

  @override
  String get hatimDeleteConfirm =>
      'Delete your Khatm plan and progress? Your number of completed Khatms is kept.';

  @override
  String get hatimDone => 'Khatm completed';

  @override
  String get hatimNew => 'Start New Khatm';

  @override
  String hatimCount(int count) {
    return 'Completed Khatms: $count';
  }

  @override
  String get hatimCompleted => 'Your Khatm is complete. May Allah accept it!';

  @override
  String get hatimReminderChannel => 'Khatm reminder';

  @override
  String get hatimReminderBody => 'Don\'t forget today\'s Khatm reading.';

  @override
  String hatimTodayRange(int from, int to) {
    return 'Today\'s reading: pages $from–$to';
  }

  @override
  String get hatimMarkRead => 'I\'ve read it';

  @override
  String get hatimGoalMet => 'Today\'s reading is done';

  @override
  String get hatimDetails => 'Khatm details';

  @override
  String hatimTargetLine(String date) {
    return 'Target: $date';
  }

  @override
  String get hatimJuzHint =>
      'Tap a juz you read from a printed mushaf to mark it.';

  @override
  String hatimJuzMarkRead(int juz) {
    return 'Mark everything up to the end of juz $juz as read?';
  }

  @override
  String hatimJuzMarkUnread(int juz) {
    return 'Mark juz $juz and the rest as unread?';
  }

  @override
  String get hatimMark => 'Mark';

  @override
  String get hatimUnmark => 'Unmark';

  @override
  String get hatimJuzDone => 'read';

  @override
  String get hatimJuzCurrent => 'in progress';

  @override
  String get hatimJuzPending => 'not read';

  @override
  String get hatimNote => 'Intention';

  @override
  String get hatimNoteHint => 'E.g. for my late mother';

  @override
  String get hatimNoteAdd => 'Add an intention (optional)';

  @override
  String get hatimGroup => 'Group Khatm';

  @override
  String get hatimGroupDesc => 'Share out the 30 juz and send the list';

  @override
  String get hatimGroupPeople => 'Number of people';

  @override
  String hatimGroupLine(int person, String juz) {
    return 'Person $person: $juz';
  }

  @override
  String hatimGroupRange(int from, int to) {
    return 'Juz $from–$to';
  }

  @override
  String get hatimGroupFooter =>
      'Please let us know when you finish your part. May Allah accept it.';

  @override
  String get hatimGroupShare => 'Share List';

  @override
  String get hatimDuaHeader => 'Dua after completing the Quran';

  @override
  String quranTranslationSource(String name) {
    return 'Translation: $name';
  }

  @override
  String get toolZakatDesc => 'Zakat and harvest (ushr) calculation';

  @override
  String get toolSettingsDesc => 'Location, notifications, appearance';

  @override
  String get sectionBackup => 'BACKUP';

  @override
  String get backupExportTitle => 'Back Up Data';

  @override
  String get backupExportSub =>
      'Prayer tracking, missed prayers, dhikr and settings (location included) in one file';

  @override
  String get backupImportTitle => 'Restore Backup';

  @override
  String get backupImportSub => 'Choose a backup file you saved earlier';

  @override
  String get backupShareSubject => 'Vaktinde backup';

  @override
  String get backupRestoreConfirmTitle => 'Restore this backup?';

  @override
  String backupRestoreConfirmMessage(String date) {
    return 'The backup from $date will be loaded. Your current data will be replaced with the data in the backup: prayer and fasting tracking, missed prayer counts, dhikr, adhan and notification settings, location and appearance. This cannot be undone.';
  }

  @override
  String get backupRestoreConfirm => 'Restore';

  @override
  String get backupRestored => 'Backup restored.';

  @override
  String get backupInvalidFile => 'This file is not a valid Vaktinde backup.';

  @override
  String get backupNewerVersion =>
      'This backup was made with a newer version of the app. Update the app and try again.';

  @override
  String daysLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count days left',
      one: 'Tomorrow',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get previousYear => 'Previous year';

  @override
  String get nextYear => 'Next year';

  @override
  String get previousItem => 'Previous';

  @override
  String get nextItem => 'Next';

  @override
  String missedChangeConfirm(String name, int from, int to) {
    return 'The $name count will change from $from to $to. Save it?';
  }

  @override
  String get shareFailed => 'That did not work. Please try again.';

  @override
  String get zakatCurrencyNote => 'All amounts are in Turkish lira (₺).';

  @override
  String get zakatCashTry => 'Cash (₺)';

  @override
  String get zakatRatesUnavailable =>
      'Live gold prices and exchange rates are unavailable. Please enter the prices manually.';

  @override
  String get zakatGoldGramPrice => 'Price of 1 g 24-carat gold (₺)';

  @override
  String get zakatGoldGramPriceHelp => 'Used to calculate the nisab threshold.';

  @override
  String get zakatNisabUnknown =>
      'Without a gold price the nisab threshold cannot be calculated. Enter the gold price for a correct result.';

  @override
  String get imsakiyeRamadan => 'Ramadan';

  @override
  String imsakiyeRamadanTitle(int year) {
    return 'Ramadan $year Timetable';
  }

  @override
  String get imsakiyeDay => 'Day';

  @override
  String get imsakiyeSunriseShort => 'Sunrise';

  @override
  String get imsakiyePrevMonth => 'Previous month';

  @override
  String get imsakiyeNextMonth => 'Next month';

  @override
  String get imsakiyeNoLocation =>
      'Please select your location first to see the timetable. You can set it on the home screen or in Settings.';

  @override
  String get imsakiyeShareError =>
      'Could not share the timetable. Please try again.';

  @override
  String get ramadanSahurLeft => 'Suhoor ends in';

  @override
  String get ramadanIftarLeft => 'Iftar in';

  @override
  String ramadanDayLabel(int day) {
    return 'Ramadan, day $day';
  }

  @override
  String get tipPrayerSilence =>
      'Keep your phone silent during prayer: auto DND silences it at prayer times and Jumu\'ah, then restores it.';

  @override
  String get tipPrayerSilenceAction => 'Set up';

  @override
  String get shareCardPreviewTitle => 'Card design';

  @override
  String get shareCardFormatPost => 'Post';

  @override
  String get shareCardFormatStory => 'Story';

  @override
  String get shareCardShuffle => 'Shuffle';

  @override
  String get shareCardFitHint => 'Long text — try Story format';

  @override
  String get shareThemeEmerald => 'Emerald';

  @override
  String get shareThemeIvory => 'Ivory';

  @override
  String get shareThemeMidnight => 'Midnight';

  @override
  String get shareThemeSage => 'Sage';

  @override
  String get shareThemeTerracotta => 'Clay';

  @override
  String get shareThemeGraphite => 'Graphite';

  @override
  String get whatsNewShareCardTitle => 'New Share Cards';

  @override
  String get whatsNewShareCardDesc =>
      'Preview and share verses, hadiths, duas, and Friday greetings in 6 themes and Post or Story format';

  @override
  String get whatsNewZakatRatesTitle => 'Live Zakat & Silver Rates';

  @override
  String get whatsNewZakatRatesDesc =>
      'Gold, silver per gram, and 15 currencies update automatically 4 times a day with offline cache';
}
