package com.example.nal_sarovar_kiosk

import android.media.MediaPlayer
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var player: MediaPlayer? = null
    private var channel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val prefs = getSharedPreferences("kiosk", MODE_PRIVATE)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kiosk/prefs")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getLight" -> result.success(prefs.getBoolean("light", false))
                    "isLowEnd" -> {
                        val am = getSystemService(ACTIVITY_SERVICE) as android.app.ActivityManager
                        val info = android.app.ActivityManager.MemoryInfo()
                        am.getMemoryInfo(info)
                        // A 4 GB phone reports about 3.5 to 3.9 GB.
                        // Also when the phone is nearly out of storage (under 2 GB free).
                        val free = android.os.StatFs(filesDir.path).availableBytes
                        result.success(
                            am.isLowRamDevice || info.totalMem < 4_700_000_000L || free < 2_000_000_000L
                        )
                    }
                    "setLight" -> {
                        prefs.edit().putBoolean("light", call.arguments as Boolean).apply()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "kiosk/audio")
        channel = ch
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> {
                    try {
                        stopCall()
                        val fd = assets.openFd(call.arguments as String)
                        val mp = MediaPlayer()
                        mp.setDataSource(fd.fileDescriptor, fd.startOffset, fd.length)
                        fd.close()
                        mp.setOnCompletionListener {
                            stopCall()
                            ch.invokeMethod("completed", null)
                        }
                        mp.prepare()
                        mp.start()
                        player = mp
                        result.success(null)
                    } catch (e: Exception) {
                        stopCall()
                        result.error("play", e.message, null)
                    }
                }
                "stop" -> {
                    stopCall()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun stopCall() {
        player?.release()
        player = null
    }

    override fun onStop() {
        if (player != null) {
            stopCall()
            channel?.invokeMethod("completed", null)
        }
        super.onStop()
    }

    override fun onDestroy() {
        stopCall()
        super.onDestroy()
    }
}
