## Decisions

Reuse the template's Windows predicate next to the existing Git core settings. Git for Windows needs its own setting even when Windows long paths are enabled. Leave non-Windows renders unchanged rather than writing a Windows-only option on every platform.

Use Git to read each render in the existing platform fixtures. Check worktree removal separately in an isolated native Windows repository with no inherited Git configuration.

## Verification

Git for Windows 2.55.0.windows.5 tested two disposable worktrees with 343-character untracked file paths. With the setting absent, `git worktree remove --force` exited 255 with "Filename too long" and left the directory behind. With `-c core.longpaths=true`, it exited 0 and removed the whole directory.
