package com.mmdigital.vaktinde

import android.app.NotificationManager
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.SharedPreferences
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import java.util.Calendar

/**
 * Vakti geçmiş sayaçların kendini onarması. Her yüzey (6 widget türü + kalıcı bildirim) çizdiği
 * hedefi ve günü kaydeder; süreç başlayınca, ekran / kilit açılınca ve ekran açıkken dakikada bir
 * (TIME_TICK) hesaplanan hedefle karşılaştırılır, farklıysa sadece o yüzey yeniden çizilir.
 * Yeniden başlatma (BOOT_COMPLETED / BOOT_COUNT değişimi), uygulama güncellemesi
 * (MY_PACKAGE_REPLACED) ve gün değişiminde [forceRedrawAll] önbelleğe bakmadan tüm aktif
 * widget'ları yeniden çizip silinen alarmları geri kurar.
 */
object WidgetRefresher {
    private const val STATE_PREFS = "vaktinde_widget_state"
    private const val BOOT_COUNT_KEY = "_boot_count"
    private const val NOTIFICATION_ID = 888
    private val NOTIFICATION_SURFACE: String = NotificationUpdater::class.java.name

    // Kayıt anahtarı sağlayıcı sınıf adı; örnek sadece yeniden çizerken oluşturulur
    private val PROVIDERS: Map<Class<out AppWidgetProvider>, () -> AppWidgetProvider> = linkedMapOf(
        VaktindeWidgetSmallProvider::class.java to { VaktindeWidgetSmallProvider() },
        VaktindeWidgetSmall2Provider::class.java to { VaktindeWidgetSmall2Provider() },
        VaktindeWidgetLargeProvider::class.java to { VaktindeWidgetLargeProvider() },
        VaktindeWidgetRamadanProvider::class.java to { VaktindeWidgetRamadanProvider() },
        VaktindeWidgetRingProvider::class.java to { VaktindeWidgetRingProvider() },
        VaktindeWidgetTrackerProvider::class.java to { VaktindeWidgetTrackerProvider() },
    )

    /** Çizilen durum: hedef vakit (ms, veri yoksa 0) + gün (gece yarısı gün seti / hicri tarih de yenilenir) */
    data class Drawn(val target: Long, val day: String)

    private fun current(data: SharedPreferences, now: Calendar): Drawn {
        val next = PrayerWidgetData.nextPrayer(data, PrayerWidgetData.today(data, now), now)
        return Drawn(next?.time ?: 0L, PrayerWidgetData.dateKey(now))
    }

    private fun expected(providerClass: Class<*>, data: SharedPreferences, now: Calendar, current: Drawn): Drawn =
        when (providerClass) {
            VaktindeWidgetRamadanProvider::class.java ->
                Drawn(VaktindeWidgetRamadanProvider.state(data, now).switchAt, current.day)
            VaktindeWidgetRingProvider::class.java ->
                Drawn(VaktindeWidgetRingProvider.state(data, now).redrawAt, current.day)
            VaktindeWidgetTrackerProvider::class.java ->
                Drawn(VaktindeWidgetTrackerProvider.state(data, now).switchAt, current.day)
            else -> current
        }

