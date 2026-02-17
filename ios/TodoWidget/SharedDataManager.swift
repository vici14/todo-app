import Foundation

struct TodoItem: Codable, Identifiable {
    let id: String
    let title: String
    let isCompleted: Bool
    let priority: Int
    let createdAt: String
    let dueDate: String?
}

struct WidgetStats: Codable {
    let totalCount: Int
    let completedCount: Int
    let pendingCount: Int
}

struct SprintProgress: Codable {
    let weekStart: String
    let targetPomodoros: Int
    let completedPomodoros: Int
    let progressPercent: Int

    /// Progress as a fraction (0.0 to 1.0) for SwiftUI progress views.
    var progressFraction: Double {
        return Double(progressPercent) / 100.0
    }
}

struct ActiveSession: Codable {
    let type: String // "work", "shortBreak", "longBreak"
    let remainingSeconds: Int
    let todoId: String?
    let todoTitle: String?

    /// Returns formatted time string (MM:SS).
    var formattedTime: String {
        let minutes = remainingSeconds / 60
        let seconds = remainingSeconds % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }

    /// Human-readable session type label.
    var typeLabel: String {
        switch type {
        case "work": return "Focus"
        case "shortBreak": return "Short Break"
        case "longBreak": return "Long Break"
        default: return "Focus"
        }
    }
}

struct WidgetData: Codable {
    let version: Int
    let lastUpdated: String
    let todos: [TodoItem]
    let stats: WidgetStats
    let sprint: SprintProgress?
    let activeSession: ActiveSession?
}

class SharedDataManager {
    static let shared = SharedDataManager()
    private let appGroupId = "group.com.example.todoapp"
    private let widgetDataKey = "widget_todos_data"

    private init() {}

    func getWidgetData() -> WidgetData? {
        guard let userDefaults = UserDefaults(suiteName: appGroupId),
              let jsonString = userDefaults.string(forKey: widgetDataKey),
              let data = jsonString.data(using: .utf8) else {
            return nil
        }

        do {
            return try JSONDecoder().decode(WidgetData.self, from: data)
        } catch {
            print("Failed to decode widget data: \(error)")
            return nil
        }
    }

    func getTodos() -> [TodoItem] {
        return getWidgetData()?.todos ?? []
    }

    func getStats() -> WidgetStats {
        return getWidgetData()?.stats ?? WidgetStats(totalCount: 0, completedCount: 0, pendingCount: 0)
    }

    func getSprintProgress() -> SprintProgress? {
        return getWidgetData()?.sprint
    }

    func getActiveSession() -> ActiveSession? {
        return getWidgetData()?.activeSession
    }

    static func placeholderData() -> WidgetData {
        return WidgetData(
            version: 2,
            lastUpdated: ISO8601DateFormatter().string(from: Date()),
            todos: [
                TodoItem(id: "1", title: "Sample Todo", isCompleted: false, priority: 1, createdAt: "", dueDate: nil),
                TodoItem(id: "2", title: "Another Todo", isCompleted: false, priority: 2, createdAt: "", dueDate: nil)
            ],
            stats: WidgetStats(totalCount: 2, completedCount: 0, pendingCount: 2),
            sprint: SprintProgress(
                weekStart: ISO8601DateFormatter().string(from: Date()),
                targetPomodoros: 20,
                completedPomodoros: 8,
                progressPercent: 40
            ),
            activeSession: nil
        )
    }
}
