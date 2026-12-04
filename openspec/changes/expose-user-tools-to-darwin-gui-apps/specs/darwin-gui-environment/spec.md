## MODIFIED Requirements

### Requirement: Darwin saves a persistent Nix lookup path

The Darwin host SHALL save a persistent user-domain `PATH` that includes the installed Nix executable directory, the host user's Nix profile directory and the standard macOS command directories, with the standard macOS directories first. System activation SHALL own this persistent path independently of chezmoi shell files. It SHALL NOT alter Git hooks or install project tools globally. An application-specific `PATH` can override the saved value.

#### Scenario: Activation saves the PATH

- **WHEN** the Darwin host activation completes without a reboot
- **THEN** the persistent user-domain `PATH` contains the stable host Nix executable directory, the host user's Nix profile directory and the standard macOS command directories

#### Scenario: Fork runs a repository hook with an explicit PATH

- **WHEN** Fork starts with that `PATH` passed explicitly to `open -a Fork`
- **THEN** a Git hook that calls `nix develop` resolves the installed host Nix executable
- **AND** the hook still obtains project tools from its repository development shell

#### Scenario: Inspect the generated activation

- **WHEN** the Darwin host evaluates its activation script
- **THEN** it configures the persistent user-domain `PATH` with the stable host Nix executable directory, the host user's Nix profile directory and the standard macOS command directories
- **AND** no mutable checkout or Nix store generation path is needed to find `nix` or the user's tools

#### Scenario: A GUI app runs Git in an LFS repository

- **WHEN** an app started from the Dock or Finder after a reboot runs `git status` in a repository whose tracked LFS files have changed timestamps
- **THEN** Git finds `git-lfs` for the managed LFS filter and the command succeeds

#### Scenario: System commands keep precedence

- **WHEN** a command exists both in a standard macOS command directory and in the user's Nix profile
- **THEN** an app that uses the saved `PATH` resolves the macOS command
