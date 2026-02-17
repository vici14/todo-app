import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/theme/app_theme_extension.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import 'date_time_picker.dart';
import 'pomodoro_estimate_picker.dart';

/// Bottom sheet for creating a new todo with title, description, priority, and due date.
class AddTodoSheet extends StatefulWidget {
  const AddTodoSheet({super.key});

  @override
  State<AddTodoSheet> createState() => _AddTodoSheetState();
}

class _AddTodoSheetState extends State<AddTodoSheet> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();

  final _priority = ValueNotifier<int>(1);
  final _dueDate = ValueNotifier<DateTime?>(null);
  final _estimatedPomodoros = ValueNotifier<int>(0);

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priority.dispose();
    _dueDate.dispose();
    _estimatedPomodoros.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    final description = _descriptionController.text.trim();
    context.read<TodoBloc>().add(
          TodoAdded(
            title: _titleController.text.trim(),
            description: description.isEmpty ? null : description,
            priority: _priority.value,
            dueDate: _dueDate.value,
            estimatedPomodoros: _estimatedPomodoros.value,
          ),
        );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottomInset),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
            _SheetHeader(onClose: () => Navigator.of(context).pop()),
            const SizedBox(height: 16),
            _SectionLabel(text: 'Title'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _titleController,
              decoration: const InputDecoration(hintText: 'Enter todo title'),
              textCapitalization: TextCapitalization.sentences,
              autofocus: true,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Title is required';
                }
                return null;
              },
            ),
            const SizedBox(height: 20),
            _SectionLabel(text: 'Description'),
            const SizedBox(height: 8),
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                hintText: 'Enter description (optional)',
                alignLabelWithHint: true,
              ),
              textCapitalization: TextCapitalization.sentences,
              maxLines: 3,
              minLines: 2,
            ),
            const SizedBox(height: 20),
            _SectionLabel(text: 'Priority'),
            const SizedBox(height: 12),
            ValueListenableBuilder<int>(
              valueListenable: _priority,
              builder: (context, priority, _) => _PrioritySelector(
                value: priority,
                onChanged: (value) => _priority.value = value,
              ),
            ),
            const SizedBox(height: 20),
            _SectionLabel(text: 'Due Date'),
            const SizedBox(height: 8),
            ValueListenableBuilder<DateTime?>(
              valueListenable: _dueDate,
              builder: (context, dueDate, _) => DateTimePicker(
                dateTime: dueDate,
                onChanged: (value) => _dueDate.value = value,
              ),
            ),
            const SizedBox(height: 20),
            ValueListenableBuilder<int>(
              valueListenable: _estimatedPomodoros,
              builder: (context, pomodoros, _) => PomodoroEstimatePicker(
                value: pomodoros,
                onChanged: (value) => _estimatedPomodoros.value = value,
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _submit,
              child: const Text('Add Todo'),
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _SheetHeader extends StatelessWidget {
  final VoidCallback onClose;

  const _SheetHeader({required this.onClose});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          'Add Todo',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Spacer(),
        IconButton(
          onPressed: onClose,
          icon: const Icon(Icons.close),
          tooltip: 'Close',
        ),
      ],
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

class _PrioritySelector extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;

  const _PrioritySelector({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final themeExt = Theme.of(context).extension<AppThemeExtension>()!;

    return SegmentedButton<int>(
      segments: const [
        ButtonSegment(
          value: 1,
          label: Text('Low'),
          icon: Icon(Icons.arrow_downward, size: 16),
        ),
        ButtonSegment(
          value: 2,
          label: Text('Medium'),
          icon: Icon(Icons.remove, size: 16),
        ),
        ButtonSegment(
          value: 3,
          label: Text('High'),
          icon: Icon(Icons.arrow_upward, size: 16),
        ),
      ],
      selected: {value},
      onSelectionChanged: (selected) => onChanged(selected.first),
      style: ButtonStyle(
        iconColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return themeExt.colorForPriority(value);
          }
          return null;
        }),
      ),
    );
  }
}

