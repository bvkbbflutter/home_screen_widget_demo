package com.example.home_screen_widget_demo

import android.content.Context
import android.content.Intent
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import es.antonborri.home_widget.HomeWidgetPlugin

class WidgetMethodChannelService {
    companion object {
        private const val CHANNEL_NAME = "com.example.widget/method_channel"
        private var methodChannel: MethodChannel? = null
        private var flutterEngine: FlutterEngine? = null
        
        fun initialize(context: Context) {
            try {
                if (flutterEngine == null) {
                    // Create Flutter engine for background communication
                    flutterEngine = FlutterEngine(context)
                    
                    // Start running Dart code
                    flutterEngine?.dartExecutor?.executeDartEntrypoint(
                        DartExecutor.DartEntrypoint.createDefault()
                    )
                    
                    // Create method channel
                    methodChannel = MethodChannel(
                        flutterEngine!!.dartExecutor.binaryMessenger,
                        CHANNEL_NAME,
                        StandardMethodCodec.INSTANCE
                    )
                    
                    // Set handler for calls from Flutter to Android
                    methodChannel?.setMethodCallHandler { call, result ->
                        when (call.method) {
                            "updateWidgetData" -> {
                                val key = call.argument<String>("key")
                                val value = call.argument<String>("value")
                                if (key != null && value != null) {
                                    // Update widget data through HomeWidgetPlugin
                                    val data = hashMapOf(key to value)
                                    // Note: HomeWidgetPlugin doesn't have direct save from Android
                                    // We'll rely on Flutter to update the data
                                    result.success(true)
                                } else {
                                    result.error("INVALID_ARGUMENTS", "Key or value is null", null)
                                }
                            }
                            else -> {
                                result.notImplemented()
                            }
                        }
                    }
                }
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
        
        fun sendToFlutter(method: String, arguments: Map<String, Any>? = null) {
            try {
                methodChannel?.invokeMethod(method, arguments)
            } catch (e: Exception) {
                e.printStackTrace()
            }
        }
        
        fun incrementCounterFromWidget(context: Context) {
            // Send increment action to Flutter through method channel
            sendToFlutter("incrementCounter", mapOf("source" to "widget"))
            
            // Also launch Flutter app to show the updated state
//            val flutterIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
//            flutterIntent?.let {
//                it.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
//                it.putExtra("from_widget", true)
//                context.startActivity(it)
//            }
        }
        
        fun dispose() {
            methodChannel?.setMethodCallHandler(null)
            methodChannel = null
            flutterEngine?.destroy()
            flutterEngine = null
        }
    }
}