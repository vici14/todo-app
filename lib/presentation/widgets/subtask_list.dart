import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/subtask.dart';
import '../bloc/subtask_cubit.dart';

class SubtaskList extends StatefulWidget {
  const SubtaskList({super.key});

  @override
  State<SubtaskList> createState() => _SubtaskListState();
}

class _SubtaskListState extends State<SubtaskList> {
  final _addController = TextEditingController();
  final _focusNode = FocusNode();

  @override
  void dispose() {
    _addController.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _addSubtask() {
    if (_addController.text.trim().isEmpty) return;
    context.read<SubtaskCubit>().addSubtask(_addController.text);
    _addController.clear();
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SubtaskCubit, SubtaskState>(
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(context, state),
            const SizedBox(height: 8),
            if (state.isLoading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else ...[
              if (state.hasSubtasks) _buildProgress(context, state),
              _buildSubtaskItems(context, state),
              _buildAddField(context),
            ],
          ],
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, SubtaskState state) {
    return Row(
      children: [
        Text(
          'Subtasks',
          style: Theme.of(context).textTheme.titleMedium,
        ),
        if (state.hasSubtasks) ...[
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${state.completedCount}/${state.totalCount}',
              style: Theme.of(context).textTheme.labelSmall,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProgress(BuildContext context, SubtaskState state) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: LinearProgressIndicator(
          value: state.progress,
          minHeight: 6,
          backgroundColor: Theme.of(context).colorScheme.surfaceContainerHighest,
        ),
      ),
    );
  }

  Widget _buildSubtaskItems(BuildContext context, SubtaskState state) {
    if (state.subtasks.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'No subtasks yet. Add one below.',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      );
    }

    return ReorderableListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: state.subtasks.length,
      onReorder: (oldIndex, newIndex) {
        if (newIndex > oldIndex) newIndex--;
        final items = List<Subtask>.from(state.subtasks);
        final item = items.removeAt(oldIndex);
        items.insert(newIndex, item);
        context.read<SubtaskCubit>().reorderSubtasks(
              items.map((s) => s.id).toList(),
            );
      },
      itemBuilder: (context, index) {
        final subtask = state.subtasks[index];
        return _SubtaskItem(
          key: ValueKey(subtask.id),
          subtask: subtask,
          onToggle: () {
            context.read<SubtaskCubit>().toggleSubtask(subtask.id);
          },
          onDelete: () {
            context.read<SubtaskCubit>().deleteSubtask(subtask.id);
          },
        );
      },
    );
  }

  Widget _buildAddField(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _addController,
              focusNode: _focusNode,
              decoration: InputDecoration(
                hintText: 'Add subtask...',
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _addSubtask(),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: _addSubtask,
            icon: const Icon(Icons.add, size: 20),
            tooltip: 'Add subtask',
          ),
        ],
      ),
    );
  }
}

class _SubtaskItem extends StatelessWidget {
  final Subtask subtask;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  const _SubtaskItem({
    super.key,
    required this.subtask,
    required this.onToggle,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: ListTile(
        dense: true,
        contentPadding: EdgeInsets.zero,
        leading: Checkbox(
          value: subtask.isCompleted,
          onChanged: (_) => onToggle(),
        ),
        title: Text(
          subtask.title,
          style: TextStyle(
            decoration: subtask.isCompleted ? TextDecoration.lineThrough : null,
            color: subtask.isCompleted
                ? Theme.of(context).colorScheme.onSurfaceVariant
                : null,
          ),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.delete_outline, size: 20),
              onPressed: onDelete,
              tooltip: 'Delete subtask',
            ),
            ReorderableDragStartListener(
              index: 0, // Will be overridden by parent
              child: const Icon(Icons.drag_handle, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

/// A compact subtask progress indicator for list views.
class SubtaskProgressChip extends StatelessWidget {
  final int completed;
  final int total;

  const SubtaskProgressChip({
    super.key,
    required this.completed,
    required this.total,
  });

  @override
  Widget build(BuildContext context) {
    if (total == 0) return const SizedBox.shrink();

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.checklist,
          size: 14,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
        const SizedBox(width: 4),
        Text(
          '$completed/$total',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}
