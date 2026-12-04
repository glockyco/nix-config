# Tasks

## 1. Saved PATH

- [x] 1.1 Add `/etc/profiles/per-user/<username>/bin` to `launchdUserPath` in `modules/darwin/system.nix`, built from `config.host.username`, after `/sbin` and before `/nix/var/nix/profiles/default/bin`, and update the comment above it. Verify that the evaluated `system.activationScripts.postActivation.text` for the Mac contains the new value.
- [x] 1.2 Pass the host username to `checks/launchd-user-path-check.nix` from `flake-modules/checks.nix` and build `expected` from it. Verify that the Mac's `launchd-user-path` check passes and fails against a copy of the activation with the old value.
- [x] 1.3 Run the README checks for the Mac and verify they pass.

## 2. Mac activation

- [ ] 2.1 After merge, run `darwin-switch` on the Mac as AGENTS.md describes. Verify that `PlistBuddy -c 'Print :PathEnvironmentVariable' /private/var/db/com.apple.xpc.launchd/config/user.plist` prints the new value.
- [ ] 2.2 Reboot the Mac at a time the person picks, then start Obsidian from the Dock. Verify that Obsidian's process environment (`ps eww`) has the new PATH and that `/usr/bin/git` still comes first in it (`command -v git` under that PATH).
- [ ] 2.3 Touch a tracked LFS file in `personal-website` on the Mac, let Workbench collect again, and verify that the review shows no `git-lfs: command not found` collection error.
