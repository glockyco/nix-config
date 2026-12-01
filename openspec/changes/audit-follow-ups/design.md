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

### Resolve one Plannotator candidate before editing any pin

Treat a stable official GitHub release with its Windows artifact and matching npm extension as one candidate. Use their publication timestamps and the existing three-day hold. A matching Numtide package revision must declare the exact same version in `packages/plannotator/hashes.json`. Select a full commit and refresh only `plannotator-packages` in the flake lock. Preserve the vendor's transitive inputs. Do not use the newest Numtide commit as a proxy for an eligible Plannotator version.

Prefer Renovate regex managers for the three exact declaration sites if the actual Renovate runner can produce the entire single PR. They can identify the Markdown pins, but a group name alone cannot join release availability, translate the release to a vendor SHA or refresh the lock with the beta Nix manager disabled. Prove the version-to-SHA lookup and lock regeneration on the same branch, with no proposal on missing or young inputs. If that path needs unsupported host commands or produces partial PRs, use a dedicated Plannotator update mode in the existing central dependency automation. Reuse its scheduled workflow and scoped GitHub App, with a separate Plannotator branch and changed-path allowlist. Its current registry only permits one complete flake lock update per repository, so the fallback needs a coordinated central change rather than adding a second local job or four file writes to the ordinary lock PR. Enable only one owner if Renovate cannot meet the contract.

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

- Can the deployed Renovate runner resolve the matching Mac package revision and update `flake.lock` on the same PR while its Nix manager remains disabled? Prove it in a dry run. The decision to publish only a complete PR is settled. Use the existing central workflow if Renovate cannot do this.
- The dependency automation and Plannotator specs still describe manual or independently versioned advancement, and the dependency spec names an obsolete Mac OMP installer. The deltas replace those rules with coordinated advancement and current Tern ownership. Update the old on-demand purpose in the maintenance spec when applying the change.
- The new CI workflow also archives active changes in scratch before validating prospective specs. Verify that path as well as both strict commands when cutting over. If the new validator finds failures, repair only the offending artifact without relabeling incomplete tasks as complete.
