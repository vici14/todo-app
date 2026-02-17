package com.example.todo_app.widget

import android.content.Context
import org.json.JSONObject

data class TodoItem(
    val id: String,
    val title: String,
    val isCompleted: Boolean,
    val priority: Int,
    val createdAt: String,
    val dueDate: String?
)

data class WidgetStats(
    val totalCount: Int,
    val completedCount: Int,
    val pendingCount: Int
)

data class SprintProgress(
    val weekStart: String,
    val targetPomodoros: Int,
    val completedPomodoros: Int,
    val progressPercent: Int
)

data class ActiveSession(
    val type: String, // "work", "shortBreak", "longBreak"
    val remainingSeconds: Int,
    val todoId: String?,
    val todoTitle: String?
) {
    val formattedTime: String
        get() {
            val minutes = remainingSeconds / 60
            val seconds = remainingSeconds % 60
            return String.format("%02d:%02d", minutes, seconds)
        }

    val typeLabel: String
        get() = when (type) {
            "work" -> "Focus"
            "shortBreak" -> "Short Break"
            "longBreak" -> "Long Break"
            else -> "Focus"
        }
}

data class WidgetData(
    val version: Int,
    val lastUpdated: String,
    val todos: List<TodoItem>,
    val stats: WidgetStats,
    val sprint: SprintProgress?,
    val activeSession: ActiveSession?
)

class SharedDataHelper(private val context: Context) {
    private val prefsName = "todo_widget_prefs"
    private val widgetDataKey = "widget_todos_data"

    fun getWidgetData(): WidgetData? {
        val prefs = context.getSharedPreferences(prefsName, Context.MODE_PRIVATE)
        val jsonString = prefs.getString(widgetDataKey, null) ?: return null

        return try {
            parseWidgetData(jsonString)
        } catch (e: Exception) {
            null
        }
    }

    private fun parseWidgetData(jsonString: String): WidgetData {
        val json = JSONObject(jsonString)

        val todosArray = json.getJSONArray("todos")
        val todos = mutableListOf<TodoItem>()

        for (i in 0 until todosArray.length()) {
            val todoJson = todosArray.getJSONObject(i)
            todos.add(
                TodoItem(
                    id = todoJson.getString("id"),
                    title = todoJson.getString("title"),
                    isCompleted = todoJson.getBoolean("isCompleted"),
                    priority = todoJson.getInt("priority"),
                    createdAt = todoJson.getString("createdAt"),
                    dueDate = todoJson.optString("dueDate", null)
                )
            )
        }

        val statsJson = json.getJSONObject("stats")
        val stats = WidgetStats(
            totalCount = statsJson.getInt("totalCount"),
            completedCount = statsJson.getInt("completedCount"),
            pendingCount = statsJson.getInt("pendingCount")
        )

        val sprint = if (json.has("sprint")) {
            val sprintJson = json.getJSONObject("sprint")
            SprintProgress(
                weekStart = sprintJson.getString("weekStart"),
                targetPomodoros = sprintJson.getInt("targetPomodoros"),
                completedPomodoros = sprintJson.getInt("completedPomodoros"),
                progressPercent = sprintJson.getInt("progressPercent")
            )
        } else null

        val activeSession = if (json.has("activeSession")) {
            val sessionJson = json.getJSONObject("activeSession")
            ActiveSession(
                type = sessionJson.getString("type"),
                remainingSeconds = sessionJson.getInt("remainingSeconds"),
                todoId = sessionJson.optString("todoId", null),
                todoTitle = sessionJson.optString("todoTitle", null)
            )
        } else null

        return WidgetData(
            version = json.getInt("version"),
            lastUpdated = json.getString("lastUpdated"),
            todos = todos,
            stats = stats,
            sprint = sprint,
            activeSession = activeSession
        )
    }

    fun getTodos(): List<TodoItem> {
        return getWidgetData()?.todos ?: emptyList()
    }

    fun getStats(): WidgetStats {
        return getWidgetData()?.stats ?: WidgetStats(0, 0, 0)
    }

    fun getSprintProgress(): SprintProgress? {
        return getWidgetData()?.sprint
    }

    fun getActiveSession(): ActiveSession? {
        return getWidgetData()?.activeSession
    }

    companion object {
        fun getPlaceholderData(): WidgetData {
            return WidgetData(
                version = 2,
                lastUpdated = "",
                todos = listOf(
                    TodoItem("1", "Sample Todo", false, 1, "", null),
                    TodoItem("2", "Another Todo", false, 2, "", null)
                ),
                stats = WidgetStats(2, 0, 2),
                sprint = SprintProgress(
                    weekStart = "",
                    targetPomodoros = 20,
                    completedPomodoros = 8,
                    progressPercent = 40
                ),
                activeSession = null
            )
        }
    }
}
