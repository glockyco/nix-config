## MODIFIED Requirements

### Requirement: Required merge checks

Main SHALL require current Darwin Nix, Linux-generic CI, native Windows, portable OpenSpec, Renovate policy and applicable live policy jobs for humans/automation including administrators. It SHALL require linear history, rejecting force-push/deletion, but SHALL NOT require a PR branch to be up to date with main before merging. Checks SHALL not build the removed Korolev host or depend on its builder.

#### Scenario: A required check fails

- **WHEN** any required platform/OpenSpec/policy check fails
- **THEN** main rejects the merge for human and automated actors, including administrators
- **AND** no removed-host check or Linux-only success satisfies protection

#### Scenario: A change breaks the shared Renovate policy

- **WHEN** a pull request leaves lock file maintenance without a release-age gate or splits versions that must change together
- **THEN** the Renovate policy check fails and main rejects the merge
