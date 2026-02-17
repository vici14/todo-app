import SwiftUI
import WidgetKit

struct TodoWidgetView: View {
    let entry: TodoEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            headerView
            Divider()
            if entry.todos.isEmpty {
                emptyView
            } else {
                todoListView
            }
            Spacer(minLength: 0)
            footerView
        }
        .padding()
    }

    private var headerView: some View {
        HStack {
            Text("Todos")
                .font(.headline)
                .fontWeight(.bold)
            Spacer()
            Link(destination: URL(string: "todoapp://todo/new")!) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(.blue)
            }
        }
    }

    private var emptyView: some View {
        VStack(spacing: 8) {
            Spacer()
            Image(systemName: "checkmark.circle")
                .font(.largeTitle)
                .foregroundColor(.green)
            Text("All done!")
                .font(.subheadline)
                .foregroundColor(.secondary)
            Spacer()
        }
        .frame(maxWidth: .infinity)
    }

    private var todoListView: some View {
        VStack(alignment: .leading, spacing: 6) {
            ForEach(entry.todos.prefix(4)) { todo in
                TodoRowView(todo: todo)
            }
        }
    }

    private var footerView: some View {
        HStack {
            Text("\(entry.stats.completedCount)/\(entry.stats.totalCount) completed")
                .font(.caption)
                .foregroundColor(.secondary)
            Spacer()
        }
    }
}

struct TodoRowView: View {
    let todo: TodoItem

    var body: some View {
        Link(destination: URL(string: "todoapp://todo/\(todo.id)")!) {
            HStack(spacing: 8) {
                toggleButton
                Text(todo.title)
                    .font(.subheadline)
                    .lineLimit(1)
                    .foregroundColor(todo.isCompleted ? .secondary : .primary)
                    .strikethrough(todo.isCompleted)
                Spacer()
                priorityIndicator
            }
        }
    }

    private var toggleButton: some View {
        Link(destination: URL(string: "todoapp://todo/\(todo.id)/toggle")!) {
            Image(systemName: todo.isCompleted ? "checkmark.circle.fill" : "circle")
                .foregroundColor(todo.isCompleted ? .green : .gray)
                .font(.body)
        }
    }

    private var priorityIndicator: some View {
        Group {
            if todo.priority >= 3 {
                Image(systemName: "exclamationmark.circle.fill")
                    .foregroundColor(.red)
                    .font(.caption)
            } else if todo.priority == 2 {
                Image(systemName: "exclamationmark.circle")
                    .foregroundColor(.orange)
                    .font(.caption)
            }
        }
    }
}

struct TodoWidgetView_Previews: PreviewProvider {
    static var previews: some View {
        TodoWidgetView(entry: TodoEntry.placeholder)
            .previewContext(WidgetPreviewContext(family: .systemMedium))
    }
}
