import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../bloc/focus/focus_bloc.dart';
import '../bloc/focus/focus_event.dart';
import '../bloc/focus/focus_state.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_state.dart';

class FocusTimerPage extends StatefulWidget {
  const FocusTimerPage({super.key});

  @override
  State<FocusTimerPage> createState() => _FocusTimerPageState();
}

class _FocusTimerPageState extends State<FocusTimerPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    context.read<FocusBloc>().add(const FocusInitialized());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final isInForeground = state == AppLifecycleState.resumed;
    context.read<FocusBloc>().add(FocusAppLifecycleChanged(isInForeground));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => context.pop(),
        ),
        title: const Text('Focus Timer'),
        actions: [
          BlocBuilder<FocusBloc, FocusState>(
            builder: (context, state) {
              return TextButton.icon(
                onPressed: () => _showSprintSettingsSheet(context, state),
                icon: const Icon(Icons.flag_outlined, size: 18),
                label: Text(
                  '${state.sprintProgress}/${state.currentSprint?.targetPomodoros ?? 20}',
                ),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<FocusBloc, FocusState>(
        builder: (context, state) {
          if (state.status == FocusStatus.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.status == FocusStatus.error) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48),
                  const SizedBox(height: 16),
                  Text(state.errorMessage ?? 'Something went wrong'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () =>
                        context.read<FocusBloc>().add(const FocusInitialized()),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildSessionTypeLabel(context, state),
                          const SizedBox(height: 24),
                          _buildTimer(context, state),
                          const SizedBox(height: 24),
                          _buildTodoInfo(context, state),
                          const SizedBox(height: 32),
                          _buildControls(context, state),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildBottomStats(context, state),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildSessionTypeLabel(BuildContext context, FocusState state) {
    final theme = Theme.of(context);
    final color = _getSessionColor(state);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color.withAlpha(30),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        state.sessionTypeLabel,
        style: theme.textTheme.titleMedium?.copyWith(
          color: color,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTimer(BuildContext context, FocusState state) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size.width * 0.7;
    final color = _getSessionColor(state);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Background circle
          CustomPaint(
            size: Size(size, size),
            painter: _TimerPainter(
              progress: state.timerProgress,
              color: color,
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              strokeWidth: 12,
            ),
          ),
          // Time display
          Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                state.formattedTime,
                style: theme.textTheme.displayLarge?.copyWith(
                  fontWeight: FontWeight.w300,
                  letterSpacing: 2,
                ),
              ),
              if (state.timerStatus == TimerStatus.paused)
                Text(
                  'PAUSED',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.outline,
                    letterSpacing: 2,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTodoInfo(BuildContext context, FocusState state) {
    final theme = Theme.of(context);

    if (state.selectedTodo != null) {
      return GestureDetector(
        onTap: state.canStartSession ? () => _showTodoSelector(context) : null,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.task_alt,
                size: 20,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  state.selectedTodo!.title,
                  style: theme.textTheme.bodyLarge,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (state.canStartSession) ...[
                const SizedBox(width: 8),
                Icon(
                  Icons.edit,
                  size: 16,
                  color: theme.colorScheme.outline,
                ),
              ],
            ],
          ),
        ),
      );
    }

    if (state.canStartSession) {
      return TextButton.icon(
        onPressed: () => _showTodoSelector(context),
        icon: const Icon(Icons.add_task),
        label: const Text('Select a task (optional)'),
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildControls(BuildContext context, FocusState state) {
    return switch (state.timerStatus) {
      TimerStatus.idle => _buildIdleControls(context, state),
      TimerStatus.running => _buildRunningControls(context),
      TimerStatus.paused => _buildPausedControls(context),
      TimerStatus.completed => _buildCompletedControls(context, state),
    };
  }

  Widget _buildIdleControls(BuildContext context, FocusState state) {
    return Column(
      children: [
        FilledButton.icon(
          onPressed: () =>
              context.read<FocusBloc>().add(const FocusSessionStarted()),
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start Focus'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: () => context
                  .read<FocusBloc>()
                  .add(const FocusBreakStarted(isLong: false)),
              child: const Text('Short Break'),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: () => context
                  .read<FocusBloc>()
                  .add(const FocusBreakStarted(isLong: true)),
              child: const Text('Long Break'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRunningControls(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: () =>
              context.read<FocusBloc>().add(const FocusSessionCancelled()),
          icon: const Icon(Icons.stop),
          label: const Text('Cancel'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
        ),
        const SizedBox(width: 16),
        FilledButton.icon(
          onPressed: () =>
              context.read<FocusBloc>().add(const FocusSessionPaused()),
          icon: const Icon(Icons.pause),
          label: const Text('Pause'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildPausedControls(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        OutlinedButton.icon(
          onPressed: () =>
              context.read<FocusBloc>().add(const FocusSessionCancelled()),
          icon: const Icon(Icons.stop),
          label: const Text('Cancel'),
          style: OutlinedButton.styleFrom(
            foregroundColor: Theme.of(context).colorScheme.error,
          ),
        ),
        const SizedBox(width: 16),
        FilledButton.icon(
          onPressed: () =>
              context.read<FocusBloc>().add(const FocusSessionResumed()),
          icon: const Icon(Icons.play_arrow),
          label: const Text('Resume'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
        ),
      ],
    );
  }

  Widget _buildCompletedControls(BuildContext context, FocusState state) {
    final suggestLongBreak = state.shouldSuggestLongBreak;

    return Column(
      children: [
        Icon(
          Icons.celebration,
          size: 48,
          color: Theme.of(context).colorScheme.primary,
        ),
        const SizedBox(height: 16),
        Text(
          'Session Complete!',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () =>
              context.read<FocusBloc>().add(const FocusSessionStarted()),
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start Next Focus'),
          style: FilledButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            OutlinedButton(
              onPressed: () => context
                  .read<FocusBloc>()
                  .add(const FocusBreakStarted(isLong: false)),
              style: suggestLongBreak ? null : OutlinedButton.styleFrom(
                side: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ),
              child: const Text('Short Break'),
            ),
            const SizedBox(width: 12),
            OutlinedButton(
              onPressed: () => context
                  .read<FocusBloc>()
                  .add(const FocusBreakStarted(isLong: true)),
              style: suggestLongBreak ? OutlinedButton.styleFrom(
                side: BorderSide(
                  color: Theme.of(context).colorScheme.primary,
                  width: 2,
                ),
              ) : null,
              child: Text(suggestLongBreak ? 'Long Break (recommended)' : 'Long Break'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomStats(BuildContext context, FocusState state) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _StatItem(
            icon: Icons.local_fire_department,
            label: 'Today',
            value: '${state.completedPomodorosToday}',
          ),
          _StatItem(
            icon: Icons.repeat,
            label: 'Streak',
            value: '${state.pomodoroCount}',
          ),
          _StatItem(
            icon: Icons.flag,
            label: 'Weekly Goal',
            value: '${(state.sprintProgressPercent * 100).round()}%',
          ),
        ],
      ),
    );
  }

  Color _getSessionColor(FocusState state) {
    final theme = Theme.of(context);
    if (state.activeSession == null) {
      return theme.colorScheme.primary;
    }
    return switch (state.activeSession!.type) {
      _ when state.activeSession!.type.index == 0 => theme.colorScheme.primary,
      _ when state.activeSession!.type.index == 1 => theme.colorScheme.tertiary,
      _ => theme.colorScheme.secondary,
    };
  }

  void _showTodoSelector(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => BlocBuilder<TodoBloc, TodoState>(
        builder: (context, todoState) {
          final pendingTodos = todoState.pendingTodos;

          return Container(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Select a task',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      TextButton(
                        onPressed: () {
                          context
                              .read<FocusBloc>()
                              .add(const FocusTodoSelected(null));
                          Navigator.pop(ctx);
                        },
                        child: const Text('Clear'),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                if (pendingTodos.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(32),
                    child: Center(
                      child: Text('No pending tasks'),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.builder(
                      shrinkWrap: true,
                      itemCount: pendingTodos.length,
                      itemBuilder: (context, index) {
                        final todo = pendingTodos[index];
                        return ListTile(
                          leading: const Icon(Icons.task_alt_outlined),
                          title: Text(todo.title),
                          subtitle: todo.estimatedPomodoros > 0
                              ? Text('${todo.estimatedPomodoros} pomodoros')
                              : null,
                          onTap: () {
                            context
                                .read<FocusBloc>()
                                .add(FocusTodoSelected(todo.id));
                            Navigator.pop(ctx);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showSprintSettingsSheet(BuildContext context, FocusState state) {
    final currentTarget = state.currentSprint?.targetPomodoros ?? 20;
    final target = ValueNotifier<int>(currentTarget);

    showModalBottomSheet(
      context: context,
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Weekly Sprint Goal',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(
                'Set your target number of pomodoros for this week.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.outline,
                    ),
              ),
              const SizedBox(height: 24),
              ValueListenableBuilder<int>(
                valueListenable: target,
                builder: (context, targetValue, _) => Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    IconButton.filled(
                      onPressed: targetValue > 1
                          ? () => target.value--
                          : null,
                      icon: const Icon(Icons.remove),
                    ),
                    const SizedBox(width: 24),
                    Text(
                      '$targetValue',
                      style: Theme.of(context).textTheme.displaySmall,
                    ),
                    const SizedBox(width: 24),
                    IconButton.filled(
                      onPressed: targetValue < 100
                          ? () => target.value++
                          : null,
                      icon: const Icon(Icons.add),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () {
                    context
                        .read<FocusBloc>()
                        .add(SprintTargetUpdated(target.value));
                    Navigator.pop(ctx);
                  },
                  child: const Text('Save'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _StatItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _StatItem({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(height: 4),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.outline,
          ),
        ),
      ],
    );
  }
}

class _TimerPainter extends CustomPainter {
  final double progress;
  final Color color;
  final Color backgroundColor;
  final double strokeWidth;

  _TimerPainter({
    required this.progress,
    required this.color,
    required this.backgroundColor,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;

    // Background circle
    final bgPaint = Paint()
      ..color = backgroundColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, bgPaint);

    // Progress arc
    final progressPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    const startAngle = -math.pi / 2; // Start from top
    final sweepAngle = 2 * math.pi * progress;

    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      startAngle,
      sweepAngle,
      false,
      progressPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _TimerPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.color != color ||
        oldDelegate.backgroundColor != backgroundColor;
  }
}
