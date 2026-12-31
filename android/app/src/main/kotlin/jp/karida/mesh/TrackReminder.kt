package jp.karida.mesh

import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import androidx.core.app.NotificationCompat

/**
 * Tells the user after a restart of the phone or an update of the app that a
 * recording has stopped. Android calls this only while a recording runs, see
 * [watch]. It has its own small process: the rest of the app does not start,
 * and nothing asks for a position.
 */
class TrackReminder : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.action == Intent.ACTION_BOOT_COMPLETED || intent.action == Intent.ACTION_MY_PACKAGE_REPLACED) {
            show(context, true)
        }
    }

    companion object {
        private const val ID = 2

        /** Kept by Android, also over a restart and an update. */
        fun watch(context: Context, on: Boolean) = context.packageManager.setComponentEnabledSetting(
            ComponentName(context, TrackReminder::class.java),
            if (on) PackageManager.COMPONENT_ENABLED_STATE_ENABLED else PackageManager.COMPONENT_ENABLED_STATE_DISABLED,
            PackageManager.DONT_KILL_APP,
        )

        fun show(context: Context, on: Boolean) {
            val notes = context.getSystemService(NotificationManager::class.java)
            if (!on) return notes.cancel(ID)
            if (Build.VERSION.SDK_INT >= 26) {
                notes.createNotificationChannel(
                    NotificationChannel(
                        "track",
                        context.getString(R.string.track_stopped),
                        NotificationManager.IMPORTANCE_DEFAULT,
                    ),
                )
            }
            val open = PendingIntent.getActivity(
                context, 1, Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE,
            )
            notes.notify(
                ID,
                NotificationCompat.Builder(context, "track")
                    .setSmallIcon(R.drawable.ic_notification)
                    .setContentTitle(context.getString(R.string.track_stopped))
                    .setContentText(context.getString(R.string.track_stopped_text))
                    .setContentIntent(open)
                    .setAutoCancel(true)
                    .build(),
            )
        }
    }
}
