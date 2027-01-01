package jp.karida.mesh

import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import java.lang.ref.WeakReference

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        MeshApp.screen = WeakReference(this)
        // A screen the system restored still has the old tap.
        if (savedInstanceState == null) {
            MeshApp.isNewScreen = true
            // The answer to a question of the closed screen may never come.
            CameraQuestion.answered(this)
            // The map would show a "not allowed" nobody asked for, so this one is only dropped.
            MeshApp.locationAnswer = null
        }
        super.onCreate(savedInstanceState)
        keepPicture()
    }

    /**
     * Android takes a picture of the app when the user leaves it, and shows
     * that first when they come back. During a recording its time and distance
     * are old by then, so there is none.
     */
    fun keepPicture() {
        val keep = KeepAliveService.track == null
        if (Build.VERSION.SDK_INT < 33 || keep == keepsPicture) return
        keepsPicture = keep
        setRecentsScreenshotEnabled(keep)
    }

    /** Not known at first: Android can still have the answer of a screen it closed. */
    private var keepsPicture: Boolean? = null

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == CameraQuestion.REQUEST) CameraQuestion.answered(this)
        if (requestCode == 2) {
            // Also with an empty answer, when the question was interrupted.
            val answer = MeshApp.locationAnswer
            MeshApp.locationAnswer = null
            answer?.invoke()
        }
        // The service started before the answer, and Android then hides its notification for good.
        val at = permissions.indexOf(android.Manifest.permission.POST_NOTIFICATIONS)
        if (at >= 0 && grantResults.getOrNull(at) == PackageManager.PERMISSION_GRANTED) KeepAliveService.showAgain()
    }

    override fun getCachedEngineId() = MeshApp.ENGINE

    override fun shouldDestroyEngineWithHost() = false
}
