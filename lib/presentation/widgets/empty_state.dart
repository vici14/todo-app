import 'package:flutter/material.dart';

import '../bloc/todo_state.dart';

class EmptyState extends StatelessWidget {
  final EmptyStateType type;
  final VoidCallback? onClearFilters;

  const EmptyState({
    super.key,
    required this.type,
    this.onClearFilters,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final config = _getConfig(type);

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              config.icon,
              size: 64,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              config.title,
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (config.subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                config.subtitle!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (type == EmptyStateType.noFilterResults &&
                onClearFilters != null) ...[
              const SizedBox(height: 16),
              TextButton(
                onPressed: onClearFilters,
                child: const Text('Clear Filters'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  _EmptyStateConfig _getConfig(EmptyStateType type) {
    switch (type) {
      case EmptyStateType.noTodos:
        return const _EmptyStateConfig(
          icon: Icons.check_circle_outline,
          title: 'All done!',
          subtitle: 'Add a task to get started.',
        );
      case EmptyStateType.noSearchResults:
        return const _EmptyStateConfig(
          icon: Icons.search_off,
          title: 'No matching todos',
          subtitle: 'Try a different search term.',
        );
      case EmptyStateType.noFilterResults:
        return const _EmptyStateConfig(
          icon: Icons.filter_list_off,
          title: 'No todos match your filters',
          subtitle: 'Try adjusting your filter criteria.',
        );
      case EmptyStateType.none:
        return const _EmptyStateConfig(
          icon: Icons.list,
          title: '',
          subtitle: null,
        );
    }
  }
}

class _EmptyStateConfig {
  final IconData icon;
  final String title;
  final String? subtitle;

  const _EmptyStateConfig({
    required this.icon,
    required this.title,
    this.subtitle,
  });
}
