import SwiftUI
import WidgetKit

struct TodoWidgetView: View {
    let entry: TodoEntry

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            headerView
            if let session = entry.activeSession {
                FocusSessionView(session: session)
            } else if let sprint = entry.sprint {
                FocusIdleView(progress: sprint)
            }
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
            ForEach(entry.todos.prefix(3)) { todo in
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

struct FocusIdleView: View {
    let progress: SprintProgress

    var body: some View {
        HStack(spacing: 12) {
            // Progress ring
            ZStack {
                Circle()
                    .stroke(Color.gray.opacity(0.3), lineWidth: 4)
                Circle()
                    .trim(from: 0, to: progress.progressFraction)
                    .stroke(Color.red, style: StrokeStyle(lineWidth: 4, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                Text("\(progress.completedPomodoros)")
                    .font(.caption.bold())
            }
            .frame(width: 32, height: 32)

            VStack(alignment: .leading, spacing: 2) {
                Text("Sprint")
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text("\(progress.completedPomodoros)/\(progress.targetPomodoros)")
                    .font(.caption.bold())
            }

            Spacer()

            Link(destination: URL(string: "todoapp://focus/start")!) {
                HStack(spacing: 4) {
                    Image(systemName: "play.fill")
                    Text("Focus")
                }
                .font(.caption.bold())
                .foregroundColor(.white)
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(Color.red)
                .cornerRadius(16)
            }
        }
        .padding(.vertical, 4)
    }
}

struct FocusSessionView: View {
    let session: ActiveSession

    var body: some View {
        HStack(spacing: 12) {
            // Timer display
            VStack(alignment: .leading, spacing: 2) {
                Text(session.typeLabel)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                Text(session.formattedTime)
                    .font(.title2.monospacedDigit().bold())
                    .foregroundColor(.red)
                if let title = session.todoTitle {
                    Text(title)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(1)
                }
            }

            Spacer()

            // Control buttons
            HStack(spacing: 8) {
                Link(destination: URL(string: "todoapp://focus/pause")!) {
                    Image(systemName: "pause.fill")
                        .font(.body)
                        .foregroundColor(.orange)
                        .frame(width: 32, height: 32)
                        .background(Color.orange.opacity(0.15))
                        .cornerRadius(8)
                }

                Link(destination: URL(string: "todoapp://focus/stop")!) {
                    Image(systemName: "stop.fill")
                        .font(.body)
                        .foregroundColor(.gray)
                        .frame(width: 32, height: 32)
                        .background(Color.gray.opacity(0.15))
                        .cornerRadius(8)
                }
            }
        }
        .padding(.vertical, 4)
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
