package com.mmdigital.vaktinde

import android.content.Intent
import android.graphics.Color
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.view.KeyEvent
import androidx.activity.SystemBarStyle
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity: androidx ComponentActivity (enableEdgeToEdge); AppCompat teması gerekmez
class MainActivity : FlutterFragmentActivity() {
    // Kıble manyetometre akışı: sensör sadece Dart dinlerken ve ekran görünürken açık
    private var magnetic: MagneticStream? = null

    // Zikirmatik "Ses tuşlarıyla say": ses tuşları sadece Dart açtığında sayaca gider
    internal val volumeKeys = VolumeKeyCounter()

    // Yedek dosyası seçimi ("pickBackupFile"): sonucu bekleyen Dart çağrısı. Seçici açıkken
    // süreç ölür/aktivite yeniden kurulursa sonuç sahipsiz gelir ve yok sayılır.
    private var pendingPick: MethodChannel.Result? = null
    private val documentPicker = registerForActivityResult(ActivityResultContracts.StartActivityForResult()) { picked ->
        onDocumentPicked(picked.resultCode, picked.data?.data)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.R) {
            enableEdgeToEdge(navigationBarStyle = SystemBarStyle.dark(Color.BLACK))
        } else {
            enableEdgeToEdge()
        }
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger
        MethodChannel(messenger, "vaktinde/device").setMethodCallHandler { call, result ->
            when (call.method) {
                "pickBackupFile" -> pickDocument(result)
                "setVolumeKeyCounting" -> {
                    volumeKeys.setEnabled(call.arguments == true)
                    result.success(null)
                }
                else -> DeviceMethods.handle(call, result)
            }
        }
        magnetic?.stop()
        val stream = MagneticStream(applicationContext)
        magnetic = stream
        EventChannel(messenger, "vaktinde/magnetic").setStreamHandler(stream)
        volumeKeys.detach()
        EventChannel(messenger, "vaktinde/volume_keys").setStreamHandler(volumeKeys)
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        magnetic?.stop()
        magnetic = null
        volumeKeys.detach()
        SoundPreview.stop()
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onStart() {
        super.onStart()
        magnetic?.resume()
        WidgetRefresher.refreshStale(applicationContext)
    }

    override fun onStop() {
        magnetic?.pause()
        volumeKeys.reset()
        super.onStop()
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean =
        volumeKeys.onKeyEvent(event) || super.dispatchKeyEvent(event)

    private fun pickDocument(result: MethodChannel.Result) {
        if (pendingPick != null) {
            result.error("busy", null, null)
            return
        }
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("*/*")
        pendingPick = result
        try {
            documentPicker.launch(intent)
        } catch (e: RuntimeException) {
            pendingPick = null
            result.error("no_picker", e.message, null)
        }
    }

    private fun onDocumentPicked(resultCode: Int, uri: Uri?) {
        val result = pendingPick ?: return
        pendingPick = null
        if (resultCode != RESULT_OK || uri == null) {
            result.success(null)
            return
        }
        val resolver = contentResolver
        Thread {
            val outcome = runCatching { DeviceMethods.readDocument(resolver, uri, DeviceMethods.MAX_DOCUMENT_BYTES) }
            runOnUiThread {
                outcome.fold(
                    onSuccess = { text ->
                        if (text == null) result.error("too_large", null, null) else result.success(text)
                    },
                    onFailure = { e -> result.error("read_failed", e.message, null) },
                )
            }
        }.start()
    }
}