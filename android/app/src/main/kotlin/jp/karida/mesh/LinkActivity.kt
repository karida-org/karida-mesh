package jp.karida.mesh

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle

/**
 * Gets a tapped invitation, hands it over and is gone. The screen of the app
 * never sees it: Android would open a second screen next to the one that is
 * there, and keep the key in the list of recent apps.
 */
class LinkActivity : Activity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        intent?.takeIf { it.action == Intent.ACTION_VIEW }?.data?.takeIf(::isInvitation)?.let {
            MeshApp.openLink(it.toString())
        }
        // The same as a tap on the icon of the app.
        packageManager.getLaunchIntentForPackage(packageName)?.let(::startActivity)
        finish()
    }

    /** Every app on the phone can start this with anything. What is in the link is checked in the Dart code. */
    private fun isInvitation(link: Uri) =
        link.scheme == "https" && link.host.equals("karida.jp", ignoreCase = true) &&
            link.path?.trimEnd('/') == "/join" && link.toString().length <= LONGEST

    private companion object {
        const val LONGEST = 5000
    }
}
