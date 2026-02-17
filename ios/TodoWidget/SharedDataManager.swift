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

struct WidgetData: Codable {
    let version: Int
    let lastUpdated: String
    let todos: [TodoItem]
    let stats: WidgetStats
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

    static func placeholderData() -> WidgetData {
        return WidgetData(
            version: 1,
            lastUpdated: ISO8601DateFormatter().string(from: Date()),
            todos: [
                TodoItem(id: "1", title: "Sample Todo", isCompleted: false, priority: 1, createdAt: "", dueDate: nil),
                TodoItem(id: "2", title: "Another Todo", isCompleted: false, priority: 2, createdAt: "", dueDate: nil)
            ],
            stats: WidgetStats(totalCount: 2, completedCount: 0, pendingCount: 2)
        )
    }
}
