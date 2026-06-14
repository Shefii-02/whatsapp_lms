package in.univexa.app

import io.flutter.embedding.android.FlutterActivity
import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.Bundle
import android.app.Notification
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

//class MainActivity : FlutterActivity()
import io.flutter.embedding.android.FlutterFragmentActivity

class MainActivity: FlutterFragmentActivity()

//class MainActivity : FlutterFragmentActivity(){
//
//    // Optional: MethodChannel to call Kotlin from Flutter (e.g. stop ringtone, check battery)
//    private val CHANNEL = "in.univexa.app/alerts"
//
//    override fun onCreate(savedInstanceState: Bundle?) {
//        super.onCreate(savedInstanceState)
//        createNotificationChannels()
//    }
//
//    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
//        super.configureFlutterEngine(flutterEngine)
//
//        // MethodChannel — Flutter can call Kotlin native methods
//        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
//            .setMethodCallHandler { call, result ->
//                when (call.method) {
//                    "getBatteryLevel" -> {
//                        val batteryLevel = getBatteryLevel()
//                        if (batteryLevel != -1) result.success(batteryLevel)
//                        else result.error("UNAVAILABLE", "Battery level not available.", null)
//                    }
//                    else -> result.notImplemented()
//                }
//            }
//    }
//
//    // ─────────────────────────────────────────────────────────────
//    // Create ALL notification channels here
//    // Must be done before any notification is shown (Android 8+)
//    // ─────────────────────────────────────────────────────────────
//    private fun createNotificationChannels() {
//        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
//
//            val notificationManager =
//                getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
//
//            // ── Channel 1: Class Alert (high priority, ring + vibrate) ──
//            val classAlertSound = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_RINGTONE)
//
//            val classAlertAudioAttr = AudioAttributes.Builder()
//                .setUsage(AudioAttributes.USAGE_NOTIFICATION_RINGTONE)
//                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
//                .build()
//
//            val classAlertChannel = NotificationChannel(
//                "class_alert_channel",           // must match FCM payload channelId
//                "Class Alerts",                  // shown in phone Settings → Notifications
//                NotificationManager.IMPORTANCE_HIGH
//            ).apply {
//                description          = "Alerts sent 5 minutes before a class starts"
//                enableVibration(true)
//                vibrationPattern     = longArrayOf(0, 600, 200, 600, 200, 600)
//                enableLights(true)
//                lightColor           = android.graphics.Color.BLUE
//                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
//                setSound(classAlertSound, classAlertAudioAttr)
//                setShowBadge(true)
//            }
//
//            // ── Channel 2: Ring Alert (1-to-1 alert between users) ──
//            val ringAlertChannel = NotificationChannel(
//                "ring_alert_channel",
//                "Ring Alerts",
//                NotificationManager.IMPORTANCE_HIGH
//            ).apply {
//                description          = "Incoming ring alerts from another user"
//                enableVibration(true)
//                vibrationPattern     = longArrayOf(0, 500, 300, 500, 300, 500)
//                enableLights(true)
//                lightColor           = android.graphics.Color.RED
//                lockscreenVisibility = Notification.VISIBILITY_PUBLIC
//                setSound(classAlertSound, classAlertAudioAttr)
//                setShowBadge(true)
//            }
//
//            // ── Channel 3: General / silent notifications ──
//            val generalChannel = NotificationChannel(
//                "general_channel",
//                "General Notifications",
//                NotificationManager.IMPORTANCE_DEFAULT
//            ).apply {
//                description = "General app notifications"
//                setShowBadge(true)
//            }
//
//            // Register all channels
//            notificationManager.createNotificationChannel(classAlertChannel)
//            notificationManager.createNotificationChannel(ringAlertChannel)
//            notificationManager.createNotificationChannel(generalChannel)
//        }
//    }
//
//    // ─────────────────────────────────────────────────────────────
//    // Helper: battery level (used by MethodChannel example above)
//    // ─────────────────────────────────────────────────────────────
//    private fun getBatteryLevel(): Int {
//        return try {
//            val batteryManager =
//                getSystemService(Context.BATTERY_SERVICE) as android.os.BatteryManager
//            batteryManager.getIntProperty(android.os.BatteryManager.BATTERY_PROPERTY_CAPACITY)
//        } catch (e: Exception) {
//            -1
//        }
//    }
//}