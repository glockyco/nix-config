# Tasks

## 1. Pin the selection

- [x] 1.1 Add `openspec-packages` to `flake.nix` at the `llm-agents` revision that the lock currently selects, and take `openspec` from it in `flake-modules/packages.nix`. Lock only the new input. Verify that the Mac's `openspec` derivation is unchanged.
- [x] 1.2 Run `nix flake update` in a scratch copy and verify that the Mac's `openspec` derivation still matches.
- [x] 1.3 Disable Renovate updates of the omp-agent-setup workflow reference in `renovate.json` with a description, and validate the configuration.

## 2. Documentation and checks

- [x] 2.1 Update the OpenSpec section and table row of `docs/operations/dependency-updates.md`.
- [x] 2.2 Run the README checks for the Mac and strict OpenSpec validation of active and archived changes.
