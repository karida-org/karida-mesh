package jp.karida.mesh

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import io.flutter.plugin.common.MethodChannel

/**
 * Whether the app may use the camera. The scanner package could ask too, but
 * after a "no" it asks again each time the screen comes back.
 */
object CameraQuestion {
    const val REQUEST = 3
    private val waiting = mutableListOf<MethodChannel.Result>()

    /** Answers true or false, and with [ask] first asks the user. */
    fun answer(context: Context, ask: Boolean, result: MethodChannel.Result) {
        val activity = MeshApp.screen?.get()
        if (allowed(context) || !ask || activity == null) return result.success(allowed(context))
        waiting += result
        if (waiting.size == 1) activity.requestPermissions(arrayOf(Manifest.permission.CAMERA), REQUEST)
    }

    /** Also called when the question was interrupted. */
    fun answered(context: Context) {
        val all = waiting.toList()
        waiting.clear()
        all.forEach { it.success(allowed(context)) }
    }

    private fun allowed(context: Context) =
        context.checkSelfPermission(Manifest.permission.CAMERA) == PackageManager.PERMISSION_GRANTED
}
