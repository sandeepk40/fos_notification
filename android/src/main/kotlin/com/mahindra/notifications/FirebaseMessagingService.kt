package com.mahindra.notifications
import android.content.Intent
import android.util.Log
import androidx.localbroadcastmanager.content.LocalBroadcastManager
import com.google.firebase.messaging.FirebaseMessagingService
import com.google.firebase.messaging.RemoteMessage
import com.mahindra.notifications.NotificationsPlugin.Companion.FCM_TOKEN_EXTRA
import com.mahindra.notifications.NotificationsPlugin.Companion.ON_NEW_TOKEN

class FirebaseMessagingService : FirebaseMessagingService() {
    override fun onMessageReceived(remoteMessage: RemoteMessage) {
        // Not getting messages here? See why this may be: https://goo.gl/39bRNJ
    }
    // [START on_new_token]
    /**
     * Called if the FCM registration token is updated. This may occur if the security of
     * the previous token had been compromised. Note that this is called when the
     * FCM registration token is initially generated so this is where you would retrieve the token.
     */
    override fun onNewToken(token: String) {
        Log.d(TAG, "Refreshed token: $token")
        val intent = Intent(ON_NEW_TOKEN)
        intent.putExtra(FCM_TOKEN_EXTRA, token)
        LocalBroadcastManager.getInstance(applicationContext).sendBroadcast(intent)
    }
    companion object {
        private const val TAG = "FirebaseMsgService"
    }
}
