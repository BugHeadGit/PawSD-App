package com.bugheadgit.pawsd

import android.content.ActivityNotFoundException
import android.content.ComponentName
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pawsd/native")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "settings" -> result.success(Prefs.of(this).toMap())
                    "save" -> {
                        Prefs.of(this).merge(call.arguments as Map<*, *>)
                        result.success(null)
                    }
                    "access" -> result.success(
                        hashMapOf(
                            "listener" to listenerEnabled(),
                            "overlay" to Settings.canDrawOverlays(this)
                        )
                    )
                    "preview" -> {
                        if (Settings.canDrawOverlays(this)) {
                            IslandController.preview(applicationContext)
                            result.success(true)
                        } else {
                            result.success(false)
                        }
                    }
                    "openListener" -> {
                        launch(Intent(Settings.ACTION_NOTIFICATION_LISTENER_SETTINGS))
                        result.success(null)
                    }
                    "openOverlay" -> {
                        launch(
                            Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            )
                        )
                        result.success(null)
                    }
                    "openAppInfo" -> {
                        launch(
                            Intent(
                                Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                                Uri.parse("package:$packageName")
                            )
                        )
                        result.success(null)
                    }
                    "openUrl" -> {
                        launch(Intent(Intent.ACTION_VIEW, Uri.parse(call.arguments as String)))
                        result.success(null)
                    }
                    "apps" -> loadApps(result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun launch(intent: Intent) {
        try {
            startActivity(intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        } catch (e: ActivityNotFoundException) {
        }
    }

    private fun listenerEnabled(): Boolean {
        val flat = Settings.Secure.getString(contentResolver, "enabled_notification_listeners")
            ?: return false
        return flat.split(":").any {
            ComponentName.unflattenFromString(it)?.packageName == packageName
        }
    }

    private fun loadApps(result: MethodChannel.Result) {
        Thread {
            val pm = packageManager
            val probe = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
            val entries = pm.queryIntentActivities(probe, 0)
                .map { it.activityInfo.packageName }
                .distinct()
                .filter { it != packageName }
                .mapNotNull { pkg ->
                    try {
                        val info = pm.getApplicationInfo(pkg, 0)
                        hashMapOf<String, Any?>(
                            "pkg" to pkg,
                            "label" to pm.getApplicationLabel(info).toString(),
                            "icon" to IconCodec.png(pm.getApplicationIcon(pkg), 72)
                        )
                    } catch (e: Exception) {
                        null
                    }
                }
                .sortedBy { (it["label"] as String).lowercase() }
            runOnUiThread { result.success(entries) }
        }.start()
    }
}
