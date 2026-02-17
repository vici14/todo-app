import 'package:flutter/material.dart';

/// A combined date and time picker widget.
/// Shows date picker first, then offers quick time selection or custom time.
class DateTimePicker extends StatelessWidget {
  final DateTime? dateTime;
  final ValueChanged<DateTime?> onChanged;

  const DateTimePicker({
    super.key,
    required this.dateTime,
    required this.onChanged,
  });

  Future<void> _pickDateTime(BuildContext context) async {
    final now = DateTime.now();

    // Step 1: Pick date
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: dateTime ?? now,
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 5)),
    );

    if (pickedDate == null || !context.mounted) return;

    // Step 2: Show time selection dialog
    final pickedTime = await _showTimeSelectionDialog(context, pickedDate);

    if (pickedTime != null) {
      onChanged(DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        pickedTime.hour,
        pickedTime.minute,
      ));
    } else {
      // User skipped time - use date only (midnight)
      onChanged(DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
      ));
    }
  }

  Future<TimeOfDay?> _showTimeSelectionDialog(
    BuildContext context,
    DateTime selectedDate,
  ) async {
    return showModalBottomSheet<TimeOfDay>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => _TimeSelectionSheet(selectedDate: selectedDate),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hasDateTime = dateTime != null;

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () => _pickDateTime(context),
            icon: const Icon(Icons.calendar_today, size: 18),
            label: Text(
              hasDateTime ? formatDateTime(dateTime!) : 'Select due date',
              style: TextStyle(
                color: hasDateTime
                    ? theme.colorScheme.onSurface
                    : theme.colorScheme.onSurface.withValues(alpha: 0.5),
              ),
            ),
            style: OutlinedButton.styleFrom(
              alignment: Alignment.centerLeft,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              side: BorderSide(color: theme.colorScheme.outline),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ),
        if (hasDateTime) ...[
          const SizedBox(width: 8),
          IconButton(
            onPressed: () => onChanged(null),
            icon: const Icon(Icons.close),
            tooltip: 'Clear due date',
            style: IconButton.styleFrom(
              foregroundColor: theme.colorScheme.error,
            ),
          ),
        ],
      ],
    );
  }

  /// Formats a DateTime for display in the picker button.
  static String formatDateTime(DateTime dt) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final date = DateTime(dt.year, dt.month, dt.day);
    final hasTime = dt.hour != 0 || dt.minute != 0;

    String dateStr;
    if (date == today) {
      dateStr = 'Today';
    } else if (date == today.add(const Duration(days: 1))) {
      dateStr = 'Tomorrow';
    } else if (date == today.subtract(const Duration(days: 1))) {
      dateStr = 'Yesterday';
    } else {
      dateStr = '${dt.day}/${dt.month}/${dt.year}';
    }

    if (hasTime) {
      final hour = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final minute = dt.minute.toString().padLeft(2, '0');
      final period = dt.hour < 12 ? 'AM' : 'PM';
      return '$dateStr at $hour:$minute $period';
    }

    return dateStr;
  }
}

class _TimeSelectionSheet extends StatelessWidget {
  final DateTime selectedDate;

  const _TimeSelectionSheet({required this.selectedDate});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Set time',
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: 8),
          Text(
            'For ${_formatDate(selectedDate)}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _QuickTimeChip(
                label: 'Morning',
                subtitle: '9:00 AM',
                icon: Icons.wb_sunny_outlined,
                onTap: () => Navigator.pop(
                  context,
                  const TimeOfDay(hour: 9, minute: 0),
                ),
              ),
              _QuickTimeChip(
                label: 'Noon',
                subtitle: '12:00 PM',
                icon: Icons.wb_sunny,
                onTap: () => Navigator.pop(
                  context,
                  const TimeOfDay(hour: 12, minute: 0),
                ),
              ),
              _QuickTimeChip(
                label: 'Afternoon',
                subtitle: '3:00 PM',
                icon: Icons.wb_twilight,
                onTap: () => Navigator.pop(
                  context,
                  const TimeOfDay(hour: 15, minute: 0),
                ),
              ),
              _QuickTimeChip(
                label: 'Evening',
                subtitle: '6:00 PM',
                icon: Icons.nightlight_outlined,
                onTap: () => Navigator.pop(
                  context,
                  const TimeOfDay(hour: 18, minute: 0),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.now(),
                    );
                    if (time != null && context.mounted) {
                      Navigator.pop(context, time);
                    }
                  },
                  icon: const Icon(Icons.access_time, size: 18),
                  label: const Text('Custom time'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context, null),
                  child: const Text('Skip time'),
                ),
              ),
            ],
          ),
          SizedBox(height: MediaQuery.paddingOf(context).bottom),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final d = DateTime(date.year, date.month, date.day);

    if (d == today) return 'today';
    if (d == today.add(const Duration(days: 1))) return 'tomorrow';
    return '${date.day}/${date.month}/${date.year}';
  }
}

class _QuickTimeChip extends StatelessWidget {
  final String label;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickTimeChip({
    required this.label,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Material(
      color: theme.colorScheme.surfaceContainerHighest,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 20, color: theme.colorScheme.primary),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: theme.textTheme.labelLarge,
                  ),
                  Text(
                    subtitle,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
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