## ADDED Requirements

### Requirement: Deliberate OpenSpec advancement

The Mac's OpenSpec package SHALL come from a pinned input that routine Nix input updates do not advance. Automated updates SHALL NOT propose the reusable workflow reference alone. The shared version SHALL change only when the Mac input, the Windows pin and the workflow reference move together.

#### Scenario: Refresh unrelated Nix inputs

- **WHEN** the weekly dependency update refreshes the flake lock
- **THEN** the Mac's OpenSpec package keeps its pinned revision and version

#### Scenario: A newer workflow release appears

- **WHEN** omp-agent-setup publishes a newer release
- **THEN** Renovate does not propose the CI workflow reference on its own
- **AND** the reference moves only with the Mac input and the Windows pin
