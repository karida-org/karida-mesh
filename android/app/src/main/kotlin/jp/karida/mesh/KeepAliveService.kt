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

/** What the permanent notification says about a recording. */
class TrackNote(val text: String, val paused: Boolean)

/**
 * The permanent notification, for the connection to the device and for the
 * recording of a track. Without it Android stops the app after a while.
 */
class KeepAliveService : Service() {
    companion object {
        private var running: KeepAliveService? = null

        /**
         * What it was started for, until it shows its notification. Android
         * closes the app if a service is stopped before that.
         */
        private var starting: Int? = null

        /** What the service is needed for. */
        private var device = false
        var track: TrackNote? = null
            set(value) {
                field = value
                (MeshApp.screen?.get() as? MainActivity)?.keepPicture()
            }

        /** Remembered, because Android starts the service again without saying what for. */
        fun setDevice(context: Context, on: Boolean) {
            device = on
            notes(context).edit().putBoolean("device", on).apply()
        }

        /** The types of the service that are needed now. */
        private fun types() =
            (if (device) ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE else 0) or
                (if (track != null) ServiceInfo.FOREGROUND_SERVICE_TYPE_LOCATION else 0)

        private fun notes(context: Context) = context.getSharedPreferences("keep", MODE_PRIVATE)

        /** Starts, changes or stops it. Returns null if it worked, otherwise the reason. */
        fun update(context: Context): String? = try {
            val service = Intent(context, KeepAliveService::class.java)
            val now = running
            when {
                // It looks by itself what is needed, as soon as it is there.
                starting != null -> null
                types() == 0 -> {
                    running = null
                    context.stopService(service)
                    null
                }
                now != null -> now.show(types())
                else -> {
                    starting = types()
                    val made =
                        if (Build.VERSION.SDK_INT >= 26) context.startForegroundService(service) else context.startService(service)
                    // Android can also say no without an error.
                    if (made != null) null else "NotStarted".also { starting = null }
                }
            }
        } catch (e: RuntimeException) {
            starting = null
            e.javaClass.simpleName
        }

        /** Does nothing if the service is not running. */
        fun showAgain() {
            running?.run { getSystemService(NotificationManager::class.java).notify(ID, notification()) }
        }

        private const val ID = 1
    }

    override fun onDestroy() {
        if (running === this) running = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        intent?.action?.let {
            (application as MeshApp).track.tell(it)
            // The app was closed since then, and the recording with it. A start that
            // is on its way must show its notification first.
            if (running == null && starting == null) stopSelf()
            return START_STICKY
        }
        // Android closed the app and starts it again. The connection to the
        // device can go on from here, a recording cannot.
        if (intent == null) device = notes(this).getBoolean("device", false)
        val promised = starting
        starting = null
        if (types() == 0) {
            // Not needed any more. Android still wants to see the notification.
            if (promised != null) show(promised)
            stopSelf()
            return START_NOT_STICKY
        }
        var refused = show(types())
        if (refused != null && track != null) {
            (application as MeshApp).track.tell("refused")
            track = null
            // The connection to the device can still go on.
            if (device) refused = show(types())
        }
        if (refused != null) {
            stopSelf()
            return START_NOT_STICKY
        }
        running = this
        return START_STICKY
    }

    private fun show(types: Int): String? = try {
        if (Build.VERSION.SDK_INT >= 29) {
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
        val note = track
        builder.setSmallIcon(R.drawable.ic_notification).setContentIntent(open).setOngoing(true)
        if (note == null) {
            builder.setContentTitle("Karida Mesh").setContentText(getString(R.string.keep_text))
        } else {
            builder
                .setContentTitle(getString(if (note.paused) R.string.track_paused else R.string.track_running))
                .setContentText(note.text)
                .addAction(if (note.paused) button(R.string.track_continue, "continue") else button(R.string.track_pause, "pause"))
                .addAction(button(R.string.track_finish, "finish"))
        }
        return builder.build()
    }

    private fun button(word: Int, action: String) = Notification.Action.Builder(
        null,
        getString(word),
        PendingIntent.getService(
            this, 0, Intent(this, KeepAliveService::class.java).setAction(action), PendingIntent.FLAG_IMMUTABLE,
        ),
    ).build()
}
