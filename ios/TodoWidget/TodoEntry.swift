import WidgetKit

struct TodoEntry: TimelineEntry {
    let date: Date
    let todos: [TodoItem]
    let stats: WidgetStats
    let sprint: SprintProgress?
    let activeSession: ActiveSession?

    static var placeholder: TodoEntry {
        let data = SharedDataManager.placeholderData()
        return TodoEntry(
            date: Date(),
            todos: data.todos,
            stats: data.stats,
            sprint: data.sprint,
            activeSession: data.activeSession
        )
    }

    static var empty: TodoEntry {
        TodoEntry(
            date: Date(),
            todos: [],
            stats: WidgetStats(totalCount: 0, completedCount: 0, pendingCount: 0),
            sprint: nil,
            activeSession: nil
        )
    }
}
