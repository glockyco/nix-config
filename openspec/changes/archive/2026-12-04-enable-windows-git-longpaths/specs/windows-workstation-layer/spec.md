## ADDED Requirements

### Requirement: Long paths in managed Git configuration

The shared Git config SHALL enable long paths on Windows only so Git for Windows can remove worktrees containing paths beyond the legacy Windows limit.

#### Scenario: Render the shared Git configuration

- **WHEN** chezmoi renders the Git configuration for a Windows host
- **THEN** the rendered configuration sets `core.longpaths` to `true`
- **AND** the macOS render omits the setting

#### Scenario: Remove a worktree containing a long path

- **WHEN** Git for Windows removes a worktree containing a path longer than 260 characters with long paths enabled in Git
- **THEN** Git can remove the directory tree without a filename length error
