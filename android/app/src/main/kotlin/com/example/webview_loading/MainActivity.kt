package com.example.webview_loading

import android.os.Bundle
import android.os.Handler
import android.os.Looper
import android.view.KeyEvent
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val handler = Handler(Looper.getMainLooper())
    private val remoteChannelName = "webview_loading/remote"
    private var remoteChannel: MethodChannel? = null
    private var settingsRunnable: Runnable? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        remoteChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            remoteChannelName,
        )
    }

    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        if (isSettingsKey(event.keyCode)) {
            when (event.action) {
                KeyEvent.ACTION_DOWN -> {
                    if (settingsRunnable == null) {
                        settingsRunnable = Runnable {
                            remoteChannel?.invokeMethod("openSettings", null)
                            settingsRunnable = null
                        }
                        handler.postDelayed(settingsRunnable!!, 2000L)
                    }
                }
                KeyEvent.ACTION_UP -> {
                    settingsRunnable?.let(handler::removeCallbacks)
                    settingsRunnable = null
                }
            }
        }

        return super.dispatchKeyEvent(event)
    }

    override fun onDestroy() {
        settingsRunnable?.let(handler::removeCallbacks)
        settingsRunnable = null
        remoteChannel = null
        super.onDestroy()
    }

    private fun isSettingsKey(keyCode: Int): Boolean {
        return keyCode == KeyEvent.KEYCODE_DPAD_CENTER ||
            keyCode == KeyEvent.KEYCODE_ENTER ||
            keyCode == KeyEvent.KEYCODE_NUMPAD_ENTER ||
            keyCode == KeyEvent.KEYCODE_BUTTON_A
    }
}
