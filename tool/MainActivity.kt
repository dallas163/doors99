package org.bip.doors99

import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val pool = SoundPool.Builder().setMaxStreams(4).build()
    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        val sounds = mapOf("click" to R.raw.click, "door" to R.raw.door, "success" to R.raw.success)
            .mapValues { pool.load(this, it.value, 1) }
        MethodChannel(engine.dartExecutor.binaryMessenger, "bip").setMethodCallHandler { call, result ->
            sounds[call.method]?.let { pool.play(it, 1f, 1f, 1, 0, 1f) }
            result.success(null)
        }
    }
    override fun onDestroy() {
        pool.release()
        super.onDestroy()
    }
}
