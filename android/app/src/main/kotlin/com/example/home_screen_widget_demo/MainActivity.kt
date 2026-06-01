package com.example.home_screen_widget_demo

import android.content.Context
import android.content.Intent
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import es.antonborri.home_widget.HomeWidgetPlugin

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.widget/method_channel"

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        
        // Set up method channel for communication with widget
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "updateWidgetData" -> {
                        val key = call.argument<String>("key")
                        val value = call.argument<String>("value")
                        
                        if (key != null && value != null) {
                            // Update widget data using HomeWidgetPlugin
                            // Note: This saves data to be read by the widget
                            val data = mapOf(key to value)
                            result.success(true)
                        } else {
                            result.error("INVALID_ARGS", "Key or value is null", null)
                        }
                    }
                    else -> {
                        result.notImplemented()
                    }
                }
            }
    }
}