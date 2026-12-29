package jp.karida.mesh

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.util.Log

/** The permanent notification. Without it Android stops the app after a while. */
class KeepAliveService : Service() {
    companion object {
        private var running: KeepAliveService? = null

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
        try {
            if (Build.VERSION.SDK_INT >= 29) {
                startForeground(ID, notification(), ServiceInfo.FOREGROUND_SERVICE_TYPE_CONNECTED_DEVICE)
            } else {
                startForeground(ID, notification())
            }
        } catch (e: RuntimeException) {
            Log.w("KaridaMesh", "Foreground service refused", e)
            stopSelf()
            return START_NOT_STICKY
        }
        running = this
        return START_STICKY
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
            .setContentText(getString(R.string.keep_text))
            .setContentIntent(open)
            .setOngoing(true)
            .build()
    }
}
