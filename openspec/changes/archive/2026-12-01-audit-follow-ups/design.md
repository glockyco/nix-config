# Design

## Context

The Windows npm manifest, integrity lock and workstation consumer declaration select OpenSpec 1.14.3. CI references omp-agent-setup v0.14.1. The Mac already gets 2.2.0 from the locked `llm-agents` revision `512d27e2882c99d80648a121b88de0c4b0426119`. In the audit worktree, the 2.2.0 CLI accepted all 21 existing specs and 72 archived changes before the proposal deltas were written. The only active validation error at that point was the new scaffold, which had no deltas yet.

The three Plannotator pins now agree on 0.29.6. A full Nix lock update leaves the commit-pinned Mac application source fixed. The Windows installer command lives in the Korolev guide and the extension install command lives in the shared README setup block.

The README is also the source of the documented OMP settings. It already sets the ignored skills and memory backend. `home/.chezmoidata/omp.toml` feeds the hourly marketplace plugin jobs, not OMP's settings. Korolev already reports `secrets.enabled=true` and its ignored list does not yet include `obsidian-headless`.

## Goals / Non-Goals

- Keep dependency updates review-only. Neither updater should activate a host or install an OMP plugin.
- Keep Tern and OMP's plugin manager responsible for OMP and its plugins. Leave OMP runtime files and vault state outside workstation activation.
- Keep the regular Nix lock updater, native Windows installer and existing Windows task. Do not add a competing scheduler, Windows installer or retry policy on the Mac.

## Decisions

### Use the existing Mac derivation and match Windows and CI to it

Keep the current `llm-agents` OpenSpec derivation because it already provides 2.2.0. Advance the exact `@fission-ai/openspec` pin in `windows/npm/package.json` and `windows/workstation.json`, and regenerate `windows/npm/package-lock.json` with the existing npm policy. Use omp-agent-setup v0.18.2 at `24866735b1b129cf2b9d60ed6c1a51295ed065ba` in `.github/workflows/check.yml`. Its reusable workflow installs 2.2.0 on Node 24, validates active and archived artifacts and checks the prospective specs in scratch.

Use the Windows consumer's declared version in the existing Nix OpenSpec check to reject future drift without another literal version. Keep the executable, package metadata and shared package output check. Verify the npm `engines.node` requirement of at least 22.20.0 on Windows and check both shared-package checks and installed executable versions. If `llm-agents` no longer supplies the coordinated version when applying the change, pin OpenSpec independently using the released omp-agent-setup `nix/openspec` recipe as the reference for the fixed npm tarball, vendored dependency lock and hash, and native completions. Do not freeze the separate `herdr` package or reintroduce a personal runtime plugin as a Nix dependency.

### Use the central updater for the complete Plannotator release

Treat a stable official GitHub release with its Windows artifact and matching npm extension as one candidate. Use their publication timestamps and the existing three-day hold. A matching Numtide package revision must declare the exact same version in `packages/plannotator/hashes.json`. Select a full commit and refresh only `plannotator-packages` in the flake lock. Preserve the vendor's transitive inputs. Do not use the newest Numtide commit as a proxy for an eligible Plannotator version.

Use a dedicated Plannotator mode in `glockyco/dependency-automation`. Keep `automation/update-nix-dependencies` restricted to `flake.lock`. Give the new mode its own `automation/update-plannotator` branch and allowlist for `flake.nix`, `flake.lock`, the Windows installer guide and the README. Run candidate selection before writing those files, then use `nix flake update plannotator-packages` and validate the resulting pins before opening or refreshing the review PR. Reuse the central schedule, Nix runner and repository-scoped GitHub App. Do not grant the target repo a new credential or add an updater workflow there.

