package com.readlog.readlog

import android.content.Intent
import android.net.Uri
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var widgetChannel: MethodChannel? = null

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        takeWidgetRoute()?.let { widgetChannel?.invokeMethod("openRoute", it) }
    }

    /** Devuelve la ruta del widget una sola vez. */
    private fun takeWidgetRoute(): String? {
        val current = intent ?: return null
        val route = current.getStringExtra(EXTRA_WIDGET_ROUTE)
        current.removeExtra(EXTRA_WIDGET_ROUTE)
        // Al volver desde "recientes" Android repite el intent original.
        val replayed = current.flags and Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY != 0
        return if (replayed) null else route
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        widgetChannel = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "readlog/widgets",
        ).apply {
            setMethodCallHandler { call, result ->
                when (call.method) {
                    "update" -> {
                        HomeWidgets.save(applicationContext, call.arguments as String)
                        result.success(null)
                    }
                    "loadPrefs" -> result.success(HomeWidgets.loadPrefsJson(applicationContext))
                    "savePrefs" -> {
                        HomeWidgets.savePrefsJson(applicationContext, call.arguments as String)
                        result.success(null)
                    }
                    "openTimerPicker" -> {
                        val ids = HomeWidgets.timerWidgetIds(applicationContext)
                        if (ids.isEmpty()) {
                            result.success(false)
                        } else {
                            startActivity(
                                Intent(applicationContext, TimerConfigActivity::class.java)
                                    .putExtra(
                                        android.appwidget.AppWidgetManager.EXTRA_APPWIDGET_ID,
                                        ids.first(),
                                    )
                                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                            )
                            result.success(true)
                        }
                    }
                    "consumeRoute" -> result.success(takeWidgetRoute())
                    else -> result.notImplemented()
                }
            }
        }
        MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "readlog/app_settings",
        ).setMethodCallHandler { call, result ->
            when (call.method) {
                "openBatteryOptimization" ->
                    result.success(openBatteryOptimizationSettings())
                else -> result.notImplemented()
            }
        }
    }

    private fun openBatteryOptimizationSettings(): Boolean {
        return try {
            startActivity(
                Intent(
                    Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS,
                    Uri.parse("package:$packageName"),
                ).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
            true
        } catch (_: Exception) {
            try {
                startActivity(
                    Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS)
                        .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                )
                true
            } catch (_: Exception) {
                false
            }
        }
    }
}
