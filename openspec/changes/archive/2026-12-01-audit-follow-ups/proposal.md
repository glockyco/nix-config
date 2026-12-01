# Proposal

## Why

The Mac, Windows and CI take OpenSpec from different pins, and Plannotator's three release pins can move independently. The audit also found missing shared OMP setup and transient Windows file locks that cause scheduled plugin upgrades to fail.

## What Changes

- Use OpenSpec 2.2.0 on both hosts and in CI. Keep strict validation of current and archived contracts and fix any failures exposed by the upgrade.
- Open one review-only pull request for an aged Plannotator release. Move the Mac Nix input, the Windows installer and the OMP extension together, then verify both annotation commands in fresh sessions after merge.
- Document `secrets.enabled=true` for both hosts and set it on the Mac. Add `obsidian-headless` to the shared OMP skill exclusion list and apply it on both hosts.
- Give Windows `omp plugin upgrade` failures on `EPERM` the same four attempts, 15 seconds apart, as marketplace refresh failures.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `repository-quality-gates`: Require one reviewed OpenSpec version across Mac, Windows and CI.
- `dependency-update-automation`: Assign coordinated Plannotator updates to one review-only updater.
- `plannotator-maintenance`: Advance all three pins together only after the release is old enough and all three are available.
- `omp-visual-feedback`: Keep official delivery and verify both commands after the coordinated update.
- `personal-omp-workstation`: Extend the documented shared OMP settings without changing activation ownership.
- `personal-plugin-updates`: Retry transient Windows plugin upgrade failures without retrying unrelated errors.

## Impact

The change affects the Mac package set, Windows npm declarations, reusable CI validation, dependency automation, workstation setup docs and Windows plugin update runner and tests. Tern still owns OMP and OMP's plugin manager still owns installed plugins. Automation neither merges updates nor activates workstation state.
