package com.example.nbfc1

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.app.PendingIntent
import android.util.Log
import androidx.core.app.NotificationCompat
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import io.flutter.embedding.engine.FlutterEngineCache
import io.flutter.plugin.common.MethodChannel

class LiveActivityMessagingService : FirebaseMessagingService() {
    companion object {
        const val DEFAULT_CHANNEL_ID = "mehery_live_channel"
        const val DEFAULT_NOTIFICATION_ID = 9101

        fun trackNotificationEvent(context: Context, token: String, event: String, ctaId: String? = null) {
            val intent = Intent("MESEND_NOTIFICATION_EVENT")
            intent.putExtra("token", token)
            intent.putExtra("event", event)
            if (ctaId != null) intent.putExtra("ctaId", ctaId)
            context.sendBroadcast(intent)
        }
    }

    override fun onMessageReceived(remoteMessage: RemoteMessage) {
        Log.d("LiveActivityMessaging", "Message data payload: ${remoteMessage.data}")
        ensureNotificationChannel()

        try {
            val flutterEngine = FlutterEngineCache.getInstance().get(packageName)
                ?: FlutterEngineCache.getInstance().get("default")
            flutterEngine?.let {
                MethodChannel(it.dartExecutor.binaryMessenger, "pushapp/methods")
                    .invokeMethod("ping", null)
            }
        } catch (e: Exception) {
            Log.e("LiveActivityMessaging", "Failed to invoke ping", e)
        }

        val notificationManager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val title = remoteMessage.data["title"] ?: remoteMessage.notification?.title ?: "Notification"
        val body = remoteMessage.data["body"] ?: remoteMessage.notification?.body ?: "You have a new message"
        val clickToken = remoteMessage.data["click_token"]

        val openIntent = Intent(this, CTATrackingActivity::class.java).apply {
            putExtra("click_token", clickToken)
            putExtra("notification_id", System.currentTimeMillis().toInt())
        }
        val pendingIntent = PendingIntent.getActivity(
            this,
            0,
            openIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val notification = NotificationCompat.Builder(this, DEFAULT_CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setAutoCancel(true)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setContentIntent(pendingIntent)
            .build()

        notificationManager.notify(System.currentTimeMillis().toInt(), notification)
    }

    override fun onNewToken(token: String) {
        Log.d("LiveActivityMessaging", "Refreshed FCM token: $token")
    }

    private fun ensureNotificationChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val channel = NotificationChannel(
            DEFAULT_CHANNEL_ID,
            "Mehery Live Notifications",
            NotificationManager.IMPORTANCE_HIGH
        )
        manager.createNotificationChannel(channel)
    }
}
