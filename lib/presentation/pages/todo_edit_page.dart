import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_theme_extension.dart';
import '../../domain/entities/todo.dart';
import '../bloc/todo_bloc.dart';
import '../bloc/todo_event.dart';
import '../bloc/todo_state.dart';
import '../widgets/date_time_picker.dart';
import '../widgets/pomodoro_estimate_picker.dart';

class TodoEditPage extends StatefulWidget {
  final String todoId;

  const TodoEditPage({super.key, required this.todoId});

  @override
  State<TodoEditPage> createState() => _TodoEditPageState();
}

class _TodoEditPageState extends State<TodoEditPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  late final ValueNotifier<int> _priority;
  late final ValueNotifier<DateTime?> _dueDate;
  late final ValueNotifier<int> _estimatedPomodoros;
  bool _initialized = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _priority.dispose();
    _dueDate.dispose();
    _estimatedPomodoros.dispose();
    super.dispose();
  }

  void _initFromTodo(Todo todo) {
    if (_initialized) return;
    _titleController = TextEditingController(text: todo.title);
    _descriptionController = TextEditingController(
      text: todo.description ?? '',
    );
    _priority = ValueNotifier<int>(todo.priority);
    _dueDate = ValueNotifier<DateTime?>(todo.dueDate);
    _estimatedPomodoros = ValueNotifier<int>(todo.estimatedPomodoros);
    _initialized = true;
  }

  void _save(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;

    final description = _descriptionController.text.trim();
    context.read<TodoBloc>().add(
          TodoUpdated(
            id: widget.todoId,
            title: _titleController.text.trim(),
            description: description.isEmpty ? null : description,
            priority: _priority.value,
            dueDate: _dueDate.value,
            estimatedPomodoros: _estimatedPomodoros.value,
          ),
        );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TodoBloc, TodoState>(
      builder: (context, state) {
        final todo = state.todos.where((t) => t.id == widget.todoId).firstOrNull;

        if (todo == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Edit Todo')),
            body: const Center(child: Text('Todo not found.')),
          );
        }

        _initFromTodo(todo);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Edit Todo'),
            actions: [
              TextButton(
                onPressed: () => context.pop(),
                child: const Text('Cancel'),
              ),
              const SizedBox(width: 4),
              FilledButton(
                onPressed: () => _save(context),
                child: const Text('Save'),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _SectionLabel(text: 'Title'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _titleController,
                    decoration: const InputDecoration(
                      hintText: 'Enter todo title',
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Title is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(text: 'Description'),
                  const SizedBox(height: 8),
                  TextFormField(
                    controller: _descriptionController,
                    decoration: const InputDecoration(
                      hintText: 'Enter description (optional)',
                      alignLabelWithHint: true,
                    ),
                    textCapitalization: TextCapitalization.sentences,
                    maxLines: 4,
                    minLines: 3,
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(text: 'Priority'),
                  const SizedBox(height: 12),
                  ValueListenableBuilder<int>(
                    valueListenable: _priority,
                    builder: (context, priority, _) => _PrioritySelector(
                      value: priority,
                      onChanged: (value) => _priority.value = value,
                    ),
                  ),
                  const SizedBox(height: 24),
                  _SectionLabel(text: 'Due Date'),
                  const SizedBox(height: 8),
                  ValueListenableBuilder<DateTime?>(
                    valueListenable: _dueDate,
                    builder: (context, dueDate, _) => DateTimePicker(
                      dateTime: dueDate,
                      onChanged: (value) => _dueDate.value = value,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ValueListenableBuilder<int>(
                    valueListenable: _estimatedPomodoros,
                    builder: (context, pomodoros, _) => PomodoroEstimatePicker(
                      value: pomodoros,
                      onChanged: (value) => _estimatedPomodoros.value = value,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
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

