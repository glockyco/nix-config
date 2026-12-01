# Spec Delta

## MODIFIED Requirements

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
