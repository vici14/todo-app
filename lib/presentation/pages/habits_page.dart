import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../domain/entities/habit.dart';
import '../bloc/habit/habit_bloc.dart';
import '../bloc/habit/habit_event.dart';
import '../bloc/habit/habit_state.dart';
import '../widgets/add_habit_sheet.dart';
import '../widgets/habit_progress.dart';

class HabitsPage extends StatelessWidget {
  const HabitsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<HabitBloc, HabitState>(
      listenWhen: (prev, curr) =>
          prev.recentCompletion != curr.recentCompletion &&
          curr.recentCompletion != null,
      listener: (context, state) {
        _showUndoSnackBar(context, state);
      },
      child: Scaffold(
        appBar: _buildAppBar(context),
        body: _buildBody(context),
        floatingActionButton: FloatingActionButton(
          heroTag: 'habits_fab',
          onPressed: () => _showAddHabitSheet(context),
          child: const Icon(Icons.add),
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    return AppBar(
      title: const Text('Habits'),
      actions: [
        BlocBuilder<HabitBloc, HabitState>(
          builder: (context, state) {
            final hasArchived = state.archivedHabits.isNotEmpty;
            if (!hasArchived && !state.showArchived) return const SizedBox();

            return IconButton(
              icon: Icon(
                state.showArchived
                    ? Icons.visibility_off_outlined
                    : Icons.archive_outlined,
              ),
              tooltip: state.showArchived ? 'Hide archived' : 'Show archived',
              onPressed: () {
                context.read<HabitBloc>().add(const ArchivedHabitsToggled());
              },
            );
          },
        ),
      ],
    );
  }

  Widget _buildBody(BuildContext context) {
    return BlocBuilder<HabitBloc, HabitState>(
      builder: (context, state) {
        if (state.status == HabitStatus.loading ||
            state.status == HabitStatus.initial) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state.status == HabitStatus.error) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: ${state.errorMessage}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.read<HabitBloc>().add(const HabitsLoaded());
                  },
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        final habits = state.displayedHabits;

        if (habits.isEmpty) {
          return _buildEmptyState(context, state.showArchived);
        }

        return ListView.builder(
          padding: const EdgeInsets.symmetric(vertical: 8),
          itemCount: habits.length,
          itemBuilder: (context, index) {
            final habit = habits[index];
            if (state.showArchived) {
              return ArchivedHabitCard(
                title: habit.title,
                description: habit.description,
                target: habit.weeklyTarget,
                onRestore: () {
                  context.read<HabitBloc>().add(HabitRestored(habit.id));
                },
              );
            }

            return HabitCard(
              title: habit.title,
              description: habit.description,
              completed: state.progressFor(habit.id),
              target: habit.weeklyTarget,
              onTap: () => context.push('/habits/${habit.id}'),
              onLongPress: () => _showContextMenu(context, habit),
              onComplete: () {
                context.read<HabitBloc>().add(HabitCompleted(habit.id));
              },
            );
          },
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, bool showArchived) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              showArchived ? Icons.archive_outlined : Icons.self_improvement,
              size: 64,
              color: colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              showArchived ? 'No archived habits' : 'No habits yet',
              style: theme.textTheme.titleLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              showArchived
                  ? 'Archived habits will appear here'
                  : 'Create a habit to start building\nbetter routines',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showAddHabitSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => BlocProvider.value(
        value: context.read<HabitBloc>(),
        child: const AddHabitSheet(),
      ),
    );
  }

  void _showContextMenu(BuildContext context, Habit habit) {
    HapticFeedback.mediumImpact();

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.edit_outlined),
              title: const Text('Edit'),
              onTap: () {
                Navigator.pop(context);
                context.push('/habits/${habit.id}');
              },
            ),
            ListTile(
              leading: Icon(
                Icons.archive_outlined,
                color: Colors.amber.shade700,
              ),
              title: Text(
                'Archive',
                style: TextStyle(color: Colors.amber.shade700),
              ),
              onTap: () {
                Navigator.pop(context);
                _confirmArchive(context, habit);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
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
            },
            child: const Text('Archive'),
          ),
        ],
      ),
    );
  }

  void _showUndoSnackBar(BuildContext context, HabitState state) {
    final completion = state.recentCompletion;
    if (completion == null) return;

    final habit = state.habits.firstWhere(
      (h) => h.id == completion.habitId,
      orElse: () => state.habits.first,
    );

    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Completed "${habit.title}"'),
        duration: const Duration(seconds: 4),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            context.read<HabitBloc>().add(
                  HabitCompletionUndone(
                    completion.id,
                    habitId: completion.habitId,
                  ),
                );
          },
        ),
      ),
    );
  }
}
