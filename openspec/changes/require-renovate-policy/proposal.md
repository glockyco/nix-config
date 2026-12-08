## Why

Renovate cannot see whether a package manager holds back new releases during lock file maintenance, or whether a version it updates must match another file. On 2026-12-08 a routine Nix update split this repository's OpenSpec version from its Windows pin and CI workflow, and the same gaps stalled updates in four other repositories. renovate-config now publishes a consumer check for them.

## What Changes

- Run the renovate-config consumer workflow in CI.
- Require its context on main alongside the existing platform, OpenSpec and policy checks.

## Capabilities

### Modified Capabilities

- `dependency-update-automation`: main also requires the Renovate policy check.

## Impact

`.github/workflows/check.yml` and main's branch protection. No workstation changes.
