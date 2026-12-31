package jp.karida.mesh

import android.content.Context
import android.content.pm.PackageManager
import android.hardware.Sensor
import android.hardware.SensorManager
import android.hardware.TriggerEvent
import android.hardware.TriggerEventListener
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

    /**
     * Feels that somebody starts to walk or drive, also with the screen off. It
     * needs no permission, and it does not say what the person does. Not every
     * phone has it.
     */
    private val sensors = app.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val motion: Sensor? = sensors.getDefaultSensor(Sensor.TYPE_SIGNIFICANT_MOTION)

    private val moved = object : TriggerEventListener() {
        override fun onTrigger(event: TriggerEvent?) {
            if (!resting) return
            // At once and here: the phone may sleep again before Dart answers.
            tell(if (listen(every) == null) "moved" else "refused")
        }
    }
    private var resting = false

    /** Between two positions while the person moves, in milliseconds. */
    private var every = 0L

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "begin" -> result.success(begin(call.arguments as String))
            "listen" -> result.success(listen((call.arguments as Number).toLong()))
            "canRest" -> result.success(motion != null)
            "rest" -> result.success(rest((call.arguments as Number).toLong()))
            "clock" -> result.success(SystemClock.elapsedRealtime())
            "silent" -> {
                silent()
                TrackReminder.watch(app, false)
                result.success(null)
            }
            "end" -> {
                silent()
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
        this.every = every
        stopResting()
        request(every)
        TrackReminder.watch(app, true)
        null
    } catch (e: RuntimeException) {
        e.javaClass.simpleName
    }

    /** Positions only each [check] milliseconds until somebody moves. False if the phone cannot feel that. */
    private fun rest(check: Long): Boolean = try {
        // The sensor first: without it GPS must not rest.
        resting = motion != null && sensors.requestTriggerSensor(moved, motion)
        if (resting) request(check)
        resting
    } catch (e: RuntimeException) {
        listen(every)
        false
    }

    private fun stopResting() {
        if (resting) sensors.cancelTriggerSensor(moved, motion)
        resting = false
    }

    private fun silent() {
        stopResting()
        LocationManagerCompat.removeUpdates(manager, this)
    }

    /** One each [wait] milliseconds, instead of what was asked for before. */
    private fun request(wait: Long) {
        LocationManagerCompat.removeUpdates(manager, this)
        val request = LocationRequestCompat.Builder(wait)
            .setMinUpdateIntervalMillis(every)
            .setQuality(LocationRequestCompat.QUALITY_HIGH_ACCURACY)
            .build()
        // Only satellites before Android 12: networks are too rough for a line. Also
        // for a rest: the first position of the other one comes after twice the time.
        val provider = if (!resting && Build.VERSION.SDK_INT >= 31 && LocationManager.FUSED_PROVIDER in manager.allProviders) {
            LocationManager.FUSED_PROVIDER
        } else {
            LocationManager.GPS_PROVIDER
        }
        LocationManagerCompat.requestLocationUpdates(manager, provider, request, this, Looper.getMainLooper())
        if (!manager.isProviderEnabled(provider)) tell("off")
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
