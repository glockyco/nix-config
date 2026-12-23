## MODIFIED Requirements

### Requirement: Required merge checks

Main SHALL require current Linux-generic CI, native Windows, portable OpenSpec, Renovate policy and applicable live policy jobs for humans/automation including administrators. It SHALL require linear history, rejecting force-push/deletion, but SHALL NOT require a PR branch to be up to date with main before merging. Checks SHALL not build the removed Korolev host or depend on its builder.

#### Scenario: A required check fails

- **WHEN** any required platform/OpenSpec/policy check fails
- **THEN** main rejects the merge for human and automated actors, including administrators
- **AND** no removed-host check satisfies protection

#### Scenario: A change breaks the shared Renovate policy

- **WHEN** a pull request leaves lock file maintenance without a release-age gate or splits versions that must change together
- **THEN** the Renovate policy check fails and main rejects the merge

## ADDED Requirements

### Requirement: Advisory macOS check

The hosted macOS check SHALL run on changes that affect Nix and SHALL NOT be required for a merge, because GitHub does not always have a macOS runner free. Checks that compare declared versions SHALL also run on Linux.

#### Scenario: No macOS runner is available

- **WHEN** the hosted macOS check is cancelled without a runner and every required check passes
- **THEN** main accepts the merge

#### Scenario: The Mac and Windows OpenSpec versions differ

- **WHEN** a pull request leaves the Mac and Windows OpenSpec versions different
- **THEN** the required Linux check fails
