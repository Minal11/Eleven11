package com.eleven11.app.widget

import com.facebook.react.bridge.Promise
import com.facebook.react.bridge.ReactApplicationContext
import com.facebook.react.bridge.ReactContextBaseJavaModule
import com.facebook.react.bridge.ReactMethod
import com.facebook.react.module.annotations.ReactModule
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import java.util.concurrent.TimeUnit

@ReactModule(name = WidgetBridgeModule.NAME)
class WidgetBridgeModule(private val context: ReactApplicationContext) :
    ReactContextBaseJavaModule(context) {

  override fun getName(): String = NAME

  @ReactMethod
  fun saveSnapshot(json: String, promise: Promise) {
    try {
      SnapshotStore.write(context, json)
      WidgetUpdater.update(context)
      scheduleHourlyRefresh()
      promise.resolve(true)
    } catch (error: Exception) {
      promise.reject("write_failed", error)
    }
  }

  @ReactMethod
  fun reloadWidgets(promise: Promise) {
    WidgetUpdater.update(context)
    promise.resolve(true)
  }

  private fun scheduleHourlyRefresh() {
    val request =
        PeriodicWorkRequestBuilder<WidgetRefreshWorker>(1, TimeUnit.HOURS).build()
    WorkManager.getInstance(context)
        .enqueueUniquePeriodicWork(
            "eleven11.widget.refresh",
            ExistingPeriodicWorkPolicy.KEEP,
            request,
        )
  }

  companion object {
    const val NAME = "WidgetBridge"
  }
}
