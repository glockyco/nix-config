# Tasks

## 1. Align OpenSpec across the hosts and CI

- [x] 1.1 Set `@fission-ai/openspec` to 2.2.0 in `windows/npm/package.json` and the OpenSpec consumer in `windows/workstation.json`. Regenerate the integrity lock with `npm install --package-lock-only --ignore-scripts` in `windows/npm`. Run the workstation declaration validation and confirm the lock, manifest and consumer select 2.2.0 and native Node satisfies the package's engine requirement.
- [x] 1.2 Keep the Mac's `llm-agents` OpenSpec if it evaluates to 2.2.0. Otherwise pin the package using the released `nix/openspec` packaging approach in the design. Compare package metadata to the Windows consumer in the existing Nix OpenSpec check and verify that the check, shared package output, dev shell and packaged Mac executable agree. Leave `herdr` on its existing input.
- [x] 1.3 Pin the reusable OpenSpec job in `.github/workflows/check.yml` to `24866735b1b129cf2b9d60ed6c1a51295ed065ba` for v0.18.2. Confirm the job installs 2.2.0 and its strict active, archived and scratch prospective checks pass. Use `openspec validate --all --strict --no-interactive` and `openspec validate --archived --strict --no-interactive` on both hosts. Fix any reported compatibility errors without weakening the gate or marking unfinished work complete.
- [x] 1.4 Update the OpenSpec section in the dependency guide so a future update accounts for the Mac package, CI pin and Windows consumer and integrity lock together. Check the guide against each declaration and the commands that ran in both hooks and CI.

## 2. Coordinate Plannotator releases

- [x] 2.1 Add a Plannotator update mode to the existing central dependency automation. Reuse its schedule and scoped GitHub App with a separate `automation/update-plannotator` branch and an allowlist for the three pin files and `flake.lock`. In a dry run, confirm it resolves the eligible release first, regenerates only the selected flake input's lock, and would open or refresh one review PR without merging or activating.
- [x] 2.2 Test the chosen updater with one eligible release, one too young, one without an official Windows artifact, and releases without a matching npm extension or Mac revision. Confirm only the eligible release produces a single PR with matching versions and a valid target lock, and that the ordinary complete Nix lock update leaves the Plannotator pin fixed.
- [x] 2.3 Add a review gate for pin consistency. Verify that a mismatch in the Mac package version, Mac lock revision, Windows installer pin or OMP extension alone fails it. Verify the gate accepts a coordinated candidate with a refreshed lock and that the current native selections pass the Mac build plan and system build gates. Keep Windows attestation and the Mac vendor's Nixpkgs selection unchanged.
- [x] 2.4 Replace the manual-only guidance in the dependency guide and README with the review, explicit installation and recovery steps. Keep the Windows installer and README extension command usable as written. Check that the guide distinguishes the ordinary Nix lock update from the single Plannotator PR and calls for both commands in a fresh Tern session on both hosts after a Plannotator release merge. Bring the Plannotator maintenance spec purpose in line with coordinated advancement when applying the spec changes.

## 3. Apply the documented shared OMP settings

- [x] 3.1 Document `omp config set secrets.enabled true` in the shared README setup block and apply it on the Mac through OMP. Check `omp config get secrets.enabled --json` from a fresh Tern session on each host and confirm it returns true without changing vault state or workstation activation.
- [x] 3.2 Add `obsidian-headless` to the README `skills.ignoredSkills` array and apply that setting through OMP on both hosts without losing the existing exclusions. Check `omp config get skills.ignoredSkills --json` and verify in fresh Tern sessions that OMP omits the headless skill but still offers the Obsidian Markdown, Bases and command line skills.

## 4. Retry Windows plugin upgrade locks

- [x] 4.1 Reuse the runner's bounded `EPERM` policy in `windows/personal-plugin-upgrade.ps1` for refresh and upgrade. Keep one refresh per successful marketplace and the existing process deadline. Add Pester cases in `windows/tests/Workstation.PluginUpdates.Tests.ps1` for transient upgrade recovery, four failed attempts with exactly three 15-second sleeps, and a non-`EPERM` upgrade failure with no sleep. Assert logs, exit codes, later plugin execution and no repeated refresh on an upgrade retry. Run that Pester file and retain the existing marketplace cases.
- [x] 4.2 Update the Korolev guide's scheduled task section to describe the existing retry policy for both commands. Run the workstation dry run and `chezmoi apply` on Korolev from the implementation PR branch and use the scheduled task log to confirm the installed runner reports each attempt and still processes every declared plugin.

## Workflow follow-up

- The live Mac PATH verification from task 1.2 belongs to the rollout of [nix-config PR #175](https://github.com/glockyco/nix-config/pull/175). After merge, run `darwin-switch` from the Mac's configured checkout and confirm that a fresh shell's plain `openspec --version` reports the package version already verified in the dev shell.
- The candidate's native install acceptance from task 2.3 and the session checks from task 2.5 move to the first actual Plannotator release PR from `glockyco/nix-config:automation/update-plannotator`. Check both native selections with the usual Mac build and Windows attestation gates. In new Tern OMP sessions on both hosts, verify `/plannotator-annotate <path>` opens a disposable document, `/plannotator-last` opens the last response, and feedback from both returns to the session before merging that release.
- After each automated Plannotator release PR merges, install the merged CLI and extension pins using their platform owners. Start a fresh Tern OMP session on each host and record the results of `/plannotator-annotate` and `/plannotator-last` with the release PR.
