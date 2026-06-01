package com.example.home_screen_widget_demo

import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.app.PendingIntent
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class MyHomeWidget : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (appWidgetId in appWidgetIds) {
            updateAppWidget(context, appWidgetManager, appWidgetId)
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        super.onReceive(context, intent)

        if (intent.action == "INCREMENT_FROM_WIDGET") {
            // ✅ Do everything in native Kotlin — no Flutter engine needed
            incrementCounterNatively(context)
        }
    }
}

private fun incrementCounterNatively(context: Context) {
    val widgetData = HomeWidgetPlugin.getData(context)

    // Read current value
    val currentText = widgetData.getString("text_from_flutter_app", "Count = 0") ?: "Count = 0"
    val currentCount = currentText.substringAfter("=").trim().toIntOrNull() ?: 0
    val newCount = currentCount + 1

    // Write back using SharedPreferences directly
    // HomeWidget stores data in a SharedPreferences file
    val prefs = context.getSharedPreferences(
        "HomeWidgetPreferences",  // HomeWidget's default prefs file
        Context.MODE_PRIVATE
    )
    prefs.edit().putString("text_from_flutter_app", "Count = $newCount").apply()

    // Update all widget instances
    val appWidgetManager = AppWidgetManager.getInstance(context)
    val thisWidget = android.content.ComponentName(context, MyHomeWidget::class.java)
    val allWidgetIds = appWidgetManager.getAppWidgetIds(thisWidget)

    for (widgetId in allWidgetIds) {
        updateAppWidget(context, appWidgetManager, widgetId)
    }
}

internal fun updateAppWidget(
    context: Context,
    appWidgetManager: AppWidgetManager,
    appWidgetId: Int
) {
    val views = RemoteViews(context.packageName, R.layout.my_home_widget)

    val widgetData = HomeWidgetPlugin.getData(context)
    val textFromFlutterApp = widgetData.getString("text_from_flutter_app", "Count = 0")
    views.setTextViewText(R.id.text_id, textFromFlutterApp ?: "Count = 0")

    val intent = Intent(context, MyHomeWidget::class.java).apply {
        action = "INCREMENT_FROM_WIDGET"
    }
    val pendingIntent = PendingIntent.getBroadcast(
        context,
        0,
        intent,
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
    )
    views.setOnClickPendingIntent(R.id.increment_button, pendingIntent)

    appWidgetManager.updateAppWidget(appWidgetId, views)
}

//
//package com.example.home_screen_widget_demo
//
//import android.app.PendingIntent
//import android.appwidget.AppWidgetManager
//import android.appwidget.AppWidgetProvider
//import android.content.Context
//import android.content.Intent
//import android.widget.RemoteViews
//import es.antonborri.home_widget.HomeWidgetPlugin
//
//class MyHomeWidget : AppWidgetProvider() {
//    override fun onUpdate(
//        context: Context,
//        appWidgetManager: AppWidgetManager,
//        appWidgetIds: IntArray
//    ) {
//        // Initialize method channel service
//        try {
//            WidgetMethodChannelService.initialize(context)
//        } catch (e: Exception) {
//            e.printStackTrace()
//        }
//
//        for (appWidgetId in appWidgetIds) {
//            updateAppWidget(context, appWidgetManager, appWidgetId)
//        }
//    }
//
//    override fun onReceive(context: Context, intent: Intent) {
//        super.onReceive(context, intent)
//
//        when (intent.action) {
//            "INCREMENT_FROM_WIDGET" -> {
//                // Send increment to Flutter via method channel
//                WidgetMethodChannelService.incrementCounterFromWidget(context)
//            }
//        }
//    }
//
//    override fun onDisabled(context: Context) {
//        super.onDisabled(context)
//        // Clean up when last widget is removed
//        WidgetMethodChannelService.dispose()
//    }
//}
//
//internal fun updateAppWidget(
//    context: Context,
//    appWidgetManager: AppWidgetManager,
//    appWidgetId: Int
//) {
//    val views = RemoteViews(context.packageName, R.layout.my_home_widget)
//
//    // Get data from Flutter
//    val widgetData = HomeWidgetPlugin.getData(context)
//    val textFromFlutterApp = widgetData.getString("text_from_flutter_app", null)
//    views.setTextViewText(R.id.text_id, textFromFlutterApp ?: "Count = 0")
//
//    // Set click handler for increment button
//    val intent = Intent(context, MyHomeWidget::class.java).apply {
//        action = "INCREMENT_FROM_WIDGET"
//    }
//    val pendingIntent = PendingIntent.getBroadcast(
//        context,
//        0,
//        intent,
//        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
//    )
//    views.setOnClickPendingIntent(R.id.increment_button, pendingIntent)
//
//    appWidgetManager.updateAppWidget(appWidgetId, views)
//}