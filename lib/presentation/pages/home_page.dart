import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme_extension.dart';
import '../../domain/entities/todo.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
import '../widgets/add_todo_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/filter_sheet.dart';
import '../widgets/pomodoro_estimate_picker.dart';
import '../widgets/section_header.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _isSearching = ValueNotifier<bool>(false);
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _isSearching.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<TodoBloc, TodoState>(
      listenWhen: (prev, curr) =>
          prev.recentlyDeletedTodo != curr.recentlyDeletedTodo &&
          curr.recentlyDeletedTodo != null,
      listener: (context, state) {
        _showUndoSnackBar(context, state.recentlyDeletedTodo!);
      },
      child: ValueListenableBuilder<bool>(
        valueListenable: _isSearching,
        builder: (context, isSearching, _) => Scaffold(
          appBar: _buildAppBar(context, isSearching),
          body: _buildBody(context),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddTodoSheet(context),
            child: const Icon(Icons.add),
          ),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context, bool isSearching) {
    return AppBar(
      title: isSearching ? _buildSearchField(context) : const Text('Todo App'),
      actions: [
        if (!isSearching) ...[
          IconButton(
            icon: const Icon(Icons.search),
            tooltip: 'Search',
            onPressed: () => _isSearching.value = true,
          ),
          BlocBuilder<TodoBloc, TodoState>(
            builder: (context, state) {
              return Badge(
                isLabelVisible: state.hasActiveFilters,
                child: IconButton(
                  icon: const Icon(Icons.filter_list),
                  tooltip: 'Filter & Sort',
                  onPressed: () => _showFilterSheet(context),
                ),
              );
            },
          ),
          BlocBuilder<TodoBloc, TodoState>(
            builder: (context, state) {
              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Center(
                  child: Text(
                    '${state.completedCount}/${state.totalCount}',
                    style: Theme.of(context).textTheme.bodyLarge,
                  ),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.timer_outlined),
            tooltip: 'Focus Timer',
            onPressed: () => context.push('/focus'),
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'Settings',
            onPressed: () => context.push('/settings'),
          ),
        ] else
          IconButton(
            icon: const Icon(Icons.close),
            onPressed: () {
              _isSearching.value = false;
              _searchController.clear();
              context.read<TodoBloc>().add(const TodoSearchChanged(''));
            },
          ),
      ],
    );
  }

  Widget _buildSearchField(BuildContext context) {
    return TextField(
      controller: _searchController,
      autofocus: true,
      decoration: const InputDecoration(
        hintText: 'Search todos...',
        border: InputBorder.none,
      ),
      onChanged: (query) {
        context.read<TodoBloc>().add(TodoSearchChanged(query));
      },
    );
  }

  Widget _buildBody(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        if (state.status == TodoStatus.loading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == TodoStatus.failure) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: ${state.errorMessage}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<TodoBloc>().add(const TodosLoaded());
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        // Check empty states
        if (state.emptyStateType != EmptyStateType.none) {
          return EmptyState(
            type: state.emptyStateType,
            onClearFilters: state.hasActiveFilters
                ? () =>
                    context.read<TodoBloc>().add(const TodoFilterCleared())
                : null,
          );
        }

        return _buildGroupedList(context, state);
      },
    );
  }

  Widget _buildGroupedList(BuildContext context, TodoState state) {
    final pendingTodos = state.pendingTodos;
    final completedTodos = state.completedTodos;

    return CustomScrollView(
      slivers: [
        // Active filter chips
        if (state.hasSearchOrFilter)
          SliverToBoxAdapter(
            child: _buildActiveFiltersBar(context, state),
          ),

        // Pending section
        if (pendingTodos.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Pending',
              count: pendingTodos.length,
            ),
          ),
          SliverList(
            delegate: SliverChildBuilderDelegate(
              (context, index) => _TodoListItem(todo: pendingTodos[index]),
              childCount: pendingTodos.length,
            ),
          ),
        ],

        // Completed section
        if (completedTodos.isNotEmpty) ...[
          SliverToBoxAdapter(
            child: SectionHeader(
              title: 'Completed',
              count: completedTodos.length,
              isCollapsed: state.isCompletedSectionCollapsed,
              onToggle: () {
                context
                    .read<TodoBloc>()
                    .add(const TodoCompletedSectionToggled());
              },
            ),
          ),
          if (!state.isCompletedSectionCollapsed)
            SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) => _TodoListItem(todo: completedTodos[index]),
                childCount: completedTodos.length,
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildActiveFiltersBar(BuildContext context, TodoState state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          if (state.hasActiveSearch)
            Chip(
              label: Text('Search: "${state.searchQuery}"'),
              onDeleted: () {
                _searchController.clear();
                _isSearching.value = false;
                context.read<TodoBloc>().add(const TodoSearchChanged(''));
              },
              deleteIcon: const Icon(Icons.close, size: 18),
            ),
          if (state.hasActiveFilters)
            Chip(
              label: const Text('Filters active'),
              onDeleted: () {
                context.read<TodoBloc>().add(const TodoFilterCleared());
              },
              deleteIcon: const Icon(Icons.close, size: 18),
            ),
        ],
      ),
    );
  }

  void _showAddTodoSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<TodoBloc>(),
        child: const AddTodoSheet(),
      ),
    );
  }

  void _showFilterSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<TodoBloc>(),
        child: const FilterSheet(),
      ),
    );
  }

  void _showUndoSnackBar(BuildContext context, Todo deletedTodo) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted "${deletedTodo.title}"'),
        duration: const Duration(seconds: 5),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            context.read<TodoBloc>().add(const TodoDeleteUndone());
          },
        ),
      ),
    );
  }
}

