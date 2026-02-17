# #023: Sprint Progress Display

**Priority**: P1 | **Size**: S | **Epic**: Focus System

## User Story
As a user, I want to see my weekly sprint progress so I know how I'm tracking toward my goal.

## Acceptance Criteria
- [ ] Show current sprint progress in app header or dashboard
- [ ] Display completed / target pomodoros
- [ ] Visual progress indicator (bar or ring)
- [ ] Update in real-time as sessions complete
- [ ] Show "no sprint" state when none exists

## UI Design

### Home Page Header
```
┌─────────────────────────────────┐
│ My Todos           🍅 12/20     │
│                    ████████░░░░ │
└─────────────────────────────────┘
```

### Sprint Widget (expandable)
```
┌─────────────────────────────────┐
│ This Week's Sprint              │
├─────────────────────────────────┤
│   ┌─────────┐                   │
│   │   60%   │  12 of 20 🍅      │
│   │  ████   │  completed        │
│   └─────────┘                   │
│                                 │
│   Mon  Tue  Wed  Thu  Fri       │
│   ██   ██   ██   ░░   ░░        │
│    3    4    5    -    -        │
└─────────────────────────────────┘
```

## Technical Tasks
- [ ] Create `lib/presentation/widgets/sprint_progress.dart`
- [ ] Add sprint progress to home page
- [ ] Connect to FocusBloc stream
- [ ] Handle empty/loading states

## Files
- `lib/presentation/widgets/sprint_progress.dart` (new)
- `lib/presentation/pages/home_page.dart` (modify)

## Dependencies
- #019 Sprint Entity
- #020 FocusSession Entity and Repository
- #021 Pomodoro Timer (for BLoC)

## Notes
- Consider making this a persistent widget vs inline in home
- Could add to app bar or bottom nav
- Real-time updates via BLoC stream
