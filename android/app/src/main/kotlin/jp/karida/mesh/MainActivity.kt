package jp.karida.mesh

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import java.lang.ref.WeakReference

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        MeshApp.screen = WeakReference(this)
        super.onCreate(savedInstanceState)
    }

    override fun getCachedEngineId() = MeshApp.ENGINE

    override fun shouldDestroyEngineWithHost() = false
}
