## Why

The Mac takes OpenSpec from the `llm-agents` input, which the weekly Nix input update refreshes with everything else. On 2026-12-05 that update moved the Mac to OpenSpec 2.3.0 while Windows and the reusable CI workflow stayed at 2.2.0, so the agent-tools check failed and the update stalled until a plugin release and the Windows pins caught up. The selection should change only when someone advances all three pins together, as Plannotator already does.

## What Changes

- Add an `openspec-packages` input pinned to one `llm-agents` revision, and take the Mac's OpenSpec from it. Routine lock updates keep that revision.
- Keep `herdr` on the routine `llm-agents` input.
- Stop Renovate from proposing the reusable workflow reference on its own, because it has to move with the Mac input and the Windows pin.
- Describe the coordinated update in the dependency runbook.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `repository-quality-gates`: adds a requirement that the shared OpenSpec version changes only through a deliberate update of all three pins, never through a routine Nix input or GitHub Actions update.

## Impact

`flake.nix`, `flake.lock`, `flake-modules/packages.nix`, `renovate.json` and `docs/operations/dependency-updates.md`. The Mac keeps OpenSpec 2.3.0 from the same `llm-agents` revision it uses today. Korolev and CI do not change.
