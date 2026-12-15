package com.bugheadgit.pawsd

import android.annotation.SuppressLint
import android.app.PendingIntent
import android.content.Context
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.view.Gravity
import android.view.View
import android.view.WindowManager
import android.webkit.JavascriptInterface
import android.webkit.WebView
import android.webkit.WebViewClient
import org.json.JSONObject
import kotlin.math.ceil

object IslandController {

    private const val PAGE = "file:///android_asset/island/index.html"
    private const val FLAGS = WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
        WindowManager.LayoutParams.FLAG_NOT_TOUCH_MODAL or
        WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN or
        WindowManager.LayoutParams.FLAG_LAYOUT_NO_LIMITS

    private val main = Handler(Looper.getMainLooper())
    private val backlog = ArrayList<String>()
    private val intents = LinkedHashMap<String, PendingIntent>()

    private var context: Context? = null
    private var view: WebView? = null
    private var params: WindowManager.LayoutParams? = null
    private var attached = false
    private var loaded = false
    private var inflight = 0

    private val watchdog = Runnable {
        inflight = 0
        detach()
    }

    fun post(app: Context, payload: JSONObject, intent: PendingIntent?) {
        val appContext = app.applicationContext
        main.post {
            if (!Settings.canDrawOverlays(appContext)) return@post
            context = appContext
            val prefs = Prefs.of(appContext)
            ensureView(appContext)
            attach(appContext, prefs)
            if (intent != null) {
                intents[payload.optString("key")] = intent
                while (intents.size > 20) intents.remove(intents.keys.first())
            }
            inflight++
            val config = JSONObject()
                .put("scale", prefs.scale.toDouble())
                .put("duration", prefs.duration * 1000)
                .put("hideBody", prefs.hideBody)
                .put("screenW", screenDp(appContext))
            val script = "PawIsland.push($payload, $config);"
            if (loaded) view?.evaluateJavascript(script, null) else backlog.add(script)
            arm()
        }
    }

    fun preview(app: Context) {
        val appContext = app.applicationContext
        val icon = try {
            IconCodec.base64(appContext.packageManager.getApplicationIcon(appContext.packageName), 96)
        } catch (e: Exception) {
            ""
        }
        val payload = JSONObject()
            .put("key", "preview-" + System.currentTimeMillis())
            .put("kind", "message")
            .put("app", "PawSD")
            .put("title", "Preview")
            .put("body", "This is how a notification will look on your island.")
            .put("icon", icon)
        post(appContext, payload, null)
    }

    @SuppressLint("SetJavaScriptEnabled")
    private fun ensureView(app: Context) {
        if (view != null) return
        val web = WebView(app)
        web.setBackgroundColor(Color.TRANSPARENT)
        web.isVerticalScrollBarEnabled = false
        web.isHorizontalScrollBarEnabled = false
        web.overScrollMode = View.OVER_SCROLL_NEVER
        web.settings.javaScriptEnabled = true
        web.settings.textZoom = 100
        web.settings.setSupportZoom(false)
        web.webViewClient = WebViewClient()
        web.addJavascriptInterface(Bridge, "PawBridge")
        web.loadUrl(PAGE)
        view = web
    }

    @Suppress("DEPRECATION")
    private fun attach(app: Context, prefs: Prefs) {
        val web = view ?: return
        if (attached) return
        val density = app.resources.displayMetrics.density
        val type = if (Build.VERSION.SDK_INT >= 26) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            WindowManager.LayoutParams.TYPE_PHONE
        }
        val p = WindowManager.LayoutParams(
            (160 * prefs.scale * density).toInt(),
            (36 * prefs.scale * density).toInt(),
            type,
            FLAGS,
            PixelFormat.TRANSLUCENT
        )
        p.gravity = Gravity.TOP or Gravity.START
        if (Build.VERSION.SDK_INT >= 28) {
            p.layoutInDisplayCutoutMode =
                WindowManager.LayoutParams.LAYOUT_IN_DISPLAY_CUTOUT_MODE_SHORT_EDGES
        }
        params = p
        place(app, prefs)
        try {
            windowManager(app).addView(web, p)
            attached = true
        } catch (e: Exception) {
            attached = false
        }
    }

    private fun detach() {
        main.removeCallbacks(watchdog)
        val app = context ?: return
        val web = view ?: return
        if (!attached) return
        try {
            windowManager(app).removeViewImmediate(web)
        } catch (e: Exception) {
        }
        attached = false
    }

    private fun arm() {
        main.removeCallbacks(watchdog)
        if (inflight > 0) main.postDelayed(watchdog, inflight * 15000L + 5000L)
    }

    private fun place(app: Context, prefs: Prefs) {
        val p = params ?: return
        val dm = app.resources.displayMetrics
        val free = (dm.widthPixels - p.width).coerceAtLeast(0) / 2f
        p.x = (free * (1f + prefs.posX)).toInt()
        p.y = (prefs.posY * dm.density).toInt()
    }

    private fun screenDp(app: Context): Double {
        val dm = app.resources.displayMetrics
        return (dm.widthPixels / dm.density).toDouble()
    }

    private fun windowManager(app: Context): WindowManager =
        app.getSystemService(Context.WINDOW_SERVICE) as WindowManager

    private object Bridge {

        @JavascriptInterface
        fun ready() {
            main.post {
                loaded = true
                backlog.forEach { view?.evaluateJavascript(it, null) }
                backlog.clear()
            }
        }

        @JavascriptInterface
        fun resize(width: Double, height: Double) {
            main.post {
                val app = context ?: return@post
                val p = params ?: return@post
                val density = app.resources.displayMetrics.density
                p.width = ceil(width * density).toInt()
                p.height = ceil(height * density).toInt()
                place(app, Prefs.of(app))
                val web = view
                if (attached && web != null) {
                    try {
                        windowManager(app).updateViewLayout(web, p)
                    } catch (e: Exception) {
                    }
                }
            }
        }

        @JavascriptInterface
        fun open(key: String) {
            main.post {
                try {
                    intents[key]?.send()
                } catch (e: Exception) {
                }
            }
        }

        @JavascriptInterface
        fun finished() {
            main.post {
                inflight = (inflight - 1).coerceAtLeast(0)
                if (inflight == 0) detach() else arm()
            }
        }
    }
}
