# Todo App - Claude Code Project Instructions

## Project Overview

Flutter todo app with native iOS WidgetKit and Android AppWidget for fast user interaction.
Uses Clean Architecture with BLoC state management and local-first sync via Supabase.

## Architecture

```
lib/
├── core/           # Shared utilities, DI, platform channels
├── data/           # Models, datasources, repository implementations
├── domain/         # Entities, use cases, repository interfaces
└── presentation/   # BLoC, pages, widgets

ios/TodoWidget/     # iOS WidgetKit (Swift)
android/.../widget/ # Android AppWidget (Kotlin)
```

## Commands

```bash
fvm flutter run                                              # Run app
fvm dart run build_runner build --delete-conflicting-outputs # Generate code
fvm flutter analyze lib/                                     # Analyze
fvm flutter test                                             # Tests
```

---

## Multi-Agent Team Structure

This project uses parallel subagents coordinated through a shared task list.

### Team Roles

| Role | Agent File | Responsibility |
|------|------------|----------------|
| **PO Specialist** | `.claude/agents/po-specialist.md` | Break features into stories/tasks, define acceptance criteria |
| **Flutter Specialist** | `.claude/agents/flutter-specialist.md` | Domain, data, presentation layers in Dart |
| **iOS Specialist** | `.claude/agents/ios-specialist.md` | WidgetKit, SwiftUI, App Groups |
| **Android Specialist** | `.claude/agents/android-specialist.md` | AppWidget, RemoteViews, SharedPreferences |

### Workflow

```
1. User describes feature
         ↓
2. PO Specialist breaks into stories & tasks (TaskCreate)
         ↓
3. Lead spawns specialists in parallel (Task tool)
         ↓
4. Each specialist picks tasks, implements, marks complete
         ↓
5. Lead synthesizes results, handles coordination
```

### Spawning the Team

To work on a feature, spawn agents like this:

```
I need to implement [feature].

First, spawn the PO specialist to break this into stories and tasks.
Then spawn Flutter, iOS, and Android specialists in parallel to implement.
```

### Coordination Points

These require cross-team sync:

| Change | Affects | Action |
|--------|---------|--------|
| JSON schema in `shared_storage.dart` | iOS + Android | Update native parsers |
| Deep link routes | iOS + Android | Update URL handlers |
| New todo fields | All layers | Entity → Model → Widget |

### Task Dependencies

```
Domain (entities, use cases)
    ↓
Data (repositories, datasources)
    ↓
Presentation (BLoC, UI)    →    Native Widgets (iOS/Android)
                                     ↑
                              Shared Storage Bridge
```

---

## Key Patterns

### Widget Bridge
- Flutter writes JSON to shared storage after mutations
- iOS: App Groups UserDefaults (`group.com.example.todoapp`)
- Android: SharedPreferences (`todo_widget_prefs`)

### Local-First Sync
- All operations hit local SQLite (drift) first
- Background sync pushes to Supabase when online
- Conflict resolution: last-write-wins using `updatedAt`

---

## UI Development Standards

### State Management in Widgets
- **NEVER use `setState()`** - Use `ValueListenableBuilder` for local widget state
- For app-level state, use BLoC pattern (already established)
- `ValueListenableBuilder` provides fine-grained rebuilds without StatefulWidget boilerplate

```dart
// ✅ Correct
final _isExpanded = ValueNotifier<bool>(false);

ValueListenableBuilder<bool>(
  valueListenable: _isExpanded,
  builder: (context, isExpanded, child) => ...
)

// ❌ Wrong - Never do this
setState(() => _isExpanded = true);
```

### Theme System
- **ALWAYS use `lib/core/theme/`** for colors, text styles, and spacing
- Import from `package:todo_app/core/theme/theme.dart`
- Access via `Theme.of(context).extension<AppThemeExtension>()`

```dart
// ✅ Correct
final theme = Theme.of(context).extension<AppThemeExtension>()!;
Text('Hello', style: theme.bodyMedium);
Container(color: theme.surfaceColor);

// ❌ Wrong - Never hardcode colors/styles
Text('Hello', style: TextStyle(fontSize: 14));
Container(color: Colors.white);
```