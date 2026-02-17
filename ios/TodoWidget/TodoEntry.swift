import WidgetKit

struct TodoEntry: TimelineEntry {
    let date: Date
    let todos: [TodoItem]
    let stats: WidgetStats

    static var placeholder: TodoEntry {
        let data = SharedDataManager.placeholderData()
        return TodoEntry(
            date: Date(),
            todos: data.todos,
            stats: data.stats
        )
    }

    static var empty: TodoEntry {
        TodoEntry(
            date: Date(),
            todos: [],
            stats: WidgetStats(totalCount: 0, completedCount: 0, pendingCount: 0)
        )
    }
}
