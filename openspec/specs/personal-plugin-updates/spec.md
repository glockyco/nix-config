# Personal Plugin Updates Specification

## Purpose

Keep the personal OMP plugin current on supported workstations without replacing plugins in running sessions.

## Requirements

### Requirement: Declared plugins

One shared fact SHALL declare the marketplace plugins both hosts keep current, each with its plugin identifier, its marketplace name and the marketplace's GitHub source.

#### Scenario: A plugin joins the declaration

- **WHEN** a plugin is added to the shared fact and both hosts are activated
- **THEN** the next run on each host refreshes its marketplace and upgrades it without further configuration

### Requirement: Host-managed personal plugin updates

Each host SHALL run, hourly through its user-job layer, `omp plugin marketplace update <marketplace>` for every declared plugin, followed on success by `omp plugin upgrade --scope user <plugin>` for that plugin. A failed refresh or upgrade of one plugin SHALL NOT stop the other plugins, and the run SHALL exit nonzero when any plugin failed. New sessions SHALL load the installed releases while running sessions retain theirs. The job SHALL log its output and failures in a readable user file.

#### Scenario: A release is available

- **WHEN** the scheduled job refreshes a declared plugin's marketplace successfully
- **THEN** it upgrades that user-scoped plugin and logs the result
- **AND** running sessions are not restarted

#### Scenario: One marketplace fails

- **WHEN** the refresh of one declared marketplace fails
- **THEN** the job logs the failure, does not upgrade that plugin, still refreshes and upgrades the other declared plugins and exits nonzero

### Requirement: Bounded commands

Every command of the job SHALL run without waiting for input and SHALL fail when it exceeds its time limit.

#### Scenario: A command waits for input

- **WHEN** a refresh would wait for input that nobody gives
- **THEN** the command fails within its time limit and the job logs the failure

### Requirement: Interactive Windows execution

Windows SHALL register an unelevated user task at logon and hourly using the user's interactive session without opening a window. A marketplace refresh or plugin upgrade that fails with `EPERM` SHALL receive at most four attempts, 15 seconds apart. Other errors SHALL NOT be retried. A failed refresh SHALL prevent that plugin's upgrade. An upgrade retry SHALL NOT refresh its marketplace again.

#### Scenario: Scheduled update runs while logged on

- **WHEN** the logon or hourly task runs in the logged-on user's session
- **THEN** it runs without opening a console or terminal window and without elevation

#### Scenario: Marketplace files are temporarily locked

- **WHEN** a marketplace refresh fails with `EPERM` and succeeds on a later attempt
- **THEN** the run logs the failure, waits 15 seconds before retrying and upgrades the plugin only after the refresh succeeds

#### Scenario: Refresh cannot succeed

- **WHEN** refresh retries are exhausted or another refresh error occurs
- **THEN** the run logs the failure, skips that plugin's upgrade, handles the other plugins and exits nonzero

#### Scenario: Staged plugin files are temporarily locked

- **WHEN** `omp plugin upgrade` fails with `EPERM` in its output and a later attempt succeeds
- **THEN** the run logs the failure, waits 15 seconds between attempts and retries only the upgrade
- **AND** the recovered upgrade does not count as a failed plugin

#### Scenario: Plugin upgrade cannot succeed

- **WHEN** a plugin upgrade fails four times with `EPERM` or ends with any other error
- **THEN** the run logs the failure, makes no further attempt, handles the other plugins and exits nonzero

### Requirement: Tern-owned Mac plugin updater

The Mac user job SHALL run every marketplace refresh and plugin upgrade using Tern's managed OMP executable independently of the login shell PATH. A failed refresh of a marketplace SHALL prevent the upgrade of its plugin. It SHALL not install, update or remove an OMP executable.

#### Scenario: An older standalone executable remains

- **WHEN** the Mac job runs while ~/.local/bin/omp still exists
- **THEN** every command uses $HOME/Library/Application Support/Tern/omp/bin/omp
- **AND** the standalone executable remains untouched

### Requirement: GitHub sign-in and marketplace sources

Before refreshing, the job SHALL check the GitHub sign-in that Git's HTTPS credential helper uses and SHALL log that `gh auth login` is needed when the sign-in is invalid. The job SHALL compare each declared marketplace's registered source with its declared GitHub source and SHALL log a mismatch together with the commands that register the declared source. The job SHALL NOT add, remove or re-register marketplaces.

#### Scenario: Expired GitHub sign-in

- **WHEN** the job runs while the GitHub sign-in is invalid
- **THEN** the log says that `gh auth login` is needed before any refresh result

#### Scenario: Marketplace registered over SSH

- **WHEN** a declared marketplace is registered with `git@github.com:glockyco/omp-booking.git` instead of `glockyco/omp-booking`
- **THEN** the job logs the mismatch with the commands that remove and add the marketplace with its declared source
- **AND** the registration stays unchanged
