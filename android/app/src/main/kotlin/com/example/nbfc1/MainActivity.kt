package com.example.nbfc1

import android.app.NotificationManager
import android.content.Context
import android.os.Build
import androidx.core.app.NotificationCompat
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val channelName = "com.mehery.admin/live_activity"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MesendEventChannel(this).register(
            EventChannel(
                flutterEngine.dartExecutor.binaryMessenger,
                "mesend_event_channel"
            )
        )

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "showLiveActivity" -> {
                        showLiveActivity(call.arguments as? Map<*, *> ?: emptyMap<Any, Any>())
                        result.success(true)
                    }
                    "endLiveActivity" -> {
                        endLiveActivity(call.arguments as? String ?: "")
                        result.success(true)
                    }
                    "testImageNotification" -> {
                        result.success(true)
                    }
                    "testImageLoading" -> {
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun showLiveActivity(args: Map<*, *>) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val title = args["title"]?.toString() ?: "Live Update"
        val message = args["message"]?.toString() ?: "Status updated"

        val builder = NotificationCompat.Builder(this, LiveActivityMessagingService.DEFAULT_CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(message)
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setAutoCancel(true)

        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(LiveActivityMessagingService.DEFAULT_NOTIFICATION_ID, builder.build())
    }

    private fun endLiveActivity(activityId: String) {
        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.cancel(LiveActivityMessagingService.DEFAULT_NOTIFICATION_ID)
    }
}
