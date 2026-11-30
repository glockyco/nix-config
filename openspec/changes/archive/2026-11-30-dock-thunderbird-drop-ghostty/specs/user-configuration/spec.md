## MODIFIED Requirements

### Requirement: One owner for each user destination

Chezmoi SHALL own managed user files/setup from home; platform configuration SHALL own packages/system preferences/services. Home Manager SHALL own no scope. App/OMP mutable state, private keys and project data SHALL stay outside whole-file replacement ownership. Mac and native Windows SHALL be the supported platforms; no Korolev/Linux user source or setup SHALL remain.

#### Scenario: Inspect a managed host

- **WHEN** a supported workstation's configuration is built or natively applied
- **THEN** every declared user destination has one owner and no Home Manager integration exists

#### Scenario: Render platform-specific setup

- **WHEN** native Windows applies the shared source
- **THEN** no Darwin-only user file/helper/credential or Linux setup is applied
- **AND** applicable shared Git/CLI configuration remains available

#### Scenario: Retain secondary workstation tools

- **WHEN** the Mac configuration is built and native Windows configuration is applied
- **THEN** the Mac retains Herdr and its chezmoi theme/settings without Ghostty
- **AND** Herdr integration remains an explicit Mac owner operation, never an activation/chezmoi-owned OMP file
- **AND** no retired WSL secondary tool package set remains
