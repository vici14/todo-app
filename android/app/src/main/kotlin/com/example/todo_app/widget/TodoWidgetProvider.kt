package com.example.todo_app.widget

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import com.example.todo_app.MainActivity
import com.example.todo_app.R

class TodoWidgetProvider : AppWidgetProvider() {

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

        when (intent.action) {
            ACTION_TOGGLE_TODO -> {
                val todoId = intent.getStringExtra(EXTRA_TODO_ID) ?: return
                handleToggleTodo(context, todoId)
            }
        }
    }

    private fun updateAppWidget(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetId: Int
    ) {
        val views = RemoteViews(context.packageName, R.layout.todo_widget)

        val dataHelper = SharedDataHelper(context)
        val stats = dataHelper.getStats()
        val todos = dataHelper.getTodos()
        val sprint = dataHelper.getSprintProgress()
        val activeSession = dataHelper.getActiveSession()

        // Set stats text
        views.setTextViewText(
            R.id.widget_stats,
            "${stats.completedCount}/${stats.totalCount} completed"
        )

        // Show focus section based on session state
        if (activeSession != null) {
            // Active session: show timer and controls
            views.setViewVisibility(R.id.focus_idle_container, View.GONE)
            views.setViewVisibility(R.id.focus_active_container, View.VISIBLE)

            views.setTextViewText(R.id.focus_type_text, activeSession.typeLabel)
            views.setTextViewText(R.id.focus_timer_text, activeSession.formattedTime)

            if (activeSession.todoTitle != null) {
                views.setViewVisibility(R.id.focus_todo_text, View.VISIBLE)
                views.setTextViewText(R.id.focus_todo_text, activeSession.todoTitle)
            } else {
                views.setViewVisibility(R.id.focus_todo_text, View.GONE)
            }
        } else if (sprint != null) {
            // Idle state with sprint: show progress and start button
            views.setViewVisibility(R.id.focus_idle_container, View.VISIBLE)
            views.setViewVisibility(R.id.focus_active_container, View.GONE)

            views.setProgressBar(R.id.sprint_progress, 100, sprint.progressPercent, false)
            views.setTextViewText(
                R.id.sprint_text,
                "${sprint.completedPomodoros}/${sprint.targetPomodoros}"
            )
        } else {
            views.setViewVisibility(R.id.focus_idle_container, View.GONE)
            views.setViewVisibility(R.id.focus_active_container, View.GONE)
        }

        // Show/hide empty view
        if (todos.isEmpty()) {
            views.setViewVisibility(R.id.todo_list, View.GONE)
            views.setViewVisibility(R.id.empty_view, View.VISIBLE)
        } else {
            views.setViewVisibility(R.id.todo_list, View.VISIBLE)
            views.setViewVisibility(R.id.empty_view, View.GONE)
        }

        // Set up ListView adapter
        val serviceIntent = Intent(context, TodoWidgetService::class.java).apply {
            putExtra(AppWidgetManager.EXTRA_APPWIDGET_ID, appWidgetId)
            data = Uri.parse(toUri(Intent.URI_INTENT_SCHEME))
        }
        views.setRemoteAdapter(R.id.todo_list, serviceIntent)
        views.setEmptyView(R.id.todo_list, R.id.empty_view)

        // Set up click handlers
        setupClickHandlers(context, views, appWidgetId)

        // Set up list item click template
        val itemClickTemplate = Intent(context, MainActivity::class.java).apply {
            action = Intent.ACTION_VIEW
        }
        val itemClickPendingIntent = PendingIntent.getActivity(
            context,
            0,
            itemClickTemplate,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
        )
        views.setPendingIntentTemplate(R.id.todo_list, itemClickPendingIntent)

        appWidgetManager.updateAppWidget(appWidgetId, views)
    }

    private fun setupClickHandlers(context: Context, views: RemoteViews, appWidgetId: Int) {
        // Add button - open app to add new todo
        val addIntent = Intent(Intent.ACTION_VIEW, Uri.parse("todoapp://todo/new")).apply {
            setClass(context, MainActivity::class.java)
        }
        val addPendingIntent = PendingIntent.getActivity(
            context,
            REQUEST_CODE_ADD,
            addIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.btn_add, addPendingIntent)

        // Widget header - open app
        val openAppIntent = Intent(Intent.ACTION_VIEW, Uri.parse("todoapp://")).apply {
            setClass(context, MainActivity::class.java)
        }
        val openAppPendingIntent = PendingIntent.getActivity(
            context,
            REQUEST_CODE_OPEN,
            openAppIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.widget_title, openAppPendingIntent)

        // Focus start button
        val startFocusIntent = Intent(Intent.ACTION_VIEW, Uri.parse("todoapp://focus/start")).apply {
            setClass(context, MainActivity::class.java)
        }
        val startFocusPendingIntent = PendingIntent.getActivity(
            context,
            REQUEST_CODE_FOCUS_START,
            startFocusIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.btn_start_focus, startFocusPendingIntent)

        // Focus pause button
        val pauseFocusIntent = Intent(Intent.ACTION_VIEW, Uri.parse("todoapp://focus/pause")).apply {
            setClass(context, MainActivity::class.java)
        }
        val pauseFocusPendingIntent = PendingIntent.getActivity(
            context,
            REQUEST_CODE_FOCUS_PAUSE,
            pauseFocusIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.btn_pause_focus, pauseFocusPendingIntent)

        // Focus stop button
        val stopFocusIntent = Intent(Intent.ACTION_VIEW, Uri.parse("todoapp://focus/stop")).apply {
            setClass(context, MainActivity::class.java)
        }
        val stopFocusPendingIntent = PendingIntent.getActivity(
            context,
            REQUEST_CODE_FOCUS_STOP,
            stopFocusIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.btn_stop_focus, stopFocusPendingIntent)
    }

    private fun handleToggleTodo(context: Context, todoId: String) {
        // Launch the main activity with toggle intent
        val intent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP
            putExtra("toggle_todo_id", todoId)
        }
        context.startActivity(intent)
    }

    companion object {
        const val ACTION_TOGGLE_TODO = "com.example.todoapp.ACTION_TOGGLE_TODO"
        const val EXTRA_TODO_ID = "extra_todo_id"
        private const val REQUEST_CODE_ADD = 1
        private const val REQUEST_CODE_OPEN = 2
        private const val REQUEST_CODE_FOCUS_START = 3
        private const val REQUEST_CODE_FOCUS_PAUSE = 4
        private const val REQUEST_CODE_FOCUS_STOP = 5
    }
}
