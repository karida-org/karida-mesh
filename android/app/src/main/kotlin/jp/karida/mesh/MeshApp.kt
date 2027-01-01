package jp.karida.mesh

import android.app.Activity
import android.app.Application
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.location.LocationManager
import android.net.Uri
import android.os.BatteryManager
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.content.pm.PackageInfoCompat
import androidx.core.location.LocationManagerCompat
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.lang.ref.WeakReference

/**
 * The app's Dart code belongs to the process and not to the screen. So it goes
 * on when Android closes the screen, and starts again together with the service.
 */
class MeshApp : Application() {
    lateinit var track: TrackSource

    override fun onCreate() {
        super.onCreate()
        // [TrackReminder] needs nothing of all this.
        if (isReminder()) return
        val engine = FlutterEngine(this)
        val phone = MethodChannel(engine.dartExecutor.binaryMessenger, "mesh/phone")
        linkArrived = { phone.invokeMethod("linkArrived", null) }
        phone.setMethodCallHandler { call, result ->
            when (call.method) {
                "takeLink" -> {
                    result.success(link)
                    link = null
                }
                "isNewScreen" -> {
                    result.success(isNewScreen)
                    isNewScreen = false
                }
                "info" -> result.success(info())
                "camera" -> CameraQuestion.answer(this, call.arguments as Boolean, result)
                "location" -> location(call.arguments as Boolean, result)
                "openSettings" -> {
                    openSettings()
                    result.success(null)
                }
                // The app has no backup at all on Android.
                "keepMapsOutOfBackup" -> result.success(null)
                "keepAlive" -> result.success(keepAlive(call.arguments as Boolean))
                else -> result.notImplemented()
            }
        }
        EventChannel(engine.dartExecutor.binaryMessenger, "mesh/place").setStreamHandler(PlaceStream(this))
        track = TrackSource(this, engine.dartExecutor.binaryMessenger)
        engine.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        FlutterEngineCache.getInstance().put(ENGINE, engine)
    }

    private fun isReminder(): Boolean {
        val process = if (Build.VERSION.SDK_INT >= 28) {
            getProcessName()
        } else {
            File("/proc/self/cmdline").readText().substringBefore('\u0000')
        }
        return process.endsWith(":reminder")
    }

    private fun info(): Map<String, Any?> {
        val battery = registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
        val level = battery?.getIntExtra(BatteryManager.EXTRA_LEVEL, -1) ?: -1
        val scale = battery?.getIntExtra(BatteryManager.EXTRA_SCALE, 100) ?: 100
        val power = getSystemService(Context.POWER_SERVICE) as PowerManager
        return mapOf(
            "battery" to if (level < 0) null else level * 100 / scale,
            "charging" to ((battery?.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0) ?: 0) != 0),
            "lowPower" to power.isPowerSaveMode,
            "model" to "${Build.MANUFACTURER} ${Build.MODEL}",
            "version" to packageManager.getPackageInfo(packageName, 0).let { "${it.versionName} (${PackageInfoCompat.getLongVersionCode(it)})" },
            "system" to "Android ${Build.VERSION.RELEASE}",
            "unrestricted" to power.isIgnoringBatteryOptimizations(packageName),
        )
    }

    /** Answers "granted", "denied" or "off", and with [ask] first asks the user. */
    private fun location(ask: Boolean, result: MethodChannel.Result) {
        val manager = getSystemService(Context.LOCATION_SERVICE) as LocationManager
        val allowed = LOCATION.any { checkSelfPermission(it) == PackageManager.PERMISSION_GRANTED }
        val activity = screen?.get()
        when {
            allowed && !LocationManagerCompat.isLocationEnabled(manager) -> result.success("off")
            allowed -> result.success("granted")
            !ask || activity == null || locationAnswer != null -> result.success("denied")
            else -> {
                locationAnswer = { location(false, result) }
                activity.requestPermissions(LOCATION, 2)
            }
        }
    }

    private fun openSettings() {
        startActivity(
            Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null))
                .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
        )
    }

    /** Returns null if it worked, otherwise the reason. */
    private fun keepAlive(on: Boolean): String? {
        if (on && Build.VERSION.SDK_INT >= 31 &&
            checkSelfPermission(android.Manifest.permission.BLUETOOTH_CONNECT) != PackageManager.PERMISSION_GRANTED
        ) {
            // Android would refuse the notification and then close the app.
            return "Bluetooth is not allowed"
        }
        if (on && Build.VERSION.SDK_INT >= 33) {
            screen?.get()?.requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 1)
        }
        KeepAliveService.setDevice(this, on)
        return KeepAliveService.update(this)
    }

    companion object {
        const val ENGINE = "main"
        var screen: WeakReference<Activity>? = null
        var isNewScreen = false

        /** A tapped invitation, until the Dart code asks for it. Only in memory: it holds a key. */
        private var link: String? = null
        private var linkArrived: (() -> Unit)? = null

        fun openLink(address: String) {
            link = address
            linkArrived?.invoke()
        }

        /** Android 12 and later want both together. */
        private val LOCATION = arrayOf(
            android.Manifest.permission.ACCESS_FINE_LOCATION,
            android.Manifest.permission.ACCESS_COARSE_LOCATION,
        )

        /** Waits for the user's answer. */
        var locationAnswer: (() -> Unit)? = null
    }
}