    private fun currentBootCount(context: Context): Int =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
            runCatching {
                Settings.Global.getInt(context.contentResolver, Settings.Global.BOOT_COUNT, -1)
            }.getOrDefault(-1)
        } else {
            -1
        }

    /**
     * Application.onCreate ([app] = Application): tek dinleyici + bir denetim (ana iş parçacığına
     * ertelenir, açılışı yavaşlatmaz)
     */
    fun register(app: Context) {
        try {
            val watcher = Watcher(app)
            try {
                val filter = IntentFilter().apply {
                    addAction(Intent.ACTION_TIME_TICK)
                    addAction(Intent.ACTION_SCREEN_ON)
                    addAction(Intent.ACTION_USER_PRESENT)
                    addAction(Intent.ACTION_USER_UNLOCKED)
                }
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                    app.registerReceiver(watcher, filter, Context.RECEIVER_NOT_EXPORTED)
                } else {
                    app.registerReceiver(watcher, filter)
                }
            } catch (t: Throwable) {
                t.printStackTrace()
            }
            Handler(Looper.getMainLooper()).post { watcher.check() }
        } catch (t: Throwable) {
            t.printStackTrace()
        }
    }

    /**
     * Önbelleğe bakmadan tüm aktif widget'ları ve etkinse kalıcı bildirimi yeniden çizer,
     * silinmiş yenileme alarmlarını ve onarım işini geri kurar (yeniden başlatma / güncelleme).
     */
    fun forceRedrawAll(context: Context, now: Calendar = Calendar.getInstance()): Boolean {
        var clean = true
        try {
            val boot = currentBootCount(context)
            if (boot >= 0) {
                context.getSharedPreferences(STATE_PREFS, Context.MODE_PRIVATE).edit()
                    .putInt(BOOT_COUNT_KEY, boot)
                    .apply()
            }
            val manager = AppWidgetManager.getInstance(context)
            if (manager != null) {
                for ((providerClass, create) in PROVIDERS) {
                    try {
                        val ids = manager.getAppWidgetIds(ComponentName(context, providerClass))
                        if (ids != null && ids.isNotEmpty()) create().onUpdate(context, manager, ids)
                    } catch (t: Throwable) {
                        clean = false
                        t.printStackTrace()
                    }
                }
            }
            val data = context.getSharedPreferences(PrayerWidgetData.PREFS, Context.MODE_PRIVATE)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O &&
                PrayerWidgetData.hasTimes(data) &&
                PrayerWidgetData.persistentNotificationEnabled(data)
            ) {
                try {
                    NotificationUpdater().onReceive(context, Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE))
                } catch (t: Throwable) {
                    clean = false
                    t.printStackTrace()
                }
            }
            WidgetHealJobService.schedule(context)
        } catch (t: Throwable) {
            clean = false
            t.printStackTrace()
        }
        return clean
    }

    /**
     * Kaydı [now] için hesaplanan durumdan farklı (ya da hiç olmayan) mevcut yüzeyleri yeniden
     * çizer: widget'ı olmayan türe ve açık olmayan bildirime dokunmaz. Hata olmadıysa true.
     */
    fun refreshStale(context: Context, now: Calendar = Calendar.getInstance()): Boolean = try {
        val data = context.getSharedPreferences(PrayerWidgetData.PREFS, Context.MODE_PRIVATE)
        redrawStale(context, data, current(data, now), now)
    } catch (t: Throwable) {
        t.printStackTrace()
        false
    }

    private fun redrawStale(context: Context, data: SharedPreferences, current: Drawn, now: Calendar): Boolean {
        var clean = true
        try {
            val state = context.getSharedPreferences(STATE_PREFS, Context.MODE_PRIVATE)
            val boot = currentBootCount(context)
            if (boot >= 0) {
                val savedBoot = state.getInt(BOOT_COUNT_KEY, -1)
                if (savedBoot >= 0 && savedBoot != boot) {
                    return forceRedrawAll(context, now)
                }
                if (savedBoot != boot) {
                    state.edit().putInt(BOOT_COUNT_KEY, boot).apply()
                }
            }
            for ((providerClass, create) in PROVIDERS) {
                try {
                    if (drawn(state, providerClass.name) == expected(providerClass, data, now, current)) continue
                    val manager = AppWidgetManager.getInstance(context) ?: continue
                    val ids = manager.getAppWidgetIds(ComponentName(context, providerClass))
                    if (ids != null && ids.isNotEmpty()) create().onUpdate(context, manager, ids)
                } catch (t: Throwable) {
                    clean = false
                    t.printStackTrace()
                }
            }
            val notification = drawn(state, NOTIFICATION_SURFACE)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && PrayerWidgetData.hasTimes(data) &&
                PrayerWidgetData.persistentNotificationEnabled(data) && notification != current
            ) {
                try {
                    val expired = notification != null && notification.target in 1..now.timeInMillis
                    if (expired || isNotificationActive(context)) {
                        NotificationUpdater().onReceive(context, Intent(AppWidgetManager.ACTION_APPWIDGET_UPDATE))
                    }
                } catch (t: Throwable) {
                    clean = false
                    t.printStackTrace()
                }
            }
        } catch (t: Throwable) {
            clean = false
            t.printStackTrace()
        }
        return clean
    }

    /**
     * Widget türü çizildi (onUpdate sonu). Sadece türün tüm widget'ları çizildiyse kaydedilir:
     * yeni eklenen tek widget'ın çizimi bayat kalmış diğerlerini tazelenmiş saydırmaz.
     */
    fun markWidgetsDrawn(context: Context, providerClass: Class<*>, drawnIds: IntArray, target: Long, now: Calendar) {
        try {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val all = manager.getAppWidgetIds(ComponentName(context, providerClass)) ?: return
            if (all.all { it in drawnIds }) save(context, providerClass.name, Drawn(target, PrayerWidgetData.dateKey(now)))
        } catch (t: Throwable) {
            t.printStackTrace()
        }
    }

    /** Kalıcı bildirim çizildi (NotificationUpdater) */
    fun markNotificationDrawn(context: Context, target: Long, now: Calendar) {
        try {
            save(context, NOTIFICATION_SURFACE, Drawn(target, PrayerWidgetData.dateKey(now)))
        } catch (t: Throwable) {
            t.printStackTrace()
        }
    }

    /** Yüzeyin son çizdiği durum; hiç çizilmediyse null. Yüzey: sağlayıcı ya da NotificationUpdater sınıf adı */
    fun drawn(context: Context, surface: String): Drawn? =
        drawn(context.getSharedPreferences(STATE_PREFS, Context.MODE_PRIVATE), surface)

    private fun drawn(state: SharedPreferences, surface: String): Drawn? {
        val day = state.getString("$surface.day", null) ?: return null
        return Drawn(state.getLong("$surface.target", 0L), day)
    }

    // Tek süreç (android:process yok): apply() aynı süreçte hemen görünür
    private fun save(context: Context, surface: String, drawn: Drawn) {
        context.getSharedPreferences(STATE_PREFS, Context.MODE_PRIVATE).edit()
            .putLong("$surface.target", drawn.target)
            .putString("$surface.day", drawn.day)
            .apply()
    }

    private fun isNotificationActive(context: Context): Boolean {
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager ?: return false
        return manager.activeNotifications.any { it.id == NOTIFICATION_ID }
    }

    private class Watcher(private val app: Context) : BroadcastReceiver() {
        private var lastClean: Pair<Drawn, Long>? = null

        override fun onReceive(context: Context, intent: Intent) = check()

        fun check() {
            try {
                val data = app.getSharedPreferences(PrayerWidgetData.PREFS, Context.MODE_PRIVATE)
                val now = Calendar.getInstance()
                val current = current(data, now)
                val key = current to VaktindeWidgetRingProvider.state(data, now).redrawAt
                if (key == lastClean) return
                if (redrawStale(app, data, current, now)) lastClean = key
            } catch (t: Throwable) {
                t.printStackTrace()
            }
        }
    }
}

/**
 * Yeniden başlatma, uygulama güncellemesi veya gün değişiminde tüm aktif widget'ları
 * önbelleğe bakmadan yeniden çizer ve silinen yenileme alarmlarını geri kurar.
 */
class WidgetBootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        when (intent?.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_MY_PACKAGE_REPLACED,
            Intent.ACTION_DATE_CHANGED,
            "android.intent.action.QUICKBOOT_POWERON",
            "com.htc.intent.action.QUICKBOOT_POWERON",
            -> WidgetRefresher.forceRedrawAll(context)
        }
    }
}