# Spec Delta

## ADDED Requirements

### Requirement: Shared OMP secrets setting

The shared OMP setup instructions SHALL enable `secrets.enabled` on both hosts through OMP's configuration command. Workstation activation SHALL NOT write OMP's runtime configuration or change ownership of vault use.

#### Scenario: Check the secrets setting after setup

- **WHEN** a fresh OMP session starts after the documented setup on either host
- **THEN** OMP reports `secrets.enabled` as `true`

### Requirement: Exclude the Obsidian headless skill

The documented OMP setup SHALL add `obsidian-headless` to `skills.ignoredSkills` on both hosts and retain the other declared exclusions. The Obsidian plugin and its other enabled skills SHALL remain installed.

#### Scenario: Check skills after setup

- **WHEN** a fresh OMP session loads the installed Obsidian plugin on either host
- **THEN** `obsidian-headless` is not offered and the Markdown, Bases and command line skills remain available