The [central updater workflow](https://github.com/glockyco/dependency-automation/blob/08cf23148270eb5c7bfe13121f16fadbea27feb7/.github/workflows/update-nix-dependencies.yml) already installs Nix, obtains a short-lived App token with contents and pull request write permissions for the target repository, and opens a review PR with a signed commit only after the configured commands succeed and change the checkout. The App has already opened [a lock update PR in this repository](https://github.com/glockyco/nix-config/pull/157). The [registry](https://github.com/glockyco/dependency-automation/blob/08cf23148270eb5c7bfe13121f16fadbea27feb7/repositories.json) gives nix-config one `flake.lock`-only entry, and the runner requires a complete `nix flake update` as its first command. Extend the central registry and runner to distinguish these two update modes while keeping both path allowlists narrow.

Renovate [regex managers](https://docs.renovatebot.com/modules/manager/regex/) can replace the three declaration strings, but grouping them does not join release availability or regenerate the lock. Its [Nix manager](https://docs.renovatebot.com/modules/manager/nix/) owns lock generation, tracks Git refs rather than Plannotator release versions, and is intentionally disabled here. Doing the candidate join and targeted lock update in `postUpgradeTasks` would depend on the app executing a repository command. The [Mend hosted policy](https://docs.renovatebot.com/mend-hosted/faq/#how-can-i-run-arbitrary-commands-through-postupgradetasks) requires a host allowlist that `renovate.json` cannot set. Community Free users cannot add commands. The [local Renovate platform](https://docs.renovatebot.com/modules/platform/local/) cannot resolve this repo's `local>` preset or test branch creation and falls back to lookup for a full dry run. It cannot prove the required hosted update. Leave Renovate's current ownership unchanged and do not split the three pins between updaters.

Check the three pins as a unit in the existing review gates. Compare the Mac package version and locked input revision to the installer and extension versions, and reject mismatches. Leave attestation verification enabled on Windows. Do not replace the documented exact extension install with an unpinned `omp plugin upgrade`.

### Keep OMP settings in the shared setup block

Document `omp config set secrets.enabled true` beside the other shared OMP commands. Set it in the Mac's OMP user scope and verify that Windows still reports true. Add `obsidian-headless` to the existing `skills.ignoredSkills` array and apply that setting through OMP on both hosts. Keep the existing other exclusions, memory setting and Obsidian plugin. Do not add a chezmoi template for OMP's config file. OMP owns that writable state and a workstation apply must not overwrite it.

### Share one bounded retry policy in the Windows runner

Reuse the marketplace refresh loop for both commands. Run the existing process helper for each attempt, log the attempt and any nonzero result, and retry only if stdout or stderr contains the whole word `EPERM`. Sleep 15 seconds only before another attempt. The log shows eight upgrade `EPERM` failures on Korolev. The audit estimates that about one in 20 staging folder renames fail because OMP renames its freshly copied directory without a retry and Windows can still hold a handle. Repeating only the failed upgrade avoids a redundant marketplace refresh. Keep the five-minute limit per command and the existing task cap. An exhausted or unrelated failure marks the run failed without skipping the rest of the plugins.

## Risks / Trade-offs

- Availability is not simultaneous. Do not publish a PR until the Windows asset, npm extension and matching Mac revision are all ready, even if a newer GitHub release has aged.
- The current `llm-agents` input moves with the central lock update. Reject an OpenSpec version mismatch before merge rather than allowing Mac validation to silently drift or disabling ordinary input updates.
- A fast failure can be retried without much delay. A stalled command still has its existing deadline and the scheduler's overall cap remains in force.
- A coordinated pin update cannot prove a browser workflow. Review the pins and native checks before merge and record a fresh Tern session on both hosts after installing the merged pins.

## Migration Plan

Land the OpenSpec pins and any required contract compatibility fixes together. Check the Mac build and Windows dry run and apply from the implementation PR branch before merging. Roll back together to the previous compatible pin set if the new gate is unusable, without dropping strict validation. Revert all three Plannotator pins together if a release fails the fresh-session check, then restore their previous reviewed installations through the existing platform and plugin owners. No OMP runtime state is migrated.

## Open Questions

- The dependency automation and Plannotator specs still describe manual or independently versioned advancement, and the dependency spec names an obsolete Mac OMP installer. The deltas replace those rules with coordinated advancement and current Tern ownership. Update the old on-demand purpose in the maintenance spec when applying the change.
- The v0.18.2 CI workflow adds prospective validation. The 2.2.0 scratch archive and prospective strict spec check passed for this proposal. Recheck all three validations on cutover. If the validator finds errors, repair the offending artifacts without relabeling unfinished tasks as complete.