class _TodoListItem extends StatelessWidget {
  final Todo todo;

  const _TodoListItem({required this.todo});

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<AppThemeExtension>()!;

    return Dismissible(
      key: Key(todo.id),
      direction: DismissDirection.horizontal,
      confirmDismiss: (direction) async {
        if (direction == DismissDirection.startToEnd) {
          // Swipe right: toggle completion
          context.read<TodoBloc>().add(TodoToggled(todo.id));
          return false; // Don't dismiss
        }
        // Swipe left: archive
        return true;
      },
      onDismissed: (_) {
        context.read<TodoBloc>().add(TodoArchived(todo.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Archived "${todo.title}"'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                context.read<TodoBloc>().add(TodoRestored(todo.id));
              },
            ),
          ),
        );
      },
      background: Container(
        color: themeExt.completeSwipeBackground,
        alignment: Alignment.centerLeft,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Icon(
          todo.isCompleted ? Icons.replay : Icons.check,
          color: Colors.white,
        ),
      ),
      secondaryBackground: Container(
        color: Colors.amber.shade700,
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: const Icon(Icons.archive_outlined, color: Colors.white),
      ),
      child: GestureDetector(
        onLongPressStart: (details) =>
            _showContextMenu(context, details.globalPosition),
        child: ListTile(
          leading: Checkbox(
            value: todo.isCompleted,
            onChanged: (_) {
              context.read<TodoBloc>().add(TodoToggled(todo.id));
            },
          ),
          title: Text(
            todo.title,
            style: TextStyle(
              decoration: todo.isCompleted ? TextDecoration.lineThrough : null,
              color: todo.isCompleted
                  ? Theme.of(context).colorScheme.onSurfaceVariant
                  : null,
            ),
          ),
          subtitle: _buildSubtitle(context, themeExt),
          trailing: _buildPriorityIndicator(themeExt),
          onTap: () => context.push('/todo/${todo.id}'),
        ),
      ),
    );
  }

  Widget? _buildSubtitle(BuildContext context, AppThemeExtension themeExt) {
    final parts = <Widget>[];

    // Description preview
    if (todo.description != null && todo.description!.isNotEmpty) {
      parts.add(Text(
        todo.description!,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ));
    }

    // Due date and estimate row
    final metaRow = <Widget>[];

    // Due date with color coding
    if (todo.dueDate != null) {
      final dueColor = themeExt.colorForDueDate(todo.dueDate, todo.isCompleted);
      final dueText = _formatDueDate(todo.dueDate!);

      metaRow.add(Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.schedule,
            size: 14,
            color: dueColor ?? Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: 4),
          Text(
            dueText,
            style: TextStyle(
              color: dueColor,
              fontWeight: dueColor != null ? FontWeight.w500 : null,
            ),
          ),
        ],
      ));
    }

    // Pomodoro estimate
    if (todo.estimatedPomodoros > 0) {
      if (metaRow.isNotEmpty) {
        metaRow.add(const SizedBox(width: 12));
      }
      metaRow.add(PomodoroEstimateDisplay(value: todo.estimatedPomodoros));
    }

    if (metaRow.isNotEmpty) {
      parts.add(Row(children: metaRow));
    }

    if (parts.isEmpty) return null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: parts,
    );
  }

  Widget? _buildPriorityIndicator(AppThemeExtension themeExt) {
    if (todo.priority == 1) return null; // Don't show for low priority

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: themeExt.colorForPriority(todo.priority),
      ),
    );
  }

  String _formatDueDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dueDay = DateTime(date.year, date.month, date.day);
    final diff = dueDay.difference(today).inDays;
    final hasTime = date.hour != 0 || date.minute != 0;

    String dateStr;
    if (diff < 0) {
      dateStr = 'Overdue';
    } else if (diff == 0) {
      dateStr = 'Today';
    } else if (diff == 1) {
      dateStr = 'Tomorrow';
    } else if (diff < 7) {
      dateStr = 'In $diff days';
    } else {
      dateStr = '${date.day}/${date.month}/${date.year}';
    }

    if (hasTime && diff >= 0) {
      final hour = date.hour % 12 == 0 ? 12 : date.hour % 12;
      final minute = date.minute.toString().padLeft(2, '0');
      final period = date.hour < 12 ? 'AM' : 'PM';
      return '$dateStr at $hour:$minute $period';
    }

    return dateStr;
  }

  void _showContextMenu(BuildContext context, Offset position) {
    HapticFeedback.mediumImpact();

    final RenderBox overlay =
        Overlay.of(context).context.findRenderObject() as RenderBox;

    showMenu<String>(
      context: context,
      position: RelativeRect.fromRect(
        Rect.fromLTWH(position.dx, position.dy, 0, 0),
        Offset.zero & overlay.size,
      ),
      items: [
        PopupMenuItem(
          value: 'toggle',
          child: ListTile(
            leading: Icon(
              todo.isCompleted ? Icons.undo : Icons.check_circle_outline,
            ),
            title: Text(
              todo.isCompleted ? 'Mark Incomplete' : 'Mark Complete',
            ),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'edit',
          child: ListTile(
            leading: const Icon(Icons.edit_outlined),
            title: const Text('Edit'),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        PopupMenuItem(
          value: 'duplicate',
          child: ListTile(
            leading: const Icon(Icons.copy_outlined),
            title: const Text('Duplicate'),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
        const PopupMenuDivider(),
        PopupMenuItem(
          value: 'archive',
          child: ListTile(
            leading: Icon(
              Icons.archive_outlined,
              color: Colors.amber.shade700,
            ),
            title: Text(
              'Archive',
              style: TextStyle(color: Colors.amber.shade700),
            ),
            dense: true,
            contentPadding: EdgeInsets.zero,
          ),
        ),
      ],
    ).then((value) {
      if (value == null || !context.mounted) return;
      _handleMenuAction(context, value);
    });
  }

  void _handleMenuAction(BuildContext context, String action) {
    switch (action) {
      case 'toggle':
        context.read<TodoBloc>().add(TodoToggled(todo.id));
        break;
      case 'edit':
        context.push('/todo/${todo.id}/edit');
        break;
      case 'duplicate':
        context.read<TodoBloc>().add(TodoDuplicated(todo.id));
        break;
      case 'archive':
        context.read<TodoBloc>().add(TodoArchived(todo.id));
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Archived "${todo.title}"'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                context.read<TodoBloc>().add(TodoRestored(todo.id));
              },
            ),
          ),
        );
        break;
    }
  }
}
