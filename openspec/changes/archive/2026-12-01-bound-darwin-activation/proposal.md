## Why

Darwin activation can hang while rewriting an unchanged launchd user path. The Unity installer also changes both managed zsh files to load the same environment.

## What Changes

- Compare the saved launchd user path before writing it and bound any required write.
- Load Unity's optional environment once from the managed Darwin `.zshenv`.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `darwin-gui-environment`: Avoid redundant launchd writes and fail visibly if the write cannot complete.
- `user-configuration`: Load the optional Unity environment for both interactive and non-interactive zsh.

## Impact

Darwin system activation and managed Mac shell files change. Korolev does not manage these zsh files.
