package com.example.webview_loading

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log

class AutoStartService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private val channelId = "AutoStartServiceChannel"
    private val notificationId = 1001
    private var pendingLaunch: Runnable? = null

    override fun onCreate() {
        super.onCreate()

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            createNotificationChannel()
            startForeground(notificationId, createNotification())
        }
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        scheduleLaunch(intent?.getStringExtra(EXTRA_BOOT_ACTION))
        return START_NOT_STICKY
    }

    override fun onBind(intent: Intent?): IBinder? {
        return null
    }

    override fun onDestroy() {
        pendingLaunch?.let(handler::removeCallbacks)
        pendingLaunch = null
        super.onDestroy()
    }

    private fun scheduleLaunch(bootAction: String?) {
        pendingLaunch?.let(handler::removeCallbacks)

        val delay = when (bootAction) {
            "android.intent.action.QUICKBOOT_POWERON",
            "com.htc.intent.action.QUICKBOOT_POWERON"
            -> 8000L
            Intent.ACTION_LOCKED_BOOT_COMPLETED -> 9000L
            else -> 5000L
        }

        pendingLaunch = Runnable {
            try {
                startActivity(createLaunchIntent(this))
                Log.d("AutoStartService", "MainActivity launched successfully")
            } catch (e: Exception) {
                Log.e("AutoStartService", "Failed to launch MainActivity", e)
            } finally {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                    stopForeground(STOP_FOREGROUND_REMOVE)
                } else {
                    @Suppress("DEPRECATION")
                    stopForeground(true)
                }
                stopSelf()
            }
        }

        handler.postDelayed(pendingLaunch!!, delay)
    }

    private fun createLaunchIntent(context: Context): Intent {
        return context.packageManager.getLaunchIntentForPackage(context.packageName)
            ?.apply {
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                )
                putExtra("AUTO_START", true)
            }
            ?: Intent(context, MainActivity::class.java).apply {
                addFlags(
                    Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP or
                        Intent.FLAG_ACTIVITY_SINGLE_TOP,
                )
                putExtra("AUTO_START", true)
            }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val serviceChannel = NotificationChannel(
                channelId,
                "Auto Start Service",
                NotificationManager.IMPORTANCE_LOW,
            ).apply {
                description = "Starts the TV web launcher after device boot"
            }

            val manager = getSystemService(NotificationManager::class.java)
            manager.createNotificationChannel(serviceChannel)
        }
    }

    private fun createNotification(): Notification {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, channelId)
                .setContentTitle("TV Web Launcher")
                .setContentText("Preparing web view after device boot")
                .setSmallIcon(android.R.drawable.ic_menu_view)
                .build()
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
                .setContentTitle("TV Web Launcher")
                .setContentText("Preparing web view after device boot")
                .setSmallIcon(android.R.drawable.ic_menu_view)
                .build()
        }
    }

    companion object {
        const val EXTRA_BOOT_ACTION = "boot_action"
    }
}
