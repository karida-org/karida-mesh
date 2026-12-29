package jp.karida.mesh

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.util.Log

/** TEST: what the permanent notification says about a recording. */
class TrackNote(val text: String, val paused: Boolean)

/** The permanent notification. Without it Android stops the app after a while. */
class KeepAliveService : Service() {
    companion object {
        private var running: KeepAliveService? = null

        /** What the service is needed for. */
        private var device = false
        var track: TrackNote? = null

        /** Remembered, because Android starts the service again without saying why. */
        fun setDevice(context: Context, on: Boolean) {
            device = on
            notes(context).edit().putBoolean("device", on).apply()
        }

        private fun notes(context: Context) = context.getSharedPreferences("keep", MODE_PRIVATE)

        /** Starts, changes or stops it. Returns null if it worked, otherwise the reason. */
        fun update(context: Context): String? = try {
            val service = Intent(context, KeepAliveService::class.java)
            val now = running
            when {
                !device && track == null -> {
                    context.stopService(service)
                    null
                }
                now != null -> now.show()
                Build.VERSION.SDK_INT >= 26 -> {
                    context.startForegroundService(service)
                    null
                }
                else -> {
                    context.startService(service)
                    null
                }
            }
        } catch (e: RuntimeException) {
            e.javaClass.simpleName
        }

        /** Does nothing if the service is not running. */
        fun showAgain() {
            running?.run { getSystemService(NotificationManager::class.java).notify(ID, notification()) }
        }

        private const val ID = 1
    }

    override fun onDestroy() {
        running = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        intent?.action?.let {
            (application as MeshApp).track.action(it)
            return START_STICKY
        }
        // Android closed the app and starts it again. A recording cannot go on
        // from here, the connection to the device can.
        if (intent == null) device = notes(this).getBoolean("device", false)
        if (!device && track == null) {
            stopSelf()
            return START_NOT_STICKY
        }
        if (show() != null) {
            stopSelf()
            return START_NOT_STICKY
        }
        running = this
        return START_STICKY
    }

    private fun show(): String? = try {
        if (Build.VERSION.SDK_INT >= 29) {
            var types = 0
            if (device) types = types or ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE
            if (track != null) types = types or ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION
            startForeground(ID, notification(), types)
        } else {
            startForeground(ID, notification())
        }
        null
    } catch (e: RuntimeException) {
        Log.w("KaridaMesh", "Foreground service refused", e)
        e.javaClass.simpleName
    }

    private fun notification(): Notification {
        val builder = if (Build.VERSION.SDK_INT >= 26) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel("keep", getString(R.string.keep_channel), NotificationManager.IMPORTANCE_LOW),
            )
            Notification.Builder(this, "keep")
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val open = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE,
        )
        return builder
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle("Karida Mesh")
            .setContentText(track?.text ?: getString(R.string.keep_text))
            .setContentIntent(open)
            .setOngoing(true)
            .apply {
                track?.let {
                    addAction(button(if (it.paused) "Continue" else "Pause"))
                    addAction(button("Finish"))
                }
            }
            .build()
    }

    private fun button(word: String) = Notification.Action.Builder(
        null,
        word,
        PendingIntent.getService(
            this, 0,
            Intent(this, KeepAliveService::class.java).setAction(word.lowercase()),
            PendingIntent.FLAG_IMMUTABLE,
        ),
    ).build()
}
