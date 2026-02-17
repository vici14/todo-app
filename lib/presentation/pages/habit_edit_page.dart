import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/habit.dart';
import '../bloc/habit/habit_bloc.dart';
import '../bloc/habit/habit_event.dart';
import '../bloc/habit/habit_state.dart';
import '../widgets/habit_progress.dart';

class HabitEditPage extends StatefulWidget {
  final String habitId;

  const HabitEditPage({super.key, required this.habitId});

  @override
  State<HabitEditPage> createState() => _HabitEditPageState();
}

class _HabitEditPageState extends State<HabitEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _weeklyTarget = ValueNotifier<int>(3);
  bool _isInitialized = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _weeklyTarget.dispose();
    super.dispose();
  }

  void _initializeFromHabit(Habit habit) {
    if (_isInitialized) return;
    _isInitialized = true;
    _titleController.text = habit.title;
    _descriptionController.text = habit.description ?? '';
    _weeklyTarget.value = habit.weeklyTarget;
  }

  void _save(Habit original) {
    if (!_formKey.currentState!.validate()) return;

    final description = _descriptionController.text.trim();
    final updated = original.copyWith(
      title: _titleController.text.trim(),
      description: description.isEmpty ? null : description,
      weeklyTarget: _weeklyTarget.value,
      updatedAt: DateTime.now(),
    );

    context.read<HabitBloc>().add(HabitUpdated(updated));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<HabitBloc, HabitState>(
      builder: (context, state) {
        final habit = state.habits.where((h) => h.id == widget.habitId).firstOrNull;

        if (habit == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit Habit')),
            body: const Center(child: Text('Habit not found')),
          );
        }

        _initializeFromHabit(habit);
        final progress = state.progressFor(habit.id);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Edit Habit'),
            actions: [
              TextButton(
                onPressed: () => _save(habit),
                child: const Text('Save'),
              ),
            ],
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Progress card
                _ProgressCard(
                  completed: progress,
                  target: habit.weeklyTarget,
                  onComplete: progress < habit.weeklyTarget
                      ? () {
                          context.read<HabitBloc>().add(
                                HabitCompleted(habit.id),
                              );
                        }
                      : null,
                ),
                const SizedBox(height: 24),

                // Title
                _SectionLabel(text: 'Title'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    hintText: 'Habit title',
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Title is required';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                // Description
                _SectionLabel(text: 'Description'),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    hintText: 'Optional details',
                  ),
                  textCapitalization: TextCapitalization.sentences,
                  maxLines: 3,
                ),
                const SizedBox(height: 20),

                // Weekly target
                _SectionLabel(text: 'Weekly Target'),
                const SizedBox(height: 12),
                ValueListenableBuilder<int>(
                  valueListenable: _weeklyTarget,
                  builder: (context, target, _) => _TargetSelector(
                    value: target,
                    onChanged: (v) => _weeklyTarget.value = v,
                  ),
                ),
                const SizedBox(height: 32),

                // Archive button
                OutlinedButton.icon(
                  onPressed: () => _confirmArchive(context, habit),
                  icon: const Icon(Icons.archive_outlined),
                  label: const Text('Archive Habit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.amber.shade700,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _confirmArchive(BuildContext context, Habit habit) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Archive habit?'),
        content: Text(
          'Are you sure you want to archive "${habit.title}"? '
          'You can restore it later from the archive.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              context.read<HabitBloc>().add(HabitArchived(habit.id));
              context.pop();
            },
            child: const Text('Archive'),
          ),
        ],
      ),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  final int completed;
  final int target;
  final VoidCallback? onComplete;

  const _ProgressCard({
    required this.completed,
    required this.target,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isTargetMet = completed >= target;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'This Week',
                  style: theme.textTheme.titleMedium,
                ),
                const Spacer(),
                if (isTargetMet)
                  Chip(
                    label: const Text('Target Met!'),
                    backgroundColor: Colors.green.withValues(alpha: 0.2),
                    labelStyle: const TextStyle(color: Colors.green),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            HabitProgressBar(completed: completed, target: target),
            const SizedBox(height: 16),
            if (onComplete != null)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: onComplete,
                  icon: const Icon(Icons.check),
                  label: const Text('Mark Complete'),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String text;

  const _SectionLabel({required this.text});

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontWeight: FontWeight.w600,
          ),
    );
  }
}

class _TargetSelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _TargetSelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton.outlined(
          onPressed: value > 1 ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove),
        ),
        const SizedBox(width: 24),
        Text(
          '$value',
          style: theme.textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 24),
        IconButton.outlined(
          onPressed: value < 7 ? () => onChanged(value + 1) : null,
          icon: const Icon(Icons.add),
        ),
      ],
    );
  }
}
