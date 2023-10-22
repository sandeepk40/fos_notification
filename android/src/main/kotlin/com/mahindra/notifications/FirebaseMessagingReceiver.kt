package com.mahindra.notifications

import android.app.ActivityManager
import android.app.ActivityManager.RunningAppProcessInfo
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.util.Log
import androidx.localbroadcastmanager.content.LocalBroadcastManager
import com.mahindra.notifications.NotificationsPlugin.Companion.ON_MESSAGE_RECEIVED

class FirebaseMessagingReceiver : BroadcastReceiver() {

    override fun onReceive(context: Context, intent: Intent) {
        Log.d(TAG, "Intent: $intent")
        sendMessageToFlutterApplication(context, intent)
    }

    private fun sendMessageToFlutterApplication(
            context: Context, intent: Intent) {
        val isApplicationInForeground = isApplicationInForeground(context)
        when {
            isApplicationInForeground -> {
                val onMessageReceivedIntent = Intent(ON_MESSAGE_RECEIVED)

                onMessageReceivedIntent.putExtras(intent.extras!!)

                LocalBroadcastManager.getInstance(context).sendBroadcast(onMessageReceivedIntent)
            }
        }
    }

    private fun isApplicationInForeground(context: Context): Boolean {
        val activityManager = context.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
        // This only shows processes for the current android app.
        val appProcesses = activityManager.runningAppProcesses
                ?: // If no processes are running, appProcesses are null, not an empty list.
                // The user's app is definitely not in the foreground if no processes are running.
                return false
        for (process in appProcesses) {
            // Importance is IMPORTANCE_SERVICE (not IMPORTANCE_FOREGROUND)
            //  - when app was terminated, or
            //  - when app is in the background, or
            //  - when screen is locked, including when app was in foreground.
            if (process.importance == RunningAppProcessInfo.IMPORTANCE_FOREGROUND) {
                // App is in the foreground
                return true
            }
        }
        return false
    }

    companion object {
        private val TAG = FirebaseMessagingReceiver::class.qualifiedName
    }
}
