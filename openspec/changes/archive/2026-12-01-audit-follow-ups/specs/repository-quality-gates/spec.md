# Spec Delta

## MODIFIED Requirements

### Requirement: Portable strict OpenSpec consumer gate

The Mac Nix package, Windows exact npm pin and released omp-agent-setup CI workflow SHALL use the same reviewed OpenSpec version. Local lefthook and CI SHALL run strict noninteractive validation of active and archived artifacts. CI SHALL pin the workflow to a full commit SHA. Neither gate SHALL use WSL, skip validation or depend on the personal runtime plugin as a Nix check input.

#### Scenario: Validate from an actual local host

- **WHEN** a Mac or native Windows commit triggers OpenSpec validation
- **THEN** the host's declared CLI runs `openspec validate --all --strict --no-interactive` and `openspec validate --archived --strict --no-interactive`
- **AND** missing tools, unsupported archived validation or either nonzero status fail the hook

#### Scenario: Validate the caller revision in CI

- **WHEN** nix-config CI calls the released omp-agent-setup workflow at its reviewed full SHA with `openspec-root: '.'`
- **THEN** the workflow installs its own matching CLI and runs both validations against the caller's checkout
- **AND** the caller does not select another version, weaken the flags or skip archived validation

#### Scenario: Advance the shared version

- **WHEN** the workstation pins and CI workflow are reviewed for upgrade
- **THEN** the Mac and Windows executables and the CLI installed by CI report the same version
- **AND** all active and archived artifacts pass with that version

#### Scenario: Complete the consumer cutover

- **WHEN** portable local and CI validation are accepted
- **THEN** the flake and lock have no personal runtime plugin or adapter freshness dependency
- **AND** OMP's plugin manager still owns the personal runtime plugins
- **AND** omp-agent-setup's own CI owns adapter freshness and its `lib.openspecCheck` remains available to other consumers
