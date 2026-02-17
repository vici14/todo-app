import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/value_objects/todo_filter.dart';
import '../../domain/value_objects/todo_sort.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';

class FilterSheet extends StatelessWidget {
  const FilterSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          minChildSize: 0.4,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(context, state),
                  const SizedBox(height: 24),
                  _buildSortSection(context, state),
                  const Divider(height: 32),
                  _buildStatusFilter(context, state),
                  const SizedBox(height: 16),
                  _buildPriorityFilter(context, state),
                  const SizedBox(height: 16),
                  _buildDueDateFilter(context, state),
                  const SizedBox(height: 24),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, TodoState state) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          'Filter & Sort',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        if (state.hasActiveFilters)
          TextButton(
            onPressed: () {
              context.read<TodoBloc>().add(const TodoFilterCleared());
            },
            child: const Text('Clear Filters'),
          ),
      ],
    );
  }

  Widget _buildSortSection(BuildContext context, TodoState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Sort By',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _SortChip(
              label: 'Created',
              field: TodoSortField.createdAt,
              currentSort: state.sort,
            ),
            _SortChip(
              label: 'Due Date',
              field: TodoSortField.dueDate,
              currentSort: state.sort,
            ),
            _SortChip(
              label: 'Priority',
              field: TodoSortField.priority,
              currentSort: state.sort,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildStatusFilter(BuildContext context, TodoState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Status',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TodoStatusFilter.values.map((status) {
            return FilterChip(
              label: Text(_statusLabel(status)),
              selected: state.filter.status == status,
              onSelected: (_) {
                context.read<TodoBloc>().add(
                      TodoFilterChanged(state.filter.copyWith(status: status)),
                    );
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildPriorityFilter(BuildContext context, TodoState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Priority',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TodoPriorityFilter.values.map((priority) {
            return FilterChip(
              label: Text(_priorityLabel(priority)),
              selected: state.filter.priority == priority,
              onSelected: (_) {
                context.read<TodoBloc>().add(
                      TodoFilterChanged(
                          state.filter.copyWith(priority: priority)),
                    );
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildDueDateFilter(BuildContext context, TodoState state) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Due Date',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: TodoDueDateFilter.values.map((dueDate) {
            return FilterChip(
              label: Text(_dueDateLabel(dueDate)),
              selected: state.filter.dueDate == dueDate,
              onSelected: (_) {
                context.read<TodoBloc>().add(
                      TodoFilterChanged(state.filter.copyWith(dueDate: dueDate)),
                    );
              },
            );
          }).toList(),
        ),
      ],
    );
  }

  String _statusLabel(TodoStatusFilter status) {
    switch (status) {
      case TodoStatusFilter.all:
        return 'All';
      case TodoStatusFilter.pending:
        return 'Pending';
      case TodoStatusFilter.completed:
        return 'Completed';
    }
  }

  String _priorityLabel(TodoPriorityFilter priority) {
    switch (priority) {
      case TodoPriorityFilter.all:
        return 'All';
      case TodoPriorityFilter.high:
        return 'High';
      case TodoPriorityFilter.medium:
        return 'Medium';
      case TodoPriorityFilter.low:
        return 'Low';
    }
  }

  String _dueDateLabel(TodoDueDateFilter dueDate) {
    switch (dueDate) {
      case TodoDueDateFilter.all:
        return 'All';
      case TodoDueDateFilter.overdue:
        return 'Overdue';
      case TodoDueDateFilter.today:
        return 'Today';
      case TodoDueDateFilter.upcoming:
        return 'Next 7 Days';
      case TodoDueDateFilter.noDueDate:
        return 'No Due Date';
    }
  }
}

class _SortChip extends StatelessWidget {
  final String label;
  final TodoSortField field;
  final TodoSort currentSort;

  const _SortChip({
    required this.label,
    required this.field,
    required this.currentSort,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = currentSort.field == field;
    final isAscending = currentSort.order == TodoSortOrder.ascending;

    return ChoiceChip(
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label),
          if (isSelected) ...[
            const SizedBox(width: 4),
            Icon(
              isAscending ? Icons.arrow_upward : Icons.arrow_downward,
              size: 16,
            ),
          ],
        ],
      ),
      selected: isSelected,
      onSelected: (_) {
        final bloc = context.read<TodoBloc>();
        if (isSelected) {
          // Toggle order
          bloc.add(TodoSortChanged(currentSort.toggleOrder()));
        } else {
          // Change field, default to descending
          bloc.add(TodoSortChanged(TodoSort(
            field: field,
            order: TodoSortOrder.descending,
          )));
        }
      },
    );
  }
}
