# Spec Delta

## MODIFIED Requirements

### Requirement: Explicit update ownership

Central automation SHALL own ordinary Nix updates. Renovate SHALL own Actions and non-Nix updates with its Nix manager disabled. One updater SHALL own all three Plannotator pins under the coordinated release policy. Nix SHALL supply ordinary Mac tools, not OMP or its plugins. Tern SHALL own OMP on both hosts and OMP's plugin manager SHALL own runtime plugin upgrades. This repository SHALL hold no updater App key or competing Nix scheduler.

#### Scenario: Inspect updater configuration

- **WHEN** dependency operations, automation and the central registry are inspected
- **THEN** each dependency class has one update owner and one release authority
- **AND** the routine Nix lock update leaves the Plannotator source pin unchanged
- **AND** OMP and its plugins stay outside Nix activation
- **AND** Korolev uses its native tool owners and Docker Desktop stays unpinned without downgrades, with Intune updates subject to licensing confirmation
- **AND** Mac Nix and its user services still own Colima and native Windows still owns the annual TeX Live installation and its `tlmgr` updates
- **AND** this repository has no App credential or scheduled Nix update workflow
