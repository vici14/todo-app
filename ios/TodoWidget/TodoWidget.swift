import WidgetKit
import SwiftUI

struct TodoWidgetProvider: TimelineProvider {
    func placeholder(in context: Context) -> TodoEntry {
        TodoEntry.placeholder
    }

    func getSnapshot(in context: Context, completion: @escaping (TodoEntry) -> Void) {
        let entry = createEntry()
        completion(entry)
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<TodoEntry>) -> Void) {
        let entry = createEntry()

        // Refresh every 15 minutes
        let nextUpdate = Calendar.current.date(byAdding: .minute, value: 15, to: Date()) ?? Date()
        let timeline = Timeline(entries: [entry], policy: .after(nextUpdate))

        completion(timeline)
    }

    private func createEntry() -> TodoEntry {
        let todos = SharedDataManager.shared.getTodos()
        let stats = SharedDataManager.shared.getStats()
        let sprint = SharedDataManager.shared.getSprintProgress()
        let activeSession = SharedDataManager.shared.getActiveSession()

        return TodoEntry(
            date: Date(),
            todos: todos,
            stats: stats,
            sprint: sprint,
            activeSession: activeSession
        )
    }
}

struct TodoWidget: Widget {
    let kind: String = "TodoWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: TodoWidgetProvider()) { entry in
            TodoWidgetView(entry: entry)
                .containerBackground(.fill.tertiary, for: .widget)
        }
        .configurationDisplayName("Todo List")
        .description("View and manage your todos.")
        .supportedFamilies([.systemMedium])
    }
}
