import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/focus/focus_bloc.dart';
import '../bloc/focus/focus_event.dart';
import '../bloc/focus/focus_state.dart';

/// Compact sprint progress display for the home page header.
class SprintProgressCompact extends StatelessWidget {
  const SprintProgressCompact({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<FocusBloc, FocusState>(
      builder: (context, state) {
        if (state.status == FocusStatus.initial) {
          context.read<FocusBloc>().add(const FocusInitialized());
          return const SizedBox.shrink();
        }

        if (state.currentSprint == null) {
          return const SizedBox.shrink();
        }

        final target = state.currentSprint!.targetPomodoros;
        final completed = state.sprintProgress;

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$completed/$target',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            const SizedBox(width: 8),
            SizedBox(
              width: 60,
              height: 6,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: state.sprintProgressPercent,
                  backgroundColor:
                      Theme.of(context).colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Detailed sprint progress widget with ring visualization.
class SprintProgressCard extends StatelessWidget {
  const SprintProgressCard({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocBuilder<FocusBloc, FocusState>(
      builder: (context, state) {
        if (state.status == FocusStatus.initial) {
          context.read<FocusBloc>().add(const FocusInitialized());
          return const SizedBox.shrink();
        }

        if (state.currentSprint == null) {
          return _buildEmptyState(context);
        }

        final target = state.currentSprint!.targetPomodoros;
        final completed = state.sprintProgress;
        final percent = (state.sprintProgressPercent * 100).toInt();

        return Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "This Week's Sprint",
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // Progress ring
                    SizedBox(
                      width: 80,
                      height: 80,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          CircularProgressIndicator(
                            value: state.sprintProgressPercent,
                            strokeWidth: 8,
                            backgroundColor: theme.colorScheme.surfaceContainerHighest,
                          ),
                          Text(
                            '$percent%',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 24),
                    // Stats
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$completed of $target pomodoros',
                            style: theme.textTheme.bodyLarge,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Today: ${state.completedPomodorosToday} completed',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(
              Icons.timer_outlined,
              size: 48,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: 8),
            Text(
              'No sprint active',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              'Start a focus session to begin your sprint',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
