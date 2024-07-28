package com.mahindra.notifications

import android.Manifest
import android.app.Activity
import android.app.Application
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.util.Log
import androidx.core.app.ActivityCompat
import androidx.core.content.ContextCompat
import androidx.localbroadcastmanager.content.LocalBroadcastManager
import com.google.android.gms.tasks.OnCompleteListener
import com.google.firebase.messaging.FirebaseMessaging
import com.google.firebase.messaging.RemoteMessage
import io.flutter.embedding.engine.plugins.FlutterPlugin
import io.flutter.embedding.engine.plugins.activity.ActivityAware
import io.flutter.embedding.engine.plugins.activity.ActivityPluginBinding
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.MethodCallHandler
import io.flutter.plugin.common.MethodChannel.Result
import io.flutter.plugin.common.PluginRegistry
import android.app.NotificationManager


/** NotificationsPlugin */
class NotificationsPlugin : FlutterPlugin, ActivityAware, MethodCallHandler, PluginRegistry.NewIntentListener,
    PluginRegistry.RequestPermissionsResultListener, BroadcastReceiver() {
    /// The MethodChannel that will the communication between Flutter and native Android
    ///
    /// This local reference serves to register the plugin with the Flutter Engine and unregister it
    /// when the Flutter Engine is detached from the Activity
    private var mainActivity: Activity? = null
    private lateinit var channel: MethodChannel
    private var applicationContext: Context? = null
    private var permissionRequestCode = 101
    private var permissionCompletion: ((String) -> Unit)? = null
    private var activityLifecycleCallbacks: Application.ActivityLifecycleCallbacks =
        object : Application.ActivityLifecycleCallbacks {
            override fun onActivityCreated(p0: Activity, p1: Bundle?) {
            }

            override fun onActivityStarted(p0: Activity) {
            }

            override fun onActivityResumed(activity: Activity) {
                //Added to clear notification tray on 10-07-24 by Vidya Parab
                if(activity != null) {
                    val notificationManager =
                        activity.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
                    notificationManager.cancelAll()
                }
            }

            override fun onActivityPaused(p0: Activity) {
            }

            override fun onActivityStopped(p0: Activity) {
            }

            override fun onActivitySaveInstanceState(p0: Activity, p1: Bundle) {
            }

            override fun onActivityDestroyed(p0: Activity) {
            }

        }

    override fun onAttachedToEngine(flutterPluginBinding: FlutterPlugin.FlutterPluginBinding) {
        channel = MethodChannel(flutterPluginBinding.binaryMessenger, "com.mahindra.mmfosl/notifications")
        channel.setMethodCallHandler(this)
        applicationContext = flutterPluginBinding.applicationContext

        val filter = IntentFilter()
        filter.addAction(ON_MESSAGE_RECEIVED)
        filter.addAction(ON_NEW_TOKEN)
        LocalBroadcastManager.getInstance(flutterPluginBinding.applicationContext)
            .registerReceiver(this, filter)
    }

    override fun onMethodCall(call: MethodCall, result: Result) {
        when (call.method) {
            "getPermissionStatus" -> {
                getPermissionStatus {
                    result.success(it)
                }
            }

            "requestForNotificationPermission" -> {
                requestForNotificationPermission {
                    result.success(it)
                }
            }

            "registerPushNotification" -> {
                registerPushNotification()
            }

            else -> {
                result.notImplemented()
            }
        }
    }

    override fun onDetachedFromEngine(binding: FlutterPlugin.FlutterPluginBinding) {
        LocalBroadcastManager.getInstance(binding.applicationContext).unregisterReceiver(this)
        channel.setMethodCallHandler(null)
    }

    override fun onAttachedToActivity(binding: ActivityPluginBinding) {
        Log.v(TAG, "ActivityAware#onAttachedToActivity called")
        val mainActivity = binding.activity
        this.mainActivity = mainActivity
        (applicationContext as Application).registerActivityLifecycleCallbacks(
            activityLifecycleCallbacks
        )
        binding.addOnNewIntentListener(this)
        binding.addRequestPermissionsResultListener(this)
    }

    override fun onDetachedFromActivityForConfigChanges() {
        
    }

    override fun onReattachedToActivityForConfigChanges(binding: ActivityPluginBinding) {
        
    }

    override fun onDetachedFromActivity() {
        Log.v(TAG, "ActivityAware#onDetachedFromActivity called")
        (applicationContext as Application).unregisterActivityLifecycleCallbacks(
            activityLifecycleCallbacks
        )
        mainActivity = null
    }

    override fun onNewIntent(intent: Intent): Boolean {
        if (intent.extras != null) {
            val pnsData = intentExtrasToPnsData(intent)
            channel.invokeMethod("didReceiveNotification", pnsData)
        }

        return true
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ): Boolean {
        if (requestCode == permissionRequestCode && grantResults.isNotEmpty()) {
            if (grantResults[0] == PackageManager.PERMISSION_DENIED) {
                this.permissionCompletion?.invoke("userDenied")
            } else {
                this.permissionCompletion?.invoke("authorized")
            }
        } else {
            this.permissionCompletion?.invoke("unknown")
        }
        this.permissionCompletion = null
        return true
    }

    private fun getPermissionStatus(completion: (String) -> Unit) {
        applicationContext?.let {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
                val permissionStatus = ContextCompat.checkSelfPermission(it, Manifest.permission.POST_NOTIFICATIONS)
                if (permissionStatus == PackageManager.PERMISSION_DENIED) {
                    completion("userDenied")
                    return
                } else {
                    completion("authorized")
                    return
                }
            } else {
                completion("authorized")
                return
            }
        }
        completion("unknown")
        return
    }

    private fun requestForNotificationPermission(completion: (String) -> Unit) {
        // This is only necessary for API level >= 33 (TIRAMISU)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            if (applicationContext?.let {
                    ContextCompat.checkSelfPermission(
                        it,
                        Manifest.permission.POST_NOTIFICATIONS
                    )
                } ==
                PackageManager.PERMISSION_GRANTED
            ) {
                completion("authorized")// FCM SDK (and your app) can post notifications.
            } else {
                // Directly ask for the permission
                this.permissionCompletion = completion
                mainActivity?.let {
                    ActivityCompat.requestPermissions(
                        it,
                        arrayOf(Manifest.permission.POST_NOTIFICATIONS), permissionRequestCode
                    )

                }
                return
            }

        } else {
            completion("authorized")
        }
    }

    private fun registerPushNotification() {
        FirebaseMessaging.getInstance().token.addOnCompleteListener(OnCompleteListener { task ->
            if (!task.isSuccessful) {
                Log.w(TAG, "Fetching FCM registration token failed", task.exception)
                return@OnCompleteListener
            }

            // Get new FCM registration token
            val token = task.result
            channel.invokeMethod("didRegisterWithDeviceToken", token);
        })
    }

    override fun onReceive(context: Context, intent: Intent) {
        val pnsData = intentExtrasToPnsData(intent)
        if (intent.action == ON_MESSAGE_RECEIVED) {
            channel.invokeMethod("didReceiveNotification", pnsData)
        } else if (intent.action == ON_NEW_TOKEN) {
            channel.invokeMethod("didRegisterWithDeviceToken", intent.getStringExtra(FCM_TOKEN_EXTRA))
        }
    }

    companion object {
        const val TAG = "NotificationsPlugin"
        const val ON_MESSAGE_RECEIVED = "ON_MESSAGE_RECEIVED"
        const val ON_NEW_TOKEN = "ON_NEW_TOKEN"
        const val FCM_TOKEN_EXTRA = "fcm_token"

        internal fun intentExtrasToPnsData(intent: Intent): Map<String, Any?> {
            return try {
                val remoteMessage = RemoteMessage(intent.extras)
                mapOf(
                    "data" to remoteMessage.data,
                    "title" to remoteMessage.notification?.title,
                    "body" to remoteMessage.notification?.body
                )
            } catch (e: Exception) {
                emptyMap()
            }
        }
    }
}

/*
 case "getPermissionStatus":
            getPermissionStatus { value in
                result(value)
            }
        case "requestForNotificationPermission":
            requestForNotificationPermission { value in
                result(value)
            }
        case "registerPushNotification":
            registerPushNotification()
        case "isRegisteredForNotifications":
            result(isRegisteredForNotifications())
        default:
            result(FlutterMethodNotImplemented)
        }
 */
