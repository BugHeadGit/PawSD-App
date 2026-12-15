package com.bugheadgit.pawsd

import android.content.Context
import android.content.SharedPreferences

class Prefs private constructor(private val sp: SharedPreferences) {

    val onboarded: Boolean get() = sp.getBoolean("onboarded", false)
    val enabled: Boolean get() = sp.getBoolean("enabled", true)
    val posX: Float get() = sp.getFloat("posX", 0f)
    val posY: Float get() = sp.getFloat("posY", 12f)
    val duration: Int get() = sp.getInt("duration", 5)
    val scale: Float get() = sp.getFloat("scale", 1f)
    val hideBody: Boolean get() = sp.getBoolean("hideBody", false)
    val charging: Boolean get() = sp.getBoolean("charging", true)
    val muted: Set<String> get() = sp.getStringSet("muted", emptySet())?.toSet() ?: emptySet()

    fun toMap(): HashMap<String, Any?> = hashMapOf(
        "onboarded" to onboarded,
        "enabled" to enabled,
        "posX" to posX.toDouble(),
        "posY" to posY.toDouble(),
        "duration" to duration,
        "scale" to scale.toDouble(),
        "hideBody" to hideBody,
        "charging" to charging,
        "muted" to muted.toList()
    )

    fun merge(map: Map<*, *>) {
        val e = sp.edit()
        (map["onboarded"] as? Boolean)?.let { e.putBoolean("onboarded", it) }
        (map["enabled"] as? Boolean)?.let { e.putBoolean("enabled", it) }
        (map["posX"] as? Number)?.let { e.putFloat("posX", it.toFloat().coerceIn(-1f, 1f)) }
        (map["posY"] as? Number)?.let { e.putFloat("posY", it.toFloat().coerceIn(0f, 400f)) }
        (map["duration"] as? Number)?.let { e.putInt("duration", it.toInt().coerceIn(2, 10)) }
        (map["scale"] as? Number)?.let { e.putFloat("scale", it.toFloat().coerceIn(0.8f, 1.25f)) }
        (map["hideBody"] as? Boolean)?.let { e.putBoolean("hideBody", it) }
        (map["charging"] as? Boolean)?.let { e.putBoolean("charging", it) }
        (map["muted"] as? List<*>)?.let { list ->
            e.putStringSet("muted", list.map { it.toString() }.toSet())
        }
        e.apply()
    }

    companion object {
        fun of(context: Context): Prefs =
            Prefs(context.applicationContext.getSharedPreferences("pawsd", Context.MODE_PRIVATE))
    }
}
