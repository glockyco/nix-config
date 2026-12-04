## Why

Apps opened from the Dock or Finder on the Mac get the saved launchd user `PATH`. That PATH has the macOS command directories and Nix but not the user profile, where Nix installs `git-lfs`, `gh` and `delta`. The managed Git configuration calls all three. In an LFS repository, any Git command from such an app fails once it has to run the LFS filter: "git-lfs: command not found". Workbench in Obsidian hits this in `personal-website`. Fork started from the Dock gets the same PATH, so the `pre-push` hook that Git LFS installs would stop its pushes there.

## What Changes

- Add the user's Nix profile directory to the persistent launchd user `PATH` that Darwin activation saves, after the macOS command directories, so system commands keep precedence.
- Extend the activation check so it expects the new value.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `darwin-gui-environment`: the saved user-domain `PATH` also includes the user's Nix profile, so apps started from the Dock or Finder resolve the tools that the managed Git configuration calls.

## Impact

`modules/darwin/system.nix` and `checks/launchd-user-path-check.nix` on the Mac. The saved value applies to every user domain on the Mac and takes effect after a reboot. Korolev, chezmoi files, repository hooks and development shells do not change.
