# Proposal

## Why

The personal plugin's mail server reads SCCH mail on the Mac from Thunderbird's offline copy, which stays current only while Thunderbird runs. A Dock entry keeps it at hand. Tern replaced Ghostty as the Mac terminal, and Ghostty is no longer used.

## What Changes

- Thunderbird gets Dock position 5, between Teams and Tern.
- Ghostty leaves the Mac: its cask, Dock entry, chezmoi configuration and ignore patterns go. Homebrew's `cleanup = "uninstall"` removes the installed app on activation.
- The specs stop requiring Ghostty as a secondary terminal. Herdr stays.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `personal-omp-workstation`: Tern delivery no longer retains Ghostty.
- `user-configuration`: the retained secondary tools are Herdr and the chezmoi theme/settings without Ghostty.

## Impact

`home/.chezmoidata/hosts.toml`, `home/dot_config/ghostty`, `home/.chezmoiignore`, `checks/chezmoi-render-check.py` and both specs. Chezmoi leaves the old `~/.config/ghostty` on the Mac, and the operator deletes it if wanted.
