## Context

Darwin activation in `modules/darwin/system.nix` saves `/usr/bin:/bin:/usr/sbin:/sbin:/nix/var/nix/profiles/default/bin` with `launchctl config user path`, and `checks/launchd-user-path-check.nix` pins that value. The user packages in `modules/shared/user-packages.nix`, including `git-lfs`, `gh` and `delta`, are linked into `/etc/profiles/per-user/<username>/bin`. Only interactive zsh adds that directory, through `home/dot_zshrc.tmpl`. The managed `home/dot_gitconfig.tmpl` calls `git-lfs` as a required filter, `gh` as the GitHub credential helper and `delta` as the pager.

## Goals / Non-Goals

**Goals:**

- Apps started from the Dock or Finder resolve the tools the managed Git configuration calls.

**Non-Goals:**

- Changing which `git` GUI apps run. `/usr/bin/git` stays first.
- Giving GUI apps the interactive shell's full PATH, such as `~/.local/bin` or Tern's directories.
- Changing Workbench or any other app to set its own PATH.

## Decisions

Add `/etc/profiles/per-user/<username>/bin` to the saved PATH, built from `config.host.username`. That directory is the stable profile link that nix-darwin maintains, so the saved value never names a store path.

Append it after the macOS directories and before the Nix default profile. GUI apps keep resolving macOS commands such as `/usr/bin/git` and `/usr/bin/python3` first, and only gain commands that were missing. Putting it first, as interactive zsh does, would switch GUI apps to Nix `git`, `python3` and TeX, which is a wider change than this bug needs.

Alternatives considered:

- Absolute `git-lfs` paths in `dot_gitconfig.tmpl` on the Mac. This fixes the filter, but the `pre-push` hook that Git LFS installs runs `command -v git-lfs` and `git lfs pre-push`, which still need `git-lfs` on PATH. `gh` as the credential helper would stay broken.
- Adding `git-lfs` to `environment.systemPackages` and `/run/current-system/sw/bin` to the PATH. That splits the user tools across two profiles and still leaves `gh` and `delta` out.
- `launchctl setenv PATH` for an immediate effect. The earlier `expose-nix-to-darwin-gui-apps` change rejected it because the value does not survive a reboot.

## Risks / Trade-offs

- [The saved value applies to every user domain on the Mac.] Other accounts get a directory that belongs to the host user. Its targets are in the world-readable Nix store, so they can run them but not change them. The Mac has one interactive account.
- [GUI apps see 600 more commands, mostly TeX.] They come after the macOS directories, so they only fill gaps.
- [The saved value takes effect only after a reboot.] Activation writes it at once, but the effect can only be verified after a reboot.

## Migration Plan

Merge, then run `darwin-switch` on the Mac as AGENTS.md describes. The activation script sees a different saved value and writes the new one. Reboot the Mac, then verify. Rollback: revert the commit, run `darwin-switch`, and reboot.
