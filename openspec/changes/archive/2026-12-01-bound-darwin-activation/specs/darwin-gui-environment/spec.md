## ADDED Requirements

### Requirement: Activation bounds launchd user path changes

Darwin activation SHALL skip the persistent user-domain PATH write when the saved value already matches. When a write is needed, activation SHALL bound its runtime and report a failure if it cannot complete.

#### Scenario: The saved path already matches

- **WHEN** the saved user-domain PATH equals the declared value
- **THEN** activation leaves the persistent launchd configuration untouched

#### Scenario: The saved path is missing or different

- **WHEN** activation cannot read the declared value back from the saved configuration
- **THEN** it attempts to save the declared value through launchctl
- **AND** if the write hangs or fails, activation returns a nonzero status with a diagnostic
