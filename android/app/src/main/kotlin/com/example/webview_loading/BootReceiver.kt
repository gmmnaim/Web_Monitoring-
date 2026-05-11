package com.example.webview_loading

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import android.util.Log

class BootReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context?, intent: Intent?) {
        val safeContext = context ?: return

        when (intent?.action) {
            Intent.ACTION_BOOT_COMPLETED,
            Intent.ACTION_LOCKED_BOOT_COMPLETED,
            "android.intent.action.QUICKBOOT_POWERON",
            "com.htc.intent.action.QUICKBOOT_POWERON",
            "android.intent.action.ACTION_BOOT_COMPLETED"
            -> {
                Log.d("BootReceiver", "Device boot detected: ${intent.action}")

                try {
                    val serviceIntent = Intent(
                        safeContext,
                        AutoStartService::class.java,
                    ).apply {
                        putExtra(AutoStartService.EXTRA_BOOT_ACTION, intent.action)
                    }

                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        safeContext.startForegroundService(serviceIntent)
                    } else {
                        safeContext.startService(serviceIntent)
                    }
                } catch (e: Exception) {
                    Log.e("BootReceiver", "Failed to start service", e)
                }
            }
        }
    }
}
