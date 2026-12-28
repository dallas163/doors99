package org.bip.doors99

import android.media.MediaPlayer
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val pool = SoundPool.Builder().setMaxStreams(5).build()
    private var theme: MediaPlayer? = null
    private var enabled = false
    private var foreground = false

    private fun syncMusic() {
        theme?.let {
            if (foreground && enabled) it.start()
            else if (it.isPlaying) it.pause()
        }
    }

    override fun configureFlutterEngine(engine: FlutterEngine) {
        super.configureFlutterEngine(engine)
        theme = MediaPlayer.create(this, R.raw.theme)?.apply {
            isLooping = true
            setVolume(.19f,.19f)
        }
        val sounds = mapOf("click" to R.raw.click,"retry" to R.raw.retry,"hint" to R.raw.hint,
            "door" to R.raw.door,"success" to R.raw.success).mapValues { pool.load(this,it.value,1) }
        MethodChannel(engine.dartExecutor.binaryMessenger,"bip").setMethodCallHandler { call,result ->
            if (call.method=="music") {
                enabled = call.arguments==true
                syncMusic()
            } else if (foreground) {
                sounds[call.method]?.let { pool.play(it,1f,1f,1,0,1f) }
            }
            result.success(null)
        }
    }
    override fun onResume() {
        super.onResume()
        foreground=true
        syncMusic()
    }
    override fun onPause() {
        foreground=false
        syncMusic()
        super.onPause()
    }
    override fun onDestroy() {
        theme?.release()
        theme=null
        pool.release()
        super.onDestroy()
    }
}
