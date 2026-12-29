package jp.karida.mesh

import android.content.Context
import android.hardware.GeomagneticField
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.hardware.display.DisplayManager
import android.location.LocationManager
import android.os.SystemClock
import android.view.Display
import android.view.Surface
import io.flutter.plugin.common.EventChannel
import kotlin.math.atan2

/**
 * Where the phone points, from the sensors of the phone.
 *
 * Sends degrees from true north and how many degrees that can be wrong, or
 * "missing" when the phone has no compass.
 */
class CompassStream(context: Context) : EventChannel.StreamHandler, SensorEventListener {
    private val sensors = context.getSystemService(Context.SENSOR_SERVICE) as SensorManager
    private val places = context.getSystemService(Context.LOCATION_SERVICE) as LocationManager
    private val screens = context.getSystemService(Context.DISPLAY_SERVICE) as DisplayManager
    private var sink: EventChannel.EventSink? = null

    /** What the sensors say about themselves. */
    private var turning = UNKNOWN
    private var magnet = UNKNOWN
    private var sent = 0L

    /** From magnetic to true north here, once a place is known. */
    private var toTrueNorth: Float? = null
    private var lookedUp = 0L

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        val rotation = sensors.getDefaultSensor(Sensor.TYPE_ROTATION_VECTOR)
        val field = sensors.getDefaultSensor(Sensor.TYPE_MAGNETIC_FIELD)
        if (rotation == null || field == null) {
            events.success("missing")
            return
        }
        sink = events
        turning = UNKNOWN
        magnet = UNKNOWN
        sent = 0
        toTrueNorth = null
        lookedUp = 0
        sensors.registerListener(this, rotation, EVERY_MS * 1000)
        // Only for its accuracy.
        sensors.registerListener(this, field, SensorManager.SENSOR_DELAY_NORMAL)
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        sensors.unregisterListener(this)
    }

    override fun onAccuracyChanged(sensor: Sensor, accuracy: Int) = remember(sensor, accuracy)

    private fun remember(sensor: Sensor, accuracy: Int) {
        if (sensor.type == Sensor.TYPE_MAGNETIC_FIELD) magnet = accuracy else turning = accuracy
    }

    override fun onSensorChanged(event: SensorEvent) {
        remember(event.sensor, event.accuracy)
        if (event.sensor.type != Sensor.TYPE_ROTATION_VECTOR) return
        val now = SystemClock.elapsedRealtime()
        // Phones may send more often than asked.
        if (now - sent < EVERY_MS * 8 / 10) return
        val north = trueNorth(now) ?: return
        sent = now
        val degrees = (heading(event.values) + north + 360) % 360
        sink?.success(listOf(degrees.toDouble(), error(event.values)))
    }

    /**
     * Where the upper edge of the screen points. The more upright the phone
     * is, the more its back takes over, because the edge then points to the
     * sky. Both at once would be wrong as soon as the phone leans to one side.
     */
    private fun heading(values: FloatArray): Float {
        val r = FloatArray(9)
        // Some phones send more values than this function takes.
        SensorManager.getRotationMatrixFromVector(r, if (values.size > 4) values.copyOf(4) else values)
        // The edge of the phone that is the upper one on the screen.
        val (x, y) = when (screens.getDisplay(Display.DEFAULT_DISPLAY)?.rotation) {
            Surface.ROTATION_90 -> 1f to 0f
            Surface.ROTATION_180 -> 0f to -1f
            Surface.ROTATION_270 -> -1f to 0f
            else -> 0f to 1f
        }
        val rises = r[6] * x + r[7] * y
        val back = ((rises - 0.5f) / 0.35f).coerceIn(0f, 1f)
        val east = (1 - back) * (r[0] * x + r[1] * y) - back * r[2]
        val north = (1 - back) * (r[3] * x + r[4] * y) - back * r[5]
        return Math.toDegrees(atan2(east, north).toDouble()).toFloat()
    }

    /** In degrees. Not every phone says it as a number. */
    private fun error(values: FloatArray): Double {
        val known = values.getOrNull(4) ?: 0f
        if (known > 0) return Math.toDegrees(known.toDouble())
        return when (if (magnet == UNKNOWN) turning else magnet) {
            SensorManager.SENSOR_STATUS_ACCURACY_HIGH -> 10.0
            SensorManager.SENSOR_STATUS_ACCURACY_MEDIUM -> 20.0
            SensorManager.SENSOR_STATUS_ACCURACY_LOW -> 30.0
            else -> 180.0
        }
    }

    /** Null as long as the phone does not know where it is. */
    private fun trueNorth(now: Long): Float? {
        val wait = if (toTrueNorth == null) 1000 else 600_000
        if (lookedUp != 0L && now - lookedUp < wait) return toTrueNorth
        lookedUp = now
        try {
            places.getProviders(true).mapNotNull { places.getLastKnownLocation(it) }.maxByOrNull { it.time }?.let {
                toTrueNorth = GeomagneticField(
                    it.latitude.toFloat(), it.longitude.toFloat(), it.altitude.toFloat(), System.currentTimeMillis(),
                ).declination
            }
        } catch (_: SecurityException) {
            // The user has withdrawn the permission.
        }
        return toTrueNorth
    }

    private companion object {
        const val EVERY_MS = 100
        const val UNKNOWN = -1
    }
}
