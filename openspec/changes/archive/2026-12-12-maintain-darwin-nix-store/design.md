# Design

## Context

See proposal.md for the motivation. The Determinate module sets `nix.enable = false`, and nix-darwin's `nix.gc` and `nix.optimise` assert `nix.enable`, so the Mac can use neither. Determinate's only collection setting is `garbageCollector.strategy`, either `automatic` or `disabled`, with no age-based retention ([determinate#169](https://github.com/DeterminateSystems/determinate/issues/169)). Its [best practices](https://docs.determinate.systems/determinate-nix/best-practices/#garbage-collection) advise against adding a second collector, such as a `nix-collect-garbage` timer, while Determinate Nixd collects.

Determinate Nixd collected on 2026-10-02 and 03, 2026-11-20 and 21, and 2026-12-11. Each run in `/var/log/determinate-nix-daemon.log` ended with "the GC ran out of bytes to free" while 40 system generations referenced about 39 GB.

The current requirement excludes `auto-optimise-store` because nix-darwin warned that it corrupts Darwin stores ([NixOS/nix#7273](https://github.com/NixOS/nix/issues/7273)). Nix fixed the race by giving each temporary hard link a unique name ([d888846](https://github.com/NixOS/nix/commit/d888846b68dd5fad998b84c5cb6246b1b63398cd)). The pinned nix-darwin accepts the setting from Nix 2.31.3, 2.32.5 and 2.33, and the installed Determinate Nix 3.21.9, based on Nix 2.34.8, [contains the fix](https://github.com/DeterminateSystems/nix-src/blob/v3.21.9/src/libstore/optimise-store.cc#L241).

## Goals / Non-Goals

**Goals:**

- Old system generations stop pinning store paths, so Determinate Nixd can reclaim them.
- Identical files in the store share one copy.

**Non-Goals:**

- Development shells that nix-direnv pins for each project. Their projects own them.
- Determinate's own profile at `/nix/var/nix/profiles/default`, which its installer manages.
- Collecting garbage on a schedule.

## Decisions

### Delete generations and leave collection to Determinate Nixd

A root launch daemon runs `nix profile wipe-history --profile /nix/var/nix/profiles/system --older-than 30d`. Deleting a generation removes a GC root and collects nothing, so Determinate Nixd stays the only collector and reclaims the freed paths as free space runs low.

The command nix-darwin's `nix.gc` runs, `nix-collect-garbage --delete-older-than 30d`, was rejected. It adds the second collector Determinate advises against and deletes old generations of every profile under `/nix/var/nix/profiles`, including Determinate's own. Turning Determinate Nixd off in favour of a weekly collection was rejected because it gives up collection driven by free space and the urgent mode below 5% free.

### Keep the generation that was current at the cutoff

`--older-than` keeps the newest generation older than the cutoff, because it was current then. A dry run on a scratch profile with generations from 2026-10-01, 2026-11-01 and the current day removed only the first. Every run therefore keeps the previous generation, which the README's recovery rule needs.

### Run Determinate's Nix weekly

The job calls `/nix/var/nix/profiles/default/bin/nix`, the Nix that Determinate Nixd runs, not nix-darwin's unused `nix.package`. It runs on Sundays at 03:15, the default of nix-darwin's `nix.gc`, and launchd starts a missed calendar job when the Mac wakes. The policy's `schedule = "weekly"` selects this interval, and any other value fails evaluation. The job writes one line per deleted generation to `/var/log/prune-system-generations.log`.

### Deduplicate with auto-optimise-store

`storeOptimisation` sets `auto-optimise-store` in Determinate's custom settings, so Nix hard-links identical files as paths enter the store. A weekly `nix-store --optimise` daemon like the one nix-darwin's `nix.optimise` declares was rejected, because the setting is safe on this Nix and needs no job. Paths already in the store need one manual `nix store optimise`.

## Risks / Trade-offs

- A rollback further back than the retained generations needs a rebuild from the Git history.
- Adding paths takes slightly longer, because Nix hashes each file to find duplicates.
- If Determinate moves its Nix, the job fails and logs the error, and generations accumulate as before until the path is corrected.

## Migration Plan

On 2026-12-11, before this change, generations 115 to 153, stale `result` links and the Home Manager cutover roots were deleted by hand. `nix store gc` then freed 28.7 GiB, and one `nix store optimise` freed 9.5 GiB by hard-linking 973,458 files. The Nix Store volume went from 73.7 GB to 27.6 GB. Activation installs the daemon and the setting. A system rollback removes both, and existing hard links stay valid.
