package com.example.todo_app.widget

import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.Paint
import android.net.Uri
import android.widget.RemoteViews
import android.widget.RemoteViewsService
import com.example.todo_app.MainActivity
import com.example.todo_app.R

class TodoWidgetService : RemoteViewsService() {
    override fun onGetViewFactory(intent: Intent): RemoteViewsFactory {
        return TodoWidgetFactory(applicationContext)
    }
}

class TodoWidgetFactory(private val context: Context) : RemoteViewsService.RemoteViewsFactory {
    private var todos: List<TodoItem> = emptyList()

    override fun onCreate() {
        loadData()
    }

    override fun onDataSetChanged() {
        loadData()
    }

    private fun loadData() {
        todos = SharedDataHelper(context).getTodos()
    }

    override fun onDestroy() {
        todos = emptyList()
    }

    override fun getCount(): Int = todos.size

    override fun getViewAt(position: Int): RemoteViews {
        if (position >= todos.size) {
            return RemoteViews(context.packageName, R.layout.todo_widget_item)
        }

        val todo = todos[position]
        val views = RemoteViews(context.packageName, R.layout.todo_widget_item)

        // Set title with strikethrough if completed
        views.setTextViewText(R.id.todo_title, todo.title)
        if (todo.isCompleted) {
            views.setInt(R.id.todo_title, "setPaintFlags",
                Paint.STRIKE_THRU_TEXT_FLAG or Paint.ANTI_ALIAS_FLAG)
            views.setTextColor(R.id.todo_title, 0xFF888888.toInt())
        } else {
            views.setInt(R.id.todo_title, "setPaintFlags", Paint.ANTI_ALIAS_FLAG)
            views.setTextColor(R.id.todo_title, 0xFF000000.toInt())
        }

        // Set checkbox icon
        val checkboxRes = if (todo.isCompleted) {
            android.R.drawable.checkbox_on_background
        } else {
            android.R.drawable.checkbox_off_background
        }
        views.setImageViewResource(R.id.todo_checkbox, checkboxRes)

        // Set priority indicator
        when {
            todo.priority >= 3 -> {
                views.setViewVisibility(R.id.todo_priority, android.view.View.VISIBLE)
                views.setImageViewResource(R.id.todo_priority, android.R.drawable.ic_dialog_alert)
            }
            todo.priority == 2 -> {
                views.setViewVisibility(R.id.todo_priority, android.view.View.VISIBLE)
                views.setImageViewResource(R.id.todo_priority, android.R.drawable.ic_dialog_info)
            }
            else -> {
                views.setViewVisibility(R.id.todo_priority, android.view.View.GONE)
            }
        }

        // Set fill-in intent for item click (opens detail)
        val fillInIntent = Intent().apply {
            data = Uri.parse("todoapp://todo/${todo.id}")
        }
        views.setOnClickFillInIntent(R.id.todo_item_container, fillInIntent)

        // Set up toggle action for checkbox
        val toggleIntent = Intent(context, TodoWidgetProvider::class.java).apply {
            action = TodoWidgetProvider.ACTION_TOGGLE_TODO
            putExtra(TodoWidgetProvider.EXTRA_TODO_ID, todo.id)
        }
        val togglePendingIntent = PendingIntent.getBroadcast(
            context,
            todo.id.hashCode(),
            toggleIntent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        views.setOnClickPendingIntent(R.id.todo_checkbox, togglePendingIntent)

        return views
    }

    override fun getLoadingView(): RemoteViews? = null

    override fun getViewTypeCount(): Int = 1

    override fun getItemId(position: Int): Long = todos.getOrNull(position)?.id?.hashCode()?.toLong() ?: position.toLong()

    override fun hasStableIds(): Boolean = true
}
