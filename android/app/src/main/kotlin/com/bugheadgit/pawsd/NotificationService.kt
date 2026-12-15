package com.bugheadgit.pawsd

import android.app.Notification
import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Build
import android.service.notification.NotificationListenerService
import android.service.notification.NotificationListenerService.Ranking
import android.service.notification.NotificationListenerService.RankingMap
import android.service.notification.StatusBarNotification
import org.json.JSONObject

class NotificationService : NotificationListenerService() {

    private val seen = HashMap<String, Int>()
    private var receiverOn = false

    private val power = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            val prefs = Prefs.of(context)
            if (!prefs.enabled || !prefs.charging) return
            val plugged = intent.action == Intent.ACTION_POWER_CONNECTED
            val manager = context.getSystemService(Context.BATTERY_SERVICE) as BatteryManager
            val level = manager.getIntProperty(BatteryManager.BATTERY_PROPERTY_CAPACITY)
            val payload = JSONObject()
                .put("key", "power-" + System.currentTimeMillis())
                .put("kind", if (plugged) "charge" else "unplug")
                .put("app", "Battery")
                .put("title", if (plugged) "Charging" else "Unplugged")
                .put("body", "$level%")
                .put("icon", "")
            IslandController.post(context, payload, null)
        }
    }

    override fun onListenerConnected() {
        super.onListenerConnected()
        if (receiverOn) return
        val filter = IntentFilter().apply {
            addAction(Intent.ACTION_POWER_CONNECTED)
            addAction(Intent.ACTION_POWER_DISCONNECTED)
        }
        if (Build.VERSION.SDK_INT >= 33) {
            registerReceiver(power, filter, Context.RECEIVER_NOT_EXPORTED)
        } else {
            registerReceiver(power, filter)
        }
        receiverOn = true
    }

    override fun onListenerDisconnected() {
        stopPower()
        super.onListenerDisconnected()
    }

    override fun onDestroy() {
        stopPower()
        super.onDestroy()
    }

    private fun stopPower() {
        if (!receiverOn) return
        try {
            unregisterReceiver(power)
        } catch (e: Exception) {
        }
        receiverOn = false
    }

    override fun onNotificationRemoved(sbn: StatusBarNotification?) {
        if (sbn != null) seen.remove(sbn.key)
    }

    override fun onNotificationPosted(sbn: StatusBarNotification?, rankingMap: RankingMap?) {
        if (sbn == null) return
        val prefs = Prefs.of(this)
        if (!prefs.enabled) return
        if (sbn.packageName == packageName) return
        if (prefs.muted.contains(sbn.packageName)) return

        val n = sbn.notification
        if (n.flags and Notification.FLAG_ONGOING_EVENT != 0) return
        if (n.flags and Notification.FLAG_GROUP_SUMMARY != 0) return
        if (n.category == Notification.CATEGORY_PROGRESS) return

        val extras = n.extras
        if (extras.getInt(Notification.EXTRA_PROGRESS_MAX, 0) > 0) return

        if (rankingMap != null) {
            val ranking = Ranking()
            if (rankingMap.getRanking(sbn.key, ranking) &&
                ranking.importance < NotificationManager.IMPORTANCE_DEFAULT
            ) return
        }

        val title = extras.getCharSequence(Notification.EXTRA_TITLE)?.toString().orEmpty()
        val body = (extras.getCharSequence(Notification.EXTRA_BIG_TEXT)
            ?: extras.getCharSequence(Notification.EXTRA_TEXT))?.toString().orEmpty()
        if (title.isBlank() && body.isBlank()) return

        val signature = (title + "\u0000" + body).hashCode()
        if (seen[sbn.key] == signature) return
        if (seen.size > 200) seen.clear()
        seen[sbn.key] = signature

        val pm = packageManager
        val label = try {
            pm.getApplicationLabel(pm.getApplicationInfo(sbn.packageName, 0)).toString()
        } catch (e: Exception) {
            sbn.packageName
        }
        val icon = try {
            IconCodec.base64(pm.getApplicationIcon(sbn.packageName), 96)
        } catch (e: Exception) {
            ""
        }

        val payload = JSONObject()
            .put("key", sbn.key)
            .put("kind", "message")
            .put("app", label)
            .put("title", title)
            .put("body", body)
            .put("icon", icon)
        IslandController.post(applicationContext, payload, n.contentIntent)
    }
}
