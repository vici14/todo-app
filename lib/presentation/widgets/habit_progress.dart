import 'package:flutter/material.dart';

enum HabitProgressStatus { onTrack, behind, critical }

/// Calculates habit progress status based on completions vs target.
HabitProgressStatus calculateProgressStatus({
  required int completed,
  required int target,
  required int dayOfWeek,
}) {
  if (completed == 0 && dayOfWeek > 2) {
    return HabitProgressStatus.critical;
  }

  final expectedProgress = (target * dayOfWeek / 7).ceil();
  if (completed >= expectedProgress) {
    return HabitProgressStatus.onTrack;
  }
  return HabitProgressStatus.behind;
}

/// Returns color for progress status.
Color colorForStatus(HabitProgressStatus status, ColorScheme colorScheme) {
  switch (status) {
    case HabitProgressStatus.onTrack:
      return Colors.green;
    case HabitProgressStatus.behind:
      return Colors.amber;
    case HabitProgressStatus.critical:
      return colorScheme.error;
  }
}

/// Progress dots showing habit completion progress.
class HabitProgressDots extends StatelessWidget {
  final int completed;
  final int target;

  const HabitProgressDots({
    super.key,
    required this.completed,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dayOfWeek = DateTime.now().weekday;
    final status = calculateProgressStatus(
      completed: completed,
      target: target,
      dayOfWeek: dayOfWeek,
    );
    final activeColor = colorForStatus(status, colorScheme);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(target, (index) {
        final isCompleted = index < completed;
        return Padding(
          padding: const EdgeInsets.only(right: 4),
          child: Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted ? activeColor : null,
              border: isCompleted
                  ? null
                  : Border.all(
                      color: colorScheme.outlineVariant,
                      width: 1.5,
                    ),
            ),
          ),
        );
      }),
    );
  }
}

/// Linear progress bar for habit.
class HabitProgressBar extends StatelessWidget {
  final int completed;
  final int target;

  const HabitProgressBar({
    super.key,
    required this.completed,
    required this.target,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final dayOfWeek = DateTime.now().weekday;
    final status = calculateProgressStatus(
      completed: completed,
      target: target,
      dayOfWeek: dayOfWeek,
    );
    final color = colorForStatus(status, colorScheme);
    final progress = target > 0 ? (completed / target).clamp(0.0, 1.0) : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: colorScheme.surfaceContainerHighest,
            valueColor: AlwaysStoppedAnimation(color),
            minHeight: 6,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$completed of $target this week',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
        ),
      ],
    );
  }
}

/// Complete habit card with progress and tap-to-complete.
class HabitCard extends StatelessWidget {
  final String title;
  final String? description;
  final int completed;
  final int target;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onComplete;

  const HabitCard({
    super.key,
    required this.title,
    this.description,
    required this.completed,
    required this.target,
    this.onTap,
    this.onLongPress,
    this.onComplete,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isTargetMet = completed >= target;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            decoration:
                                isTargetMet ? TextDecoration.lineThrough : null,
                            color: isTargetMet
                                ? colorScheme.onSurfaceVariant
                                : null,
                          ),
                        ),
                        if (description != null && description!.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            description!,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (onComplete != null)
                    IconButton(
                      onPressed: isTargetMet ? null : onComplete,
                      icon: Icon(
                        isTargetMet
                            ? Icons.check_circle
                            : Icons.check_circle_outline,
                        color: isTargetMet ? Colors.green : colorScheme.primary,
                      ),
                      tooltip: isTargetMet ? 'Target met!' : 'Complete',
                    ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(child: HabitProgressDots(completed: completed, target: target)),
                  Text(
                    '$completed/$target',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Archived habit card with restore option.
class ArchivedHabitCard extends StatelessWidget {
  final String title;
  final String? description;
  final int target;
  final VoidCallback? onRestore;

  const ArchivedHabitCard({
    super.key,
    required this.title,
    this.description,
    required this.target,
    this.onRestore,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      color: colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '$target times per week',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (onRestore != null)
              TextButton(
                onPressed: onRestore,
                child: const Text('Restore'),
              ),
          ],
        ),
      ),
    );
  }
}
