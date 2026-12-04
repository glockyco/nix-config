# Idempotent scheduled plugin upgrades

## Why

A named OMP upgrade force-reinstalls the selected plugin even if its version has not increased. Scheduled reinstalls rewrite the live cache without a release and can fail on an open cache directory.

## What Changes

- Refresh only registered sources that match the shared declaration.
- Upgrade only declared user installs identified by OMP's newer-version preview after a successful refresh.
- Keep per-plugin failure reporting and reserve same-version repair for a manual command.

## Capabilities

### Modified Capabilities

- `personal-plugin-updates`: Restrict scheduled upgrades to newer releases of declared user-scope plugins.

## Impact

Changes both user-job runners, their checks and the workstation README. It does not change OMP, the update schedule or plugin registrations.
