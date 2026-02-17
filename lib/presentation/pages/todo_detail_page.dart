import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:uuid/uuid.dart';

import '../../core/theme/app_theme_extension.dart';
import '../../data/datasources/local/todo_local_datasource.dart';
import '../../domain/entities/todo.dart';
import '../bloc/subtask_cubit.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
import '../widgets/subtask_list.dart';

class TodoDetailPage extends StatelessWidget {
  final String todoId;

  const TodoDetailPage({super.key, required this.todoId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => SubtaskCubit(
        datasource: GetIt.I<TodoLocalDatasource>(),
        uuid: GetIt.I<Uuid>(),
        todoId: todoId,
      ),
      child: _TodoDetailContent(todoId: todoId),
    );
  }
}

class _TodoDetailContent extends StatelessWidget {
  final String todoId;

  const _TodoDetailContent({required this.todoId});

  @override
  Widget build(BuildContext context) {
    return BlocListener<TodoBloc, TodoState>(
      listenWhen: (prev, curr) =>
          prev.duplicatedTodoId != curr.duplicatedTodoId &&
          curr.duplicatedTodoId != null,
      listener: (context, state) {
        // Navigate to edit page for the duplicated todo
        context.pushReplacement('/todo/${state.duplicatedTodoId}/edit');
      },
      child: BlocBuilder<TodoBloc, TodoState>(
        builder: (context, state) {
          final todo = state.todos.where((t) => t.id == todoId).firstOrNull;

          if (todo == null) {
            return Scaffold(
              appBar: AppBar(title: const Text('Todo Not Found')),
              body: const Center(
                child: Text('This todo no longer exists.'),
              ),
            );
          }

          return Scaffold(
            appBar: AppBar(
              title: const Text('Todo Details'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.copy),
                  tooltip: 'Duplicate',
                  onPressed: () {
                    context.read<TodoBloc>().add(TodoDuplicated(todoId));
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.delete),
                  onPressed: () {
                    context.read<TodoBloc>().add(TodoDeleted(todoId));
                    context.pop();
                  },
                ),
              ],
            ),
          floatingActionButton: FloatingActionButton(
            heroTag: 'todo_detail_fab',
            onPressed: () => context.push('/todo/$todoId/edit'),
            tooltip: 'Edit todo',
            child: const Icon(Icons.edit),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildTitleRow(context, todo),
                if (todo.description != null) ...[
                  const SizedBox(height: 16),
                  Text(
                    'Description',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 8),
                  Text(todo.description!),
                ],
                const SizedBox(height: 24),
                _buildPriorityRow(context, todo),
                _buildInfoRow(
                  context,
                  'Created',
                  _formatDate(todo.createdAt),
                ),
                if (todo.dueDate != null) _buildDueDateRow(context, todo),
                _buildInfoRow(
                  context,
                  'Status',
                  todo.isCompleted ? 'Completed' : 'Pending',
                ),
                const Divider(height: 32),
                const SubtaskList(),
              ],
            ),
          ),
        );
        },
      ),
    );
  }

  Widget _buildTitleRow(BuildContext context, Todo todo) {
    return Row(
      children: [
        Checkbox(
          value: todo.isCompleted,
          onChanged: (_) {
            context.read<TodoBloc>().add(TodoToggled(todoId));
          },
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            todo.title,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  decoration:
                      todo.isCompleted ? TextDecoration.lineThrough : null,
                ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildPriorityRow(BuildContext context, Todo todo) {
    final themeExt = Theme.of(context).extension<AppThemeExtension>()!;
    final priorityColor = themeExt.colorForPriority(todo.priority);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              'Priority',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: priorityColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(4),
              border: Border.all(color: priorityColor.withValues(alpha: 0.3)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: priorityColor,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  _priorityLabel(todo.priority),
                  style: TextStyle(
                    color: priorityColor,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDueDateRow(BuildContext context, Todo todo) {
    final themeExt = Theme.of(context).extension<AppThemeExtension>()!;
    final dueColor = themeExt.colorForDueDate(todo.dueDate, todo.isCompleted);
    final dueText = _formatDueDateWithLabel(todo);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 100,
            child: Text(
              'Due Date',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ),
          Expanded(
            child: Row(
              children: [
                if (dueColor != null) ...[
                  Icon(
                    _getDueDateIcon(todo),
                    size: 16,
                    color: dueColor,
                  ),
                  const SizedBox(width: 6),
                ],
                Text(
                  dueText,
                  style: TextStyle(
                    color: dueColor,
                    fontWeight: dueColor != null ? FontWeight.w500 : null,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  IconData _getDueDateIcon(Todo todo) {
    if (todo.isOverdue) return Icons.warning_amber;
    if (todo.isDueToday) return Icons.today;
    if (todo.isDueSoon) return Icons.schedule;
    return Icons.calendar_today;
  }

  String _formatDueDateWithLabel(Todo todo) {
    final date = todo.dueDate!;
    final formatted = _formatDate(date);

    if (todo.isCompleted) return formatted;
    if (todo.isOverdue) return '$formatted (Overdue)';
    if (todo.isDueToday) return '$formatted (Today)';
    if (todo.isDueSoon) return '$formatted (Soon)';
    return formatted;
  }

  String _priorityLabel(int priority) {
    switch (priority) {
      case 1:
        return 'Low';
      case 2:
        return 'Medium';
      case 3:
        return 'High';
      default:
        return 'Unknown';
    }
  }

  String _formatDate(DateTime date) {
    final dateStr = '${date.day}/${date.month}/${date.year}';
    final hasTime = date.hour != 0 || date.minute != 0;

    if (hasTime) {
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour < 12 ? 'AM' : 'PM';
      return '$dateStr at $hour:$minute $period';
    }

    return dateStr;
  }
}
