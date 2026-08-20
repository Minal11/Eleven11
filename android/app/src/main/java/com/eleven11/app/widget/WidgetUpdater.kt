package com.eleven11.app.widget

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent

object WidgetUpdater {
  fun update(context: Context) {
    val manager = AppWidgetManager.getInstance(context)
    val component = ComponentName(context, Eleven11WidgetReceiver::class.java)
    val ids = manager.getAppWidgetIds(component)
    if (ids.isEmpty()) {
      return
    }
    val intent = Intent(context, Eleven11WidgetReceiver::class.java).apply {
      action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
      putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, ids)
    }
    context.sendBroadcast(intent)
  }
}
