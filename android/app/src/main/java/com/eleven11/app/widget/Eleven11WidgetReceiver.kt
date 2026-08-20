package com.eleven11.app.widget

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.widget.RemoteViews
import com.eleven11.app.R

class Eleven11WidgetReceiver : AppWidgetProvider() {
  override fun onUpdate(
      context: Context,
      appWidgetManager: AppWidgetManager,
      appWidgetIds: IntArray,
  ) {
    val text = SnapshotStore.textForNow(context)
    val tap = android.app.PendingIntent.getActivity(
        context,
        0,
        Intent(Intent.ACTION_VIEW, Uri.parse("eleven11://today")).apply {
          setPackage(context.packageName)
          flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
        },
        android.app.PendingIntent.FLAG_UPDATE_CURRENT or android.app.PendingIntent.FLAG_IMMUTABLE,
    )
    appWidgetIds.forEach { id ->
      val views = RemoteViews(context.packageName, R.layout.eleven11_widget)
      views.setTextViewText(R.id.widget_moment, "11:11")
      views.setTextViewText(R.id.widget_text, text)
      views.setTextViewText(R.id.widget_brand, "ELEVEN11")
      views.setOnClickPendingIntent(R.id.widget_root, tap)
      appWidgetManager.updateAppWidget(id, views)
    }
  }
}
