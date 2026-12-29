package jp.karida.mesh

import android.content.Context
import android.location.Location
import android.location.LocationManager
import android.os.Build
import android.os.Looper
import android.os.SystemClock
import androidx.core.location.LocationListenerCompat
import androidx.core.location.LocationManagerCompat
import androidx.core.location.LocationRequestCompat
import io.flutter.plugin.common.EventChannel

/**
 * Where the phone is, with what Android itself offers and without a closed
 * library. From Android 12 on the system combines satellites, Wi-Fi and mobile
 * networks. Before that, we listen to satellites and networks ourselves.
 *
 * Sends latitude, longitude and accuracy, or null when location is off.
 */
class PlaceStream(context: Context) : EventChannel.StreamHandler, LocationListenerCompat {
    private val manager = context.getSystemService(Context.LOCATION_SERVICE) as LocationManager
    private var sink: EventChannel.EventSink? = null
    private var last: Location? = null
    private var providers = emptyList<String>()

    override fun onListen(arguments: Any?, events: EventChannel.EventSink) {
        sink = events
        last = null
        val all = manager.allProviders
        providers = if (Build.VERSION.SDK_INT >= 31 && LocationManager.FUSED_PROVIDER in all) {
            listOf(LocationManager.FUSED_PROVIDER)
        } else {
            listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER).filter { it in all }
        }
        // No smallest distance: somebody who stands still would get no place
        // after switching location off and on.
        val request = LocationRequestCompat.Builder(2000)
            .setQuality(LocationRequestCompat.QUALITY_HIGH_ACCURACY)
            .build()
        for (p in providers) {
            try {
                manager.getLastKnownLocation(p)?.let { if (age(it) < FRESH) onLocationChanged(it) }
                LocationManagerCompat.requestLocationUpdates(manager, p, request, this, Looper.getMainLooper())
            } catch (_: SecurityException) {
                // The user has withdrawn the permission.
            }
        }
        onProviderDisabled("")
    }

    override fun onCancel(arguments: Any?) {
        sink = null
        last = null
        LocationManagerCompat.removeUpdates(manager, this)
    }

    override fun onLocationChanged(location: Location) {
        // A rough place from the networks does not replace a good one that is still fresh.
        val old = last
        if (old != null && age(old) < FRESH && location.accuracy > 2 * old.accuracy) return
        last = location
        sink?.success(listOf(location.latitude, location.longitude, location.accuracy.toDouble()))
    }

    override fun onProviderDisabled(provider: String) {
        if (providers.any { manager.isProviderEnabled(it) }) return
        last = null
        sink?.success(null)
    }

    private fun age(l: Location) = (SystemClock.elapsedRealtimeNanos() - l.elapsedRealtimeNanos) / 1_000_000

    private companion object {
        const val FRESH = 20_000L
    }
}
