package jp.karida.mesh

import android.app.ActivityManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.BatteryManager
import android.os.Build
import android.os.Looper
import android.os.PowerManager
import android.os.SystemClock
import androidx.core.app.NotificationCompat
import androidx.core.location.LocationListenerCompat
import androidx.core.location.LocationManagerCompat
import androidx.core.location.LocationRequestCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * TEST: positions for a recording, also with the screen off. Dart decides what
 * happens and saves everything. The service keeps the app running meanwhile.
 */
class TrackSource(private val app: MeshApp, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler, LocationListenerCompat {
    private val channel = MethodChannel(messenger, "mesh/track").also { it.setMethodCallHandler(this) }
    private val manager = app.getSystemService(Context.LOCATION_SERVICE) as LocationManager

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            // The service first, while the app is on the screen.
            "begin" -> result.success(begin(call.arguments as String))
            "listen" -> result.success(listen((call.arguments as Number).toLong()))
            "silent" -> {
                LocationManagerCompat.removeUpdates(manager, this)
                result.success(null)
            }
            "end" -> {
                LocationManagerCompat.removeUpdates(manager, this)
                KeepAliveService.track = null
                KeepAliveService.update(app)
                result.success(null)
            }
            "show" -> {
                if (KeepAliveService.track != null) {
                    KeepAliveService.track = TrackNote(call.argument("text")!!, call.argument("paused")!!)
                    KeepAliveService.showAgain()
                }
                result.success(null)
            }
            "state" -> result.success(state())
            "lastExit" -> result.success(lastExit())
            "interrupted" -> {
                interrupted(call.arguments as Boolean)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** A button in the notification. */
    fun action(name: String) = channel.invokeMethod("action", name)

    /** Returns null if it worked, otherwise the reason. */
    private fun begin(text: String): String? {
        if (app.checkSelfPermission(android.Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            return "Exact location is not allowed"
        }
        if (Build.VERSION.SDK_INT >= 33) {
            MeshApp.screen?.get()?.requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 1)
        }
        KeepAliveService.track = TrackNote(text, false)
        val refused = KeepAliveService.update(app)
        if (refused != null) KeepAliveService.track = null
        return refused
    }

    private fun listen(every: Long): String? = try {
        LocationManagerCompat.removeUpdates(manager, this)
        val request = LocationRequestCompat.Builder(every)
            .setMinUpdateIntervalMillis(every)
            .setQuality(LocationRequestCompat.QUALITY_HIGH_ACCURACY)
            .build()
        val all = manager.allProviders
        // Satellites only before Android 12: networks are too rough for a line.
        val provider = if (Build.VERSION.SDK_INT >= 31 && LocationManager.FUSED_PROVIDER in all) {
            LocationManager.FUSED_PROVIDER
        } else {
            LocationManager.GPS_PROVIDER
        }
        LocationManagerCompat.requestLocationUpdates(manager, provider, request, this, Looper.getMainLooper())
        null
    } catch (e: RuntimeException) {
        e.javaClass.simpleName
    }

    override fun onLocationChanged(location: Location) {
        // By the clock of the phone, so that a delay can be measured.
        val age = (SystemClock.elapsedRealtimeNanos() - location.elapsedRealtimeNanos) / 1_000_000
        channel.invokeMethod(
            "fix",
            listOf(
                System.currentTimeMillis() - age,
                location.latitude,
                location.longitude,
                if (location.hasAccuracy()) location.accuracy.toDouble() else 9999.0,
                if (location.hasAltitude()) location.altitude else null,
                if (location.hasSpeed()) location.speed.toDouble() else null,
            ),
        )
    }

    override fun onProviderDisabled(provider: String) = channel.invokeMethod("action", "location off")
    override fun onProviderEnabled(provider: String) = channel.invokeMethod("action", "location on")

    private fun state(): Map<String, Any?> {
        val battery = app.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
        val power = app.getSystemService(Context.POWER_SERVICE) as PowerManager
        return mapOf(
            "level" to battery.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY),
            // Much finer than percent, if the phone has it.
            "charge" to battery.getIntProperty(BatteryManager.BATTERY_PROPERTY_CHARGE_COUNTER).takeIf { it > 0 },
            "charging" to battery.isCharging,
            "saver" to power.isPowerSaveMode,
            "saverLocation" to if (Build.VERSION.SDK_INT >= 28) power.locationPowerSaveMode else 0,
            "screen" to power.isInteractive,
        )
    }

    /** Why Android closed the app the last time. */
    private fun lastExit(): String? {
        if (Build.VERSION.SDK_INT < 30) return null
        val last = (app.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager)
            .getHistoricalProcessExitReasons(app.packageName, 0, 1).firstOrNull() ?: return null
        return "reason ${last.reason}, ${last.description ?: "no text"}"
    }

    private fun interrupted(on: Boolean) {
        val notes = app.getSystemService(NotificationManager::class.java)
        if (!on) return notes.cancel(INTERRUPTED)
        if (Build.VERSION.SDK_INT >= 26) {
            notes.createNotificationChannel(
                NotificationChannel("track", "Track recording (test)", NotificationManager.IMPORTANCE_DEFAULT),
            )
        }
        val open = PendingIntent.getActivity(
            app, 1, Intent(app, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE,
        )
        notes.notify(
            INTERRUPTED,
            NotificationCompat.Builder(app, "track")
                .setSmallIcon(R.drawable.ic_notification)
                .setContentTitle("Your recording was interrupted")
                .setContentText("Open the app to continue.")
                .setContentIntent(open)
                .setAutoCancel(true)
                .build(),
        )
    }

    private companion object {
        const val INTERRUPTED = 2
    }
}
