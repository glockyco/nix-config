## Why

Git shares its default hook directory among linked worktrees, so native bootstrap refuses to run when that directory contains a different launcher.

## What Changes

- Install the native launcher in the linked checkout's Git directory without replacing the shared hook.
- Keep standalone hook installation and ownership checks intact.

## Capabilities

### Modified Capabilities

- `repository-quality-gates`: isolate native Git hooks in linked checkouts.

## Impact

Windows native bootstrap, local commit checks and their Git fixtures.
