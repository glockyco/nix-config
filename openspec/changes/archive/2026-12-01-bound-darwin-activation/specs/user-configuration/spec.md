## ADDED Requirements

### Requirement: Darwin zsh loads the optional Unity environment

The managed Darwin zsh configuration SHALL load Unity's installer-owned environment once per shell when the file exists under the current home directory. Chezmoi SHALL NOT manage the Unity environment file.

#### Scenario: Unity provides an environment file

- **WHEN** an interactive or non-interactive Darwin zsh starts with the Unity environment file present
- **THEN** the shell loads the file once

#### Scenario: Unity is not installed

- **WHEN** a managed Darwin zsh starts without the Unity environment file
- **THEN** shell startup continues without attempting to source it
