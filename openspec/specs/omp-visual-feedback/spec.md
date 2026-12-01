## Purpose

Provide browser-based visual feedback on documents and assistant responses in a local upstream OMP session, without adding a planning or approval workflow.

## Requirements

### Requirement: Unmodified vendor package delivery

Each host SHALL use unmodified vendor Plannotator through its declared platform owner, with recorded native provenance and no local lease patch or separate package recipe. The application SHALL advance through the coordinated Plannotator release pull request. Delivery SHALL NOT require an upstream contribution, custom CI caching or a cross-host Nix package.

#### Scenario: Select the vendor package

- **WHEN** both hosts resolve their annotation executable
- **THEN** the Mac selects its unmodified pinned vendor package and Windows its accepted official release
- **AND** browser, network, lifecycle, activation and recovery acceptance remain required

#### Scenario: Update the selected package

- **WHEN** automation opens a pull request for a newer Plannotator release
- **THEN** review checks both native executable selections and their matching extension pin together
- **AND** routine complete flake lock updates cannot advance the declared Mac application source

### Requirement: Official OMP plugin delivery

Both hosts SHALL use Plannotator's `@plannotator/pi-extension` at the exact reviewed version in the coordinated release pull request. OMP's user plugin manager SHALL install it using the documented command. The personal plugin SHALL register no annotation commands that shadow it.

#### Scenario: Annotate in a fresh session

- **WHEN** the merged release and its documented extension have been installed and a fresh OMP session starts on either host
- **THEN** `/plannotator-annotate` opens a document and `/plannotator-last` opens the last response through Plannotator's plugin
- **AND** these commands and the plugin's agent tool return feedback to the session

### Requirement: Plannotator sharing is off

Each host's `~/.plannotator/config.json` SHALL set `share` to `disabled` and keep every other setting it holds. The plugin's agent tool and its default feedback text SHALL stay as Plannotator ships them.

#### Scenario: Apply user configuration

- **WHEN** chezmoi applies the user configuration on either host
- **THEN** the configuration file disables sharing
- **AND** settings saved from Plannotator's own settings page remain
