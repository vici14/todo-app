# Backlog Tracking

Track ticket progress through folders:

```
backlog/
├── pending/      # Not started
├── in-progress/  # Currently being worked on
└── done/         # Completed and verified
```

## Workflow

1. New tickets created in `pending/`
2. Move to `in-progress/` when work starts
3. Move to `done/` after implementation + review

## Ticket Format

```
NNN-short-name.md
```

- `NNN` = 3-digit ticket number (001, 002, ...)
- `short-name` = kebab-case description

## Current Sprint

| Ticket | Name | Status |
|--------|------|--------|
| #1 | UpdateTodo use case | Pending |
| #2 | Edit todo screen | Pending (blocked by #1) |
| #3 | Enhanced add dialog | Pending |
