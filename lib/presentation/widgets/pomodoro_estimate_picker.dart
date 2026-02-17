import 'package:flutter/material.dart';

/// Quick-select widget for choosing pomodoro estimates.
class PomodoroEstimatePicker extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final bool compact;

  const PomodoroEstimatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.compact = false,
  });

  static const List<int> _quickOptions = [0, 1, 2, 3, 4, 8];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (compact) {
      return _buildCompact(context, theme);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              Icons.timer_outlined,
              size: 18,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(width: 8),
            Text(
              'Estimated pomodoros',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: _quickOptions.map((option) {
            final isSelected = value == option;
            return ChoiceChip(
              label: Text(option == 0 ? 'None' : '$option'),
              selected: isSelected,
              onSelected: (_) => onChanged(option),
              avatar: option > 0
                  ? Text(
                      '🍅',
                      style: TextStyle(fontSize: isSelected ? 14 : 12),
                    )
                  : null,
            );
          }).toList(),
        ),
      ],
    );
  }

  Widget _buildCompact(BuildContext context, ThemeData theme) {
    return InkWell(
      onTap: () => _showPicker(context),
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('🍅', style: TextStyle(fontSize: 14)),
            const SizedBox(width: 4),
            Text(
              value == 0 ? '-' : '$value',
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 2),
            Icon(
              Icons.arrow_drop_down,
              size: 18,
              color: theme.colorScheme.outline,
            ),
          ],
        ),
      ),
    );
  }

  void _showPicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Estimated pomodoros',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _quickOptions.map((option) {
                final isSelected = value == option;
                return ChoiceChip(
                  label: Text(option == 0 ? 'None' : '$option'),
                  selected: isSelected,
                  onSelected: (_) {
                    onChanged(option);
                    Navigator.pop(ctx);
                  },
                  avatar: option > 0
                      ? Text(
                          '🍅',
                          style: TextStyle(fontSize: isSelected ? 14 : 12),
                        )
                      : null,
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

/// Inline display of pomodoro estimate (for list items).
class PomodoroEstimateDisplay extends StatelessWidget {
  final int value;

  const PomodoroEstimateDisplay({
    super.key,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    if (value <= 0) return const SizedBox.shrink();

    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primaryContainer.withAlpha(128),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text('🍅', style: TextStyle(fontSize: 10)),
          const SizedBox(width: 2),
          Text(
            '$value',
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onPrimaryContainer,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
