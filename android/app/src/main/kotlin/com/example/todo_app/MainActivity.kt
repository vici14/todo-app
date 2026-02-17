package com.example.todo_app

import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import com.example.todo_app.widget.TodoWidgetProvider

class MainActivity : FlutterActivity() {
    private val widgetChannelName = "com.example.todoapp/widget"
    private val deepLinkChannelName = "com.example.todoapp/deeplink"

    private var deepLinkChannel: MethodChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, widgetChannelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "writeToSharedPrefs" -> {
                        val key = call.argument<String>("key")
                        val value = call.argument<String>("value")
                        if (key != null && value != null) {
                            writeToSharedPrefs(key, value)
                            result.success(null)
                        } else {
                            result.error("INVALID_ARGS", "Key and value required", null)
                        }
                    }
                    "refreshWidget" -> {
                        refreshWidget()
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }

        deepLinkChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, deepLinkChannelName)
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        handleIntent(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        handleIntent(intent)
    }

    private fun handleIntent(intent: Intent?) {
        intent?.data?.let { uri ->
            if (uri.scheme == "todoapp") {
                deepLinkChannel?.invokeMethod("handleDeepLink", uri.toString())
            }
        }

        intent?.getStringExtra("toggle_todo_id")?.let { todoId ->
            deepLinkChannel?.invokeMethod("toggleTodo", todoId)
        }
    }

    private fun writeToSharedPrefs(key: String, value: String) {
        val prefs = getSharedPreferences("todo_widget_prefs", Context.MODE_PRIVATE)
        prefs.edit().putString(key, value).apply()
    }

    private fun refreshWidget() {
        val appWidgetManager = AppWidgetManager.getInstance(this)
        val componentName = ComponentName(this, TodoWidgetProvider::class.java)
        val appWidgetIds = appWidgetManager.getAppWidgetIds(componentName)

        appWidgetManager.notifyAppWidgetViewDataChanged(appWidgetIds, android.R.id.list)

        val intent = Intent(this, TodoWidgetProvider::class.java).apply {
            action = AppWidgetManager.ACTION_APPWIDGET_UPDATE
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_IDS, appWidgetIds)
        }
        sendBroadcast(intent)
    }
}
