package com.eleven11.app.widget

import android.content.Context
import java.io.File

object SnapshotStore {
  const val FILE_NAME = "WidgetSnapshot.json"

  fun write(context: Context, json: String) {
    File(context.filesDir, FILE_NAME).writeText(json)
  }

  fun read(context: Context): String? {
    val file = File(context.filesDir, FILE_NAME)
    return if (file.exists()) file.readText() else null
  }

  fun textForNow(context: Context): String {
    val raw = read(context) ?: return PLACEHOLDER
    return try {
      val entries = org.json.JSONObject(raw).optJSONArray("entries")
      val placeholder = org.json.JSONObject(raw).optString("placeholder", PLACEHOLDER)
      if (entries == null || entries.length() == 0) {
        return placeholder
      }
      val now = System.currentTimeMillis()
      var bestText = placeholder
      var bestDelta = Long.MAX_VALUE
      for (index in 0 until entries.length()) {
        val item = entries.getJSONObject(index)
        val parsed = parseIso(item.optString("date"))
        val delta = kotlin.math.abs(parsed - now)
        if (delta < bestDelta) {
          bestDelta = delta
          bestText = item.optString("text", placeholder)
        }
      }
      bestText
    } catch (_: Exception) {
      PLACEHOLDER
    }
  }

  private fun parseIso(value: String): Long {
    return try {
      java.time.Instant.parse(value).toEpochMilli()
    } catch (_: Exception) {
      try {
        val format = java.text.SimpleDateFormat("yyyy-MM-dd'T'HH:mm:ss.SSS'Z'", java.util.Locale.US)
        format.timeZone = java.util.TimeZone.getTimeZone("UTC")
        format.parse(value)?.time ?: 0L
      } catch (_: Exception) {
        0L
      }
    }
  }

  const val PLACEHOLDER = "I trust that beautiful things are unfolding for me."
}
