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
import kotlin.math.asin
import kotlin.math.atan2
import kotlin.math.hypot
import kotlin.math.sqrt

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

    /** The magnetic field of the earth here, once a place is known. */
    private var earth: GeomagneticField? = null
    private var lookedUp = 0L

    /** Which way is up, seen from the phone. */
    private var up: FloatArray? = null

    /** What the phone measures: along the ground and downwards, in microtesla. */
    private var along: Float? = null
    private var down = 0f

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
        earth = null
        lookedUp = 0
        up = null
        along = null
        sensors.registerListener(this, rotation, EVERY_MS * 1000)
        // Only to know how good the direction is.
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
        if (event.sensor.type != Sensor.TYPE_ROTATION_VECTOR) return measure(event.values)
        val now = SystemClock.elapsedRealtime()
        // Phones may send more often than asked.
        if (now - sent < EVERY_MS * 8 / 10) return
        val field = earth(now) ?: return
        sent = now
        val degrees = (heading(event.values) + field.declination + 360) % 360
        sink?.success(listOf(degrees.toDouble(), maxOf(error(event.values), disturbed(field))))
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
        up = floatArrayOf(r[6], r[7], r[8])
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

    private fun measure(m: FloatArray) {
        val up = up ?: return
        val rising = m[0] * up[0] + m[1] * up[1] + m[2] * up[2]
        val level = sqrt(maxOf(0f, m[0] * m[0] + m[1] * m[1] + m[2] * m[2] - rising * rising))
        val before = along
        // Without the jitter of single values.
        along = if (before == null) level else before + (level - before) * CALM
        down = if (before == null) -rising else down + (-rising - down) * CALM
    }

    /**
     * How far the direction can be off, in degrees, because of a magnet or
     * steel close by, or a sensor that has to be calibrated. The phone itself
     * may still say that all is well. The field of the earth is known, so what
     * is measured beyond it comes from something else.
     */
    private fun disturbed(earth: GeomagneticField): Double {
        val level = along ?: return 0.0
        val north = earth.horizontalStrength / 1000
        val other = hypot(level - north, down - earth.z / 1000)
        return if (other >= north) 180.0 else Math.toDegrees(asin(other / north).toDouble())
    }

    /** Null as long as the phone does not know where it is. */
    private fun earth(now: Long): GeomagneticField? {
        val wait = if (earth == null) 1000 else 600_000
        if (lookedUp != 0L && now - lookedUp < wait) return earth
        lookedUp = now
        try {
            places.getProviders(true).mapNotNull { places.getLastKnownLocation(it) }.maxByOrNull { it.time }?.let {
                earth = GeomagneticField(
                    it.latitude.toFloat(), it.longitude.toFloat(), it.altitude.toFloat(), System.currentTimeMillis(),
                )
            }
        } catch (_: SecurityException) {
            // The user has withdrawn the permission.
        }
        return earth
    }

    private companion object {
        const val EVERY_MS = 100
        const val UNKNOWN = -1
        const val CALM = 0.2f
    }
}
