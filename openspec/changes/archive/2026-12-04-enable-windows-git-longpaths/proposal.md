## Why

Git for Windows cannot remove worktrees containing deep dependency paths when its long-path support is disabled, even with Windows long paths enabled.

## What Changes

- Enable long paths in the managed Git configuration on Windows only.
- Check the Windows and macOS renders and verify removal with a real deep worktree on Windows.

## Capabilities

### Modified Capabilities

- `windows-workstation-layer`: Enable Git for Windows to operate on worktrees containing long paths.

## Impact

The shared chezmoi Git template and its render checks change. No registry or macOS settings change.
