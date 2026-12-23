# Proposal

## Why

Main requires the hosted macOS check, and GitHub does not always have a macOS runner free. From 25 October to 23 December 2026, 11 of 265 macOS jobs were cancelled after 15 minutes without a runner, and four pull requests waited for a rerun because of it. In the same period the check failed four times. One failure also appeared on Linux, one was a download error, one was a language server crash on main that did not recur, and one was a version mismatch that a Linux check can detect.

## What Changes

- The macOS check still runs on every change that affects Nix, but main no longer requires it.
- The comparison of the Mac and Windows OpenSpec versions moves into a check that also runs on Linux.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `dependency-update-automation`: the required merge checks no longer include the hosted macOS check.

## Impact

- `.github/workflows/check.yml`, `flake-modules/checks.nix`, `README.md` and the dependency guide.
- Branch protection on main drops `check (macos-15)`, which needs approval.
- A change that breaks only the Mac can reach main. Activation builds the system before it switches, so such a change fails there and leaves the running system as it is.
