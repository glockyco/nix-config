# Spec Delta

## ADDED Requirements

### Requirement: Native GitLab CLI

Korolev SHALL deliver `glab` as a user-scope package from a reviewed GitLab Windows release and verify its SHA-256 before extraction. Workstation configuration SHALL NOT sign in to GitLab or change Git's credential helper for `glab`.

#### Scenario: Install GitLab CLI on Korolev

- **WHEN** the standard user applies the workstation declaration with `glab` missing
- **THEN** a fresh interactive PowerShell session SHALL run `glab --version` from PATH without elevation or sign-in
