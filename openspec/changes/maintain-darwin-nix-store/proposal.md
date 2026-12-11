# Proposal

## Why

Nothing deletes old system generations on the Mac, and Determinate Nixd collects only store paths that no generation references. Its log shows each collection stopping with nothing left to free while 40 generations held about 39 GB. The store also keeps duplicate files, because the Nix maintenance requirement rules out `auto-optimise-store` over a macOS hard-link race that Nix has since fixed.

## What Changes

- A weekly root job deletes system generations older than 30 days. It keeps the current generation and the one that was current 30 days earlier, so a rollback always reaches the previous generation. Determinate Nixd stays the only garbage collector.
- The Mac sets `auto-optimise-store`, so identical files in new store paths share one copy.
- The shared maintenance policy declares the 30-day retention, and its `storeOptimisation` and `schedule` fields take effect on the Mac.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `repository-quality-gates`: The Nix maintenance requirement allows a job that deletes old system generations and `auto-optimise-store`, and still rules out a second garbage collector.

## Impact

`modules/shared/nix-policy.nix`, `modules/darwin/nix.nix` and the README's recovery section change. Activation installs a root launch daemon and changes `/etc/nix/nix.custom.conf`. A system rollback reaches back 30 days plus the generation that was current then, instead of to every earlier generation.
