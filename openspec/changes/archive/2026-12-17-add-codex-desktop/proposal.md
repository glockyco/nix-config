# Proposal

## Why

The Mac needs OpenAI Codex as a desktop app. Declaring it alongside the other apps makes it available after a rebuild without a manual install.

## What Changes

- Add the `codex-app` cask to the MacBook Pro application inventory.
- Leave the standalone CLI, Dock, login items and account setup alone.

## Capabilities

### New Capabilities

- `codex-desktop`: Install the OpenAI desktop app on the MacBook Pro.

### Modified Capabilities

## Impact

Only the MacBook Pro inventory in `home/.chezmoidata/hosts.toml` and its generated Brewfile need to change.
