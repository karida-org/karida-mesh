package jp.karida.mesh

import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import android.os.Build
import android.os.Looper
import android.os.SystemClock
import androidx.core.location.LocationListenerCompat
import androidx.core.location.LocationManagerCompat
import androidx.core.location.LocationRequestCompat
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Positions for a recording, also with the screen off. Dart decides what
 * happens and saves everything. [KeepAliveService] keeps the app running
 * meanwhile, so the permission "while using the app" is enough.
 */
class TrackSource(private val app: MeshApp, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler, LocationListenerCompat {
    private val channel = MethodChannel(messenger, "mesh/track").also { it.setMethodCallHandler(this) }
    private val manager = app.getSystemService(Context.LOCATION_SERVICE) as LocationManager

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "begin" -> result.success(begin(call.arguments as String))
            "listen" -> result.success(listen((call.arguments as Number).toLong()))
            "clock" -> result.success(SystemClock.elapsedRealtime())
            "silent" -> {
                LocationManagerCompat.removeUpdates(manager, this)
                TrackReminder.watch(app, false)
                result.success(null)
            }
            "end" -> {
                LocationManagerCompat.removeUpdates(manager, this)
                TrackReminder.watch(app, false)
                TrackReminder.show(app, false)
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
            "remind" -> {
                TrackReminder.show(app, call.arguments as Boolean)
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    /** A button in the notification, or something that happened to the recording. */
    fun tell(action: String) = channel.invokeMethod("action", action)

    /** Returns null if it worked, otherwise the reason. */
    private fun begin(text: String): String? {
        if (app.checkSelfPermission(android.Manifest.permission.ACCESS_FINE_LOCATION) != PackageManager.PERMISSION_GRANTED) {
            return "exact"
        }
        if (Build.VERSION.SDK_INT >= 33) {
            MeshApp.screen?.get()?.requestPermissions(arrayOf(android.Manifest.permission.POST_NOTIFICATIONS), 1)
        }
        KeepAliveService.track = TrackNote(text, false)
        val refused = KeepAliveService.update(app)
        if (refused != null) KeepAliveService.track = null else TrackReminder.show(app, false)
        return refused
    }

    /** Returns null if it worked, otherwise the reason. */
    private fun listen(every: Long): String? = try {
        LocationManagerCompat.removeUpdates(manager, this)
        val request = LocationRequestCompat.Builder(every)
            .setMinUpdateIntervalMillis(every)
            .setQuality(LocationRequestCompat.QUALITY_HIGH_ACCURACY)
            .build()
        // Only satellites before Android 12: networks are too rough for a line.
        val provider = if (Build.VERSION.SDK_INT >= 31 && LocationManager.FUSED_PROVIDER in manager.allProviders) {
            LocationManager.FUSED_PROVIDER
        } else {
            LocationManager.GPS_PROVIDER
        }
        LocationManagerCompat.requestLocationUpdates(manager, provider, request, this, Looper.getMainLooper())
        TrackReminder.watch(app, true)
        if (!manager.isProviderEnabled(provider)) tell("off")
        null
    } catch (e: RuntimeException) {
        e.javaClass.simpleName
    }

    override fun onLocationChanged(location: Location) {
        // By the clock of the phone, like everything else in a recording.
        val age = (SystemClock.elapsedRealtimeNanos() - location.elapsedRealtimeNanos) / 1_000_000
        channel.invokeMethod(
            "fix",
            listOf(
                System.currentTimeMillis() - age,
                location.latitude,
                location.longitude,
                if (location.hasAccuracy()) location.accuracy.toDouble() else 9999.0,
                if (location.hasAltitude()) location.altitude else null,
                if (Build.VERSION.SDK_INT >= 34 && location.hasMslAltitude()) location.mslAltitudeMeters else null,
                // Nobody can set this clock, and it goes on while the phone sleeps.
                SystemClock.elapsedRealtime(),
            ),
        )
    }

    override fun onProviderDisabled(provider: String) = tell("off")
    override fun onProviderEnabled(provider: String) = tell("on")
}
