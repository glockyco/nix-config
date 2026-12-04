# Personal Plugin Updates Specification

## Purpose

Keep the personal OMP plugin current on supported workstations without replacing plugins in running sessions.

## Requirements

### Requirement: Declared plugins

One shared fact SHALL declare the marketplace plugins both hosts keep current, each with its plugin identifier, marketplace name and GitHub source.

#### Scenario: A plugin joins the declaration

- **WHEN** an installed user plugin is added to the shared fact and both hosts are activated
- **THEN** the next run on each host refreshes its marketplace and upgrades it if OMP offers a newer version

### Requirement: Host-managed personal plugin updates

Each host SHALL refresh the declared marketplaces hourly through its user-job layer. The job SHALL use OMP's untargeted preview to select only declared user-scope plugins with an upgrade available after a successful refresh. It SHALL fail without upgrading if it cannot read the preview. It SHALL log output and failures in a readable user file. A refresh or upgrade failure SHALL cause a nonzero exit without stopping other eligible plugins.

#### Scenario: A release is available

- **WHEN** the scheduled job refreshes a declared plugin's marketplace successfully and OMP offers the user install a newer version
- **THEN** it upgrades that user-scoped plugin and logs the result
- **AND** running sessions are not restarted
- **AND** new sessions load the newly installed release

#### Scenario: No newer declared user release is available

- **WHEN** a refresh succeeds but the catalog does not offer a newer version for a declared user install, even if OMP offers project-scope or undeclared updates
- **THEN** the job does not reinstall the user plugin or upgrade any project-scope or undeclared plugin
- **AND** a same-version reinstall remains an explicit repair

#### Scenario: One marketplace fails

- **WHEN** the refresh of one declared marketplace fails
- **THEN** the job logs the failure, does not upgrade that plugin, still refreshes and upgrades the other eligible plugins and exits nonzero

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
- **THEN** the run logs the failure, waits 15 seconds before retrying and only then considers the plugin for upgrade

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

The Mac user job SHALL run its OMP commands using Tern's managed OMP executable independently of the login shell PATH. It SHALL not install, update or remove an OMP executable.

#### Scenario: An older standalone executable remains

- **WHEN** the Mac job runs while ~/.local/bin/omp still exists
- **THEN** every OMP command uses $HOME/Library/Application Support/Tern/omp/bin/omp
- **AND** the standalone executable remains untouched

### Requirement: GitHub sign-in and marketplace sources

Before refreshing, the job SHALL check GitHub HTTPS sign-in and log the `gh auth login` remedy on failure. It SHALL refresh only marketplaces that it verifies are registered with the declared source. A missing or mismatched registration SHALL fail that plugin while other verified sources remain eligible. The job SHALL log how to correct the registration without changing it itself. An unreadable listing SHALL fail the run without refreshing or upgrading any plugins.

#### Scenario: Expired GitHub sign-in

- **WHEN** the job runs while the GitHub sign-in is invalid
- **THEN** the log says that `gh auth login` is needed before any refresh result

#### Scenario: Marketplace registered over SSH

- **WHEN** a declared marketplace is registered with `git@github.com:glockyco/omp-booking.git` instead of `glockyco/omp-booking`
- **THEN** the job logs the mismatch with the commands that remove and add the marketplace with its declared source
- **AND** the job exits nonzero without refreshing or upgrading that plugin or changing the registration
