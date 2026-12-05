package com.numera.calculator.numera

import android.app.WallpaperManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.graphics.BitmapFactory
import android.os.Build
import android.widget.RemoteViews
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val wallpaperChannel = "com.numera.calculator/wallpaper"
    private val widgetChannel = "com.numera.calculator/widget"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Wallpaper MethodChannel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, wallpaperChannel).setMethodCallHandler { call, result ->
            when (call.method) {
                "setWallpaper" -> {
                    val bytes = call.argument<ByteArray>("imageBytes")
                    val destination = call.argument<Int>("destination") ?: 3 // 1: Home, 2: Lock, 3: Both
                    if (bytes == null) {
                        result.error("INVALID_ARGUMENT", "imageBytes cannot be null", null)
                        return@setMethodCallHandler
                    }
                    Thread {
                        try {
                            val bitmap = BitmapFactory.decodeByteArray(bytes, 0, bytes.size)
                            if (bitmap == null) {
                                runOnUiThread {
                                    result.error("DECODE_ERROR", "Failed to decode bitmap from bytes", null)
                                }
                                return@Thread
                            }
                            val wallpaperManager = WallpaperManager.getInstance(applicationContext)
                            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                                val flags = when (destination) {
                                    1 -> WallpaperManager.FLAG_SYSTEM
                                    2 -> WallpaperManager.FLAG_LOCK
                                    else -> WallpaperManager.FLAG_SYSTEM or WallpaperManager.FLAG_LOCK
                                }
                                wallpaperManager.setBitmap(bitmap, null, true, flags)
                            } else {
                                wallpaperManager.setBitmap(bitmap)
                            }
                            runOnUiThread {
                                result.success(true)
                            }
                        } catch (e: Exception) {
                            runOnUiThread {
                                result.error("WALLPAPER_ERROR", e.localizedMessage ?: "Unknown error", null)
                            }
                        }
                    }.start()
                }
                else -> result.notImplemented()
            }
        }

        // Widget MethodChannel
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetChannel).setMethodCallHandler { call, result ->
            when (call.method) {
                "isPinSupported" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        val appWidgetManager = AppWidgetManager.getInstance(applicationContext)
                        result.success(appWidgetManager.isRequestPinAppWidgetSupported)
                    } else {
                        result.success(false)
                    }
                }
                "pinWidget" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                        val appWidgetManager = AppWidgetManager.getInstance(applicationContext)
                        if (appWidgetManager.isRequestPinAppWidgetSupported) {
                            val myProvider = ComponentName(applicationContext, CalculatorWidgetProvider::class.java)
                            appWidgetManager.requestPinAppWidget(myProvider, null, null)
                            result.success(true)
                        } else {
                            result.error("NOT_SUPPORTED", "Pinning widgets is not supported by launcher", null)
                        }
                    } else {
                        result.error("NOT_SUPPORTED", "Requires Android 8.0 or higher", null)
                    }
                }
                "updateWidgetValue" -> {
                    val value = call.argument<String>("value") ?: "0"
                    try {
                        val appWidgetManager = AppWidgetManager.getInstance(applicationContext)
                        val thisWidget = ComponentName(applicationContext, CalculatorWidgetProvider::class.java)
                        val appWidgetIds = appWidgetManager.getAppWidgetIds(thisWidget)
                        for (appWidgetId in appWidgetIds) {
                            val views = RemoteViews(packageName, R.layout.widget_calculator).apply {
                                setTextViewText(R.id.widget_display_value, value)
                            }
                            appWidgetManager.partiallyUpdateAppWidget(appWidgetId, views)
                        }
                        result.success(true)
                    } catch (e: Exception) {
                        result.error("WIDGET_ERROR", e.localizedMessage, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }
}
